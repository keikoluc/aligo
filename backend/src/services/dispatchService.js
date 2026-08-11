const db = require('../db');
const cargoListingService = require('../services/cargoListingService');
const { sendPush } = require('./pushService');
const telegramClient = require('./telegramClient');
const notificationService = require('./notificationService');
const driverPreferencesService = require('./driverPreferencesService');
const { computeMatchScore, fetchDriverStats } = require('./matchScoreService');

// The auto-dispatch state machine:
//
//   idle -> searching -> offer_sent -> matched
//                     \-> exhausted (falls back to manual: status stays
//                         'open', now visible in the plain browse list)
//
// No new "lock" is introduced anywhere here — a listing stays acceptable
// through the existing manual POST /:id/accept at all times, because the
// race-safety already lives at the cargo_listings.status='open' row level
// (see cargoListingService.acceptListing's atomic UPDATE...WHERE
// status='open'). Whoever gets there first wins; the loser side (an offer
// response, or this engine's own next round) just observes the listing is
// no longer open and cleans up.

function notifyTelegram(chatId, text) {
  telegramClient.sendMessage(chatId, text);
}

async function findListing(listingId) {
  return db.get('SELECT * FROM cargo_listings WHERE id = ?', [listingId]);
}

function parseJsonArray(text) {
  return driverPreferencesService.parseJsonArray(text);
}

// Drivers who've already been offered this listing at all (any status) are
// never re-offered on a later round — avoids re-annoying someone who just
// declined, and avoids double-counting an already-accepted/superseded one.
async function alreadyConsideredDriverIds(listingId) {
  const rows = await db.all('SELECT DISTINCT driver_id FROM offers WHERE listing_id = ?', [
    listingId,
  ]);
  return new Set(rows.map((r) => r.driver_id));
}

async function findEligibleCandidates(listing) {
  const excludeIds = await alreadyConsideredDriverIds(listing.id);

  const rows = await db.all(`
    SELECT u.id, u.role, u.full_name, u.phone, u.address, u.age, u.lat, u.lng, u.is_available,
           u.fcm_token, u.telegram_chat_id,
           u.available_dropoff_lat, u.available_dropoff_lng,
           dv.brand_model, dv.color, dv.plate_number, dv.size_label,
           dv.has_refrigeration, dv.has_side_rear_tent, dv.has_lift, dv.has_tie_down_straps,
           dv.capacity_tons,
           dp.auto_offers_enabled, dp.min_price, dp.max_distance_km, dp.preferred_regions,
           dr.avg_stars AS rating_avg, dr.rating_count AS rating_count
    FROM users u
    LEFT JOIN driver_vehicles dv ON dv.user_id = u.id
    LEFT JOIN driver_preferences dp ON dp.user_id = u.id
    LEFT JOIN (SELECT ratee_id, AVG(stars) AS avg_stars, COUNT(*) AS rating_count FROM ratings GROUP BY ratee_id) dr
      ON dr.ratee_id = u.id
    WHERE u.role = 'driver' AND u.is_available = 1 AND u.lat IS NOT NULL AND u.lng IS NOT NULL
  `);

  const candidates = [];
  for (const row of rows) {
    if (excludeIds.has(row.id)) continue;
    const driverPreferences = row.auto_offers_enabled != null ? row : null;
    const driverStats = await fetchDriverStats(row.id);
    const { total, breakdown, hardFail } = computeMatchScore({
      listing,
      driver: row,
      vehicle: row,
      driverPreferences,
      driverStats,
    });
    if (hardFail) continue;
    candidates.push({ driver: row, total, breakdown });
  }

  candidates.sort((a, b) => b.total - a.total);
  return candidates;
}

async function notifyOffer(listing, candidate, offerId) {
  const { driver } = candidate;
  const pct = Math.round(candidate.total * 100);
  const title = 'Yangi taklif — ALIGO sizga yuk topdi';
  const body = `${listing.pickup_label} → ${listing.dropoff_label}, ${listing.price} so'm. Moslik: ${pct}%.`;
  sendPush(driver.fcm_token, {
    title,
    body,
    data: { listingId: String(listing.id), offerId: String(offerId), type: 'offer' },
  });
  // Unlike every other Telegram DM in this codebase (see notifyTelegram
  // above / cargoListingService's own copy), this one carries inline
  // Accept/Decline buttons — it's the first system-initiated offer a
  // driver can act on directly from the chat, reusing the same
  // action-callback pattern telegramBotHandlers already uses for
  // accept/pickup/complete/release/cancel.
  telegramClient.sendMessage(driver.telegram_chat_id, `📦 ${title}\n${body}`, {
    reply_markup: {
      inline_keyboard: [
        [
          { text: '✅ Qabul qilish', callback_data: `offeraccept:${offerId}` },
          { text: '❌ Rad etish', callback_data: `offerdecline:${offerId}` },
        ],
      ],
    },
  });
  notificationService.create(driver.id, 'offer', title, body, { listingId: listing.id, offerId });
}

