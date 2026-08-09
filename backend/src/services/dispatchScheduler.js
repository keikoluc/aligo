const dispatchService = require('./dispatchService');

// The only time-based piece of auto-dispatch — everything else (starting a
// dispatch, responding to an offer) is handled synchronously at the moment
// it happens. This tick only needs to catch: an offer's TTL expiring, and
// crash recovery (a listing that should be mid-dispatch but has no pending
// offer, e.g. the server restarted right after createListing but before
// the synchronous startDispatch call finished).
//
// Deliberately a plain setInterval, not a job queue: the backend is
// already a single Node process (the Telegraf bot's long-poll loop is the
// only other continuously-running thing here), the two tables involved are
// small and indexed, and the moments that matter most are already handled
// synchronously — a sweep every ~20s is more than enough headroom. If this
// ever needs multi-instance horizontal scaling, that's the point to
// graduate to a real queue (Redis/Bull/etc.) — not needed at this scale.

const TICK_INTERVAL_MS = 20_000;

let isTicking = false;
let timer = null;

async function tick() {
  if (isTicking) return; // previous tick still running — don't overlap
  isTicking = true;
  try {
    const affectedListingIds = new Set(await dispatchService.expireStaleOffers());
    for (const id of await dispatchService.findOrphanedDispatchListingIds()) {
      affectedListingIds.add(id);
    }
    for (const listingId of affectedListingIds) {
      try {
        await dispatchService.advanceOrExhaust(listingId);
      } catch (err) {
        console.error(`dispatchScheduler: failed to advance listing ${listingId} —`, err.message);
      }
    }
  } catch (err) {
    console.error('dispatchScheduler: tick failed —', err.message);
  } finally {
    isTicking = false;
  }
}

function startDispatchScheduler() {
  if (timer) return; // already started
  timer = setInterval(tick, TICK_INTERVAL_MS);
  // Don't let this interval alone keep the process alive (e.g. during tests).
  if (typeof timer.unref === 'function') timer.unref();
}

function stopDispatchScheduler() {
  if (timer) {
    clearInterval(timer);
    timer = null;
  }
}

module.exports = { startDispatchScheduler, stopDispatchScheduler, tick };