async function notifyExhausted(listing) {
  const shipper = await db.get('SELECT fcm_token, telegram_chat_id FROM users WHERE id = ?', [
    listing.shipper_id,
  ]);
  const title = "ALIGO mos haydovchi topolmadi";
  const body = "Hozircha avtomatik moslik topilmadi — e'lon endi qo'lda ko'rib chiqish uchun ochiq.";
  sendPush(shipper?.fcm_token, {
    title,
    body,
    data: { listingId: String(listing.id), type: 'dispatch_exhausted' },
  });
  notifyTelegram(shipper?.telegram_chat_id, `⚠️ ${title}\n${body}`);
  notificationService.create(listing.shipper_id, 'dispatch_exhausted', title, body, {
    listingId: listing.id,
  });
}

// Sends the next round of offers for a listing that's mid-dispatch. Only
// proceeds if there's no round currently in flight (no pending offers) —
// a cheap guard against the scheduler tick and a driver's decline/expiry
// both trying to advance the same listing at once.
async function sendNextRound(listingId) {
  const listing = await findListing(listingId);
  if (!listing || listing.status !== 'open' || listing.dispatch_mode !== 'auto') {
    return; // resolved manually, or not an auto-dispatch listing — nothing to do
  }
  if (!listing.auto_assign) {
    // Shipper wants to approve ALIGO's picks before any offer actually
    // goes out — v1 just leaves the listing parked in 'searching' rather
    // than auto-sending. (A future "approve dispatch" action would call
    // sendNextRound directly, bypassing this guard.)
    return;
  }

  const pendingCount = await db.get(
    "SELECT COUNT(*) AS c FROM offers WHERE listing_id = ? AND status = 'pending'",
    [listingId]
  );
  if (Number(pendingCount.c) > 0) {
    return; // a round is already in flight, let it resolve first
  }

  const candidates = await findEligibleCandidates(listing);
  if (candidates.length === 0) {
    await db.run("UPDATE cargo_listings SET dispatch_status = 'exhausted' WHERE id = ?", [
      listingId,
    ]);
    await notifyExhausted(listing);
    return;
  }

  const lastRoundRow = await db.get('SELECT MAX(round) AS r FROM offers WHERE listing_id = ?', [
    listingId,
  ]);
  const round = (Number(lastRoundRow?.r) || 0) + 1;
  const batchSize = Math.max(1, listing.dispatch_batch_size || 1);
  const batch = candidates.slice(0, batchSize);
  const ttlSeconds = listing.offer_ttl_seconds || 300;
  const expiresAt = new Date(Date.now() + ttlSeconds * 1000).toISOString();

  for (const candidate of batch) {
    const info = await db.run(
      `INSERT INTO offers (listing_id, driver_id, match_score, match_breakdown, round, status, expires_at)
       VALUES (?, ?, ?, ?, ?, 'pending', ?)`,
      [
        listingId,
        candidate.driver.id,
        candidate.total,
        JSON.stringify(candidate.breakdown),
        round,
        expiresAt,
      ]
    );
    await notifyOffer(listing, candidate, info.lastInsertRowid);
  }

  await db.run("UPDATE cargo_listings SET dispatch_status = 'offer_sent' WHERE id = ?", [
    listingId,
  ]);
}

// Entry point called right after a listing is created (or a driver
// releases one) with dispatch_mode='auto'. Runs synchronously so the
// shipper gets instant "searching" feedback instead of waiting for the
// next scheduler tick.
async function startDispatch(listingId) {
  await db.run("UPDATE cargo_listings SET dispatch_status = 'searching' WHERE id = ?", [
    listingId,
  ]);
  await sendNextRound(listingId);
}

// Called by the scheduler for anything that needs a time-based nudge:
// offers that just expired, or a listing stuck in idle/searching with no
// pending offers (e.g. a crashed synchronous trigger). Same underlying
// logic as advancing after a decline.
async function advanceOrExhaust(listingId) {
  await sendNextRound(listingId);
}

async function respondToOffer(driverId, offerId, action) {
  const offer = await db.get('SELECT * FROM offers WHERE id = ?', [offerId]);
  if (!offer || offer.driver_id !== driverId) {
    return { ok: false, reason: 'not_found' };
  }
  if (offer.status !== 'pending' || new Date(offer.expires_at).getTime() < Date.now()) {
    return { ok: false, reason: 'no_longer_available' };
  }

  if (action === 'decline') {
    const result = await db.run(
      "UPDATE offers SET status = 'declined', responded_at = ? WHERE id = ? AND status = 'pending'",
      [new Date().toISOString(), offerId]
    );
    if (result.changes === 0) {
      return { ok: false, reason: 'no_longer_available' };
    }
    await sendNextRound(offer.listing_id);
    return { ok: true, status: 'declined' };
  }

  if (action !== 'accept') {
    return { ok: false, reason: 'invalid_action' };
  }

  // Flip this offer first (guards a driver double-tapping accept), then
  // let cargoListingService.acceptListing be the actual source of truth
  // for who wins the underlying listing — same atomic
  // UPDATE...WHERE status='open' whether the accept came from an offer
  // response or a manual browse-and-accept tap.
  const flipped = await db.run(
    "UPDATE offers SET status = 'accepted', responded_at = ? WHERE id = ? AND status = 'pending'",
    [new Date().toISOString(), offerId]
  );
  if (flipped.changes === 0) {
    return { ok: false, reason: 'no_longer_available' };
  }

  const result = await cargoListingService.acceptListing(driverId, offer.listing_id);
  if (!result.ok) {
    // Someone else (another offer, or a manual accept) won the listing in
    // the meantime — correct this offer's status rather than leaving it
    // incorrectly marked 'accepted', and don't error the driver with a
    // confusing message; just tell them it's no longer available.
    await db.run("UPDATE offers SET status = 'superseded' WHERE id = ?", [offerId]);
    return { ok: false, reason: result.reason || 'no_longer_available' };
  }

  await db.run(
    "UPDATE offers SET status = 'superseded' WHERE listing_id = ? AND status = 'pending' AND id != ?",
    [offer.listing_id, offerId]
  );
  await db.run("UPDATE cargo_listings SET dispatch_status = 'matched' WHERE id = ?", [
    offer.listing_id,
  ]);

  return { ok: true, status: 'accepted', listing: result.listing };
}

// Sweeps every 'pending' offer whose TTL has passed, expiring it and
// advancing dispatch for whichever listings that affects. Called by
// dispatchScheduler's tick — see that file for the interval mechanics.
async function expireStaleOffers() {
  const now = new Date().toISOString();
  const stale = await db.all(
    "SELECT DISTINCT listing_id FROM offers WHERE status = 'pending' AND expires_at < ?",
    [now]
  );
  await db.run("UPDATE offers SET status = 'expired' WHERE status = 'pending' AND expires_at < ?", [
    now,
  ]);
  return stale.map((r) => r.listing_id);
}

// Listings that should have an active dispatch cycle but currently have no
// pending offers — safety net for a synchronous trigger that crashed
// mid-request (e.g. server restart right after createListing inserted the
// row but before startDispatch finished).
async function findOrphanedDispatchListingIds() {
  const rows = await db.all(`
    SELECT cl.id FROM cargo_listings cl
    WHERE cl.dispatch_mode = 'auto' AND cl.status = 'open' AND cl.auto_assign = 1
      AND cl.dispatch_status IN ('idle', 'searching')
      AND NOT EXISTS (SELECT 1 FROM offers o WHERE o.listing_id = cl.id AND o.status = 'pending')
  `);
  return rows.map((r) => r.id);
}

// Reopening a listing (driver backed out post-accept) puts an auto-dispatch
// listing right back into the search — called from cargoListingService's
// releaseListing hook rather than duplicating that transition here.
async function resumeAfterRelease(listingId) {
  const listing = await findListing(listingId);
  if (!listing || listing.dispatch_mode !== 'auto') return;
  await startDispatch(listingId);
}

async function getDispatchStatus(listingId) {
  const listing = await findListing(listingId);
  if (!listing) return null;
  const offers = await db.all(
    `SELECT o.*, u.full_name, u.phone FROM offers o
     JOIN users u ON u.id = o.driver_id
     WHERE o.listing_id = ? AND o.round = (SELECT MAX(round) FROM offers WHERE listing_id = ?)
     ORDER BY o.match_score DESC`,
    [listingId, listingId]
  );
  const analyzedCount = await db.get(
    'SELECT COUNT(DISTINCT driver_id) AS c FROM offers WHERE listing_id = ?',
    [listingId]
  );
  return {
    dispatchMode: listing.dispatch_mode,
    dispatchStatus: listing.dispatch_status,
    driversAnalyzed: Number(analyzedCount.c) || 0,
    offers: offers.map((o) => ({
      id: o.id,
      driverId: o.driver_id,
      driverName: o.full_name,
      matchScore: o.match_score,
      status: o.status,
      round: o.round,
      sentAt: o.sent_at,
      expiresAt: o.expires_at,
    })),
  };
}

async function listPendingOffersForDriver(driverId) {
  const rows = await db.all(
    `SELECT o.*, cl.pickup_label, cl.dropoff_label, cl.price, cl.cargo_type
     FROM offers o
     JOIN cargo_listings cl ON cl.id = o.listing_id
     WHERE o.driver_id = ? AND o.status = 'pending' AND o.expires_at > ?
     ORDER BY o.sent_at DESC`,
    [driverId, new Date().toISOString()]
  );
  return rows.map((o) => ({
    id: o.id,
    listingId: o.listing_id,
    matchScore: o.match_score,
    expiresAt: o.expires_at,
    cargoType: o.cargo_type,
    pickupLabel: o.pickup_label,
    dropoffLabel: o.dropoff_label,
    price: o.price,
  }));
}

module.exports = {
  startDispatch,
  respondToOffer,
  advanceOrExhaust,
  expireStaleOffers,
  findOrphanedDispatchListingIds,
  resumeAfterRelease,
  getDispatchStatus,
  listPendingOffersForDriver,
};
