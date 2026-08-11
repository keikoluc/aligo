const db = require('../db');
const userService = require('./userService');
const onboardingService = require('./onboardingService');
const { emitListingUpdated, emitListingLocation } = require('../realtime');
const { sendPush } = require('./pushService');
const telegramClient = require('./telegramClient');
const notificationService = require('./notificationService');
const pricingService = require('./pricingService');

// Fire-and-forget Telegram DM to whichever party has linked their chat —
// a no-op if they haven't (see telegramLinkService). Mirrors sendPush's
// "best effort, never throws" contract.
function notifyTelegram(chatId, text) {
  telegramClient.sendMessage(chatId, text);
}

// Maps a required-feature key (matches VehicleAmenity.apiKey on the
// Flutter side) to its column on cargo_listings (what the shipper
// asked for) and on driver_vehicles (what a given driver's truck has).
const FEATURE_COLUMNS = {
  refrigerated: { requires: 'requires_refrigeration', has: 'has_refrigeration' },
  sideRearTent: { requires: 'requires_side_rear_tent', has: 'has_side_rear_tent' },
  lift: { requires: 'requires_lift', has: 'has_lift' },
  tieDownStraps: { requires: 'requires_tie_down_straps', has: 'has_tie_down_straps' },
};

// Joins in both parties' contact details, push token, and aggregate
// rating (from the ratings table), so toPublicListing can expose the
// public bits once a listing is matched, without a second round-trip
// per row. fcm_token never leaves this module — it's for sendPush only.
const LISTING_SELECT = `
  SELECT cl.*,
         su.full_name AS shipper_full_name, su.phone AS shipper_phone, su.fcm_token AS shipper_fcm_token,
         su.telegram_chat_id AS shipper_telegram_chat_id,
         du.full_name AS driver_full_name, du.phone AS driver_phone, du.fcm_token AS driver_fcm_token,
         du.telegram_chat_id AS driver_telegram_chat_id,
         sr.avg_stars AS shipper_rating_avg, sr.rating_count AS shipper_rating_count,
         dr.avg_stars AS driver_rating_avg, dr.rating_count AS driver_rating_count
  FROM cargo_listings cl
  LEFT JOIN users su ON su.id = cl.shipper_id
  LEFT JOIN users du ON du.id = cl.driver_id
  LEFT JOIN (SELECT ratee_id, AVG(stars) AS avg_stars, COUNT(*) AS rating_count FROM ratings GROUP BY ratee_id) sr
    ON sr.ratee_id = cl.shipper_id
  LEFT JOIN (SELECT ratee_id, AVG(stars) AS avg_stars, COUNT(*) AS rating_count FROM ratings GROUP BY ratee_id) dr
    ON dr.ratee_id = cl.driver_id
`;

function haversineKm(lat1, lng1, lat2, lng2) {
  const R = 6371;
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLng = ((lng2 - lng1) * Math.PI) / 180;
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos((lat1 * Math.PI) / 180) *
      Math.cos((lat2 * Math.PI) / 180) *
      Math.sin(dLng / 2) ** 2;
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return R * c;
}

function isValidPoint(point) {
  return (
    point &&
    typeof point.label === 'string' &&
    point.label.trim() &&
    typeof point.lat === 'number' &&
    typeof point.lng === 'number'
  );
}

function validateListing({
  cargoType,
  pickup,
  dropoff,
  price,
  weightTons,
  pickupDeadline,
  contactPhone,
  contactPhone2,
}) {
  if (typeof cargoType !== 'string' || !cargoType.trim()) {
    return 'Cargo type is required.';
  }
  if (!isValidPoint(pickup)) {
    return 'A valid pickup location is required.';
  }
  if (!isValidPoint(dropoff)) {
    return 'A valid dropoff location is required.';
  }
  if (typeof price !== 'number' || !Number.isFinite(price) || price <= 0) {
    return 'Price must be a positive number.';
  }
  // Weight is optional — a shipper may not know it yet when posting.
  if (
    weightTons != null &&
    (typeof weightTons !== 'number' || !Number.isFinite(weightTons) || weightTons <= 0 || weightTons > 200)
  ) {
    return 'Weight must be a positive number of tons (up to 200).';
  }
  // Pickup deadline is optional too — only listings that need to move fast
  // ("Shoshilinch yuklar") set one.
  if (pickupDeadline != null && Number.isNaN(new Date(pickupDeadline).getTime())) {
    return 'Pickup deadline must be a valid date.';
  }
  // Both contact numbers are optional — a shipper who doesn't set one
  // falls back to their account phone (see toPublicListing). No format
  // check beyond "non-empty if given", matching the account phone field's
  // own (lack of) validation.
  if (contactPhone != null && (typeof contactPhone !== 'string' || !contactPhone.trim())) {
    return 'Contact phone must be a non-empty string.';
  }
  if (contactPhone2 != null && (typeof contactPhone2 !== 'string' || !contactPhone2.trim())) {
    return 'Additional contact phone must be a non-empty string.';
  }
  return null;
}

// All optional/nullable — a request that omits every dispatch field (the
// entire manual-flow contract as it existed before auto-dispatch) gets
// back exactly today's defaults: manual mode, no caps, no candidate list
// filtering.
function normalizeDispatchOptions(payload) {
  const {
    dispatchMode = 'manual',
    maxPrice = null,
    minDriverRating = null,
    preferredDriverIds = [],
    excludedDriverIds = [],
    autoAssign = true,
    dispatchBatchSize = 1,
    offerTtlSeconds = 300,
  } = payload;
  return {
    dispatchMode: dispatchMode === 'auto' ? 'auto' : 'manual',
    maxPrice: typeof maxPrice === 'number' && Number.isFinite(maxPrice) ? maxPrice : null,
    minDriverRating:
      typeof minDriverRating === 'number' && Number.isFinite(minDriverRating)
        ? minDriverRating
        : null,
    preferredDriverIds: JSON.stringify(Array.isArray(preferredDriverIds) ? preferredDriverIds : []),
    excludedDriverIds: JSON.stringify(Array.isArray(excludedDriverIds) ? excludedDriverIds : []),
    autoAssign: autoAssign === false ? 0 : 1,
    dispatchBatchSize: Number.isInteger(dispatchBatchSize) && dispatchBatchSize > 0 ? dispatchBatchSize : 1,
    offerTtlSeconds: Number.isInteger(offerTtlSeconds) && offerTtlSeconds > 0 ? offerTtlSeconds : 300,
  };
}

// A driver with no vehicle on file, or one missing a capability the
// shipper explicitly asked for, can't take that listing.
function driverMeetsRequirements(vehicle, listingRow) {
  for (const { requires, has } of Object.values(FEATURE_COLUMNS)) {
    if (listingRow[requires] && !(vehicle && vehicle[has])) {
      return false;
    }
  }
  return true;
}

// Kept separate from driverMeetsRequirements (which listNearby also uses
// just to filter what a driver *sees*) so acceptListing can report
// *which* mismatch happened with an accurate message. Only blocks on a
// known mismatch — a driver with no capacity on file (registered before
// this field existed) or a listing with no weight given can't be
// compared, so those pass rather than being silently hidden/blocked.
function driverCapacityExceeded(vehicle, listingRow) {
  return (
    listingRow.weight_tons != null &&
    vehicle &&
    vehicle.capacity_tons != null &&
    listingRow.weight_tons > vehicle.capacity_tons
  );
}

// There's no background job that sweeps expired listings (nothing in this
// codebase runs on a schedule) — so rather than leave an overdue "must be
// picked up by X" listing sitting in the open pool indefinitely still
// offering itself to drivers, listNearby filters it out live, at read
// time. The listing's `status` and row are untouched (still 'open' in the
// DB, still visible/editable on the shipper's own side, where toPublicListing
// exposes pickupDeadline so the UI can flag it) — only what a *driver*
// gets shown changes.
function isPickupDeadlineExpired(listingRow) {
  return (
    listingRow.pickup_deadline != null &&
    new Date(listingRow.pickup_deadline).getTime() < Date.now()
  );
}

async function findById(listingId) {
  return db.get(`${LISTING_SELECT} WHERE cl.id = ?`, [listingId]);
}

// The actual pickup→dropoff trip distance/duration (as opposed to
// listNearby's haversine "how far is this load from me right now"),
// computed once via Mapbox when the listing is created or its route
// changes, so drivers browsing loads see a real routed ETA instead of a
// flat-speed guess, and so we're not calling Mapbox once per viewer per
// listing on every list refresh. Best-effort: a listing should still get
// created if Mapbox is unreachable or unconfigured, just without this.
async function computeRoute(pickup, dropoff) {
  try {
    const { distanceKm, durationMin } = await pricingService.fetchRouteDistanceKm(
      pickup,
      dropoff
    );
    return { routeDistanceKm: distanceKm, routeDurationMin: durationMin };
  } catch (err) {
    console.warn('computeRoute: falling back to no route data —', err.message);
    return { routeDistanceKm: null, routeDurationMin: null };
  }
}

async function createListing(shipperId, payload) {
  // A shipper who never finished onboarding (no phone/address on file)
  // can't be reached once a driver matches with them — block posting
  // rather than letting a listing go out with a dead contact.
  const shipper = await userService.findById(shipperId);
  const shipperStatus = await onboardingService.getOnboardingStatus(shipper);
  if (shipperStatus.onboardingStatus !== 'completed') {
    return { ok: false, reason: 'profile_incomplete', onboardingStatus: shipperStatus.onboardingStatus };
  }

  const error = validateListing(payload);
  if (error) {
    return { ok: false, error };
  }

  const {
    cargoType,
    description,
    pickup,
    dropoff,
    price,
    weightTons = null,
    pickupDeadline = null,
    contactPhone = null,
    contactPhone2 = null,
    requiredFeatures = {},
  } = payload;
  const { routeDistanceKm, routeDurationMin } = await computeRoute(pickup, dropoff);
  const dispatch = normalizeDispatchOptions(payload);
  const info = await db.run(
    `INSERT INTO cargo_listings
       (shipper_id, cargo_type, description, pickup_label, pickup_lat, pickup_lng,
        dropoff_label, dropoff_lat, dropoff_lng, price, weight_tons, pickup_deadline,
        route_distance_km, route_duration_min, contact_phone, contact_phone_2,
        requires_refrigeration, requires_side_rear_tent, requires_lift, requires_tie_down_straps,
        dispatch_mode, dispatch_status, max_price, min_driver_rating, preferred_driver_ids,
        excluded_driver_ids, auto_assign, dispatch_batch_size, offer_ttl_seconds)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      shipperId,
      cargoType.trim(),
      description ? String(description).trim() : null,
      pickup.label.trim(),
      pickup.lat,
      pickup.lng,
      dropoff.label.trim(),
      dropoff.lat,
      dropoff.lng,
      price,
      weightTons,
      pickupDeadline ? new Date(pickupDeadline).toISOString() : null,
      routeDistanceKm,
      routeDurationMin,
      contactPhone ? contactPhone.trim() : null,
      contactPhone2 ? contactPhone2.trim() : null,
      requiredFeatures.refrigerated ? 1 : 0,
      requiredFeatures.sideRearTent ? 1 : 0,
      requiredFeatures.lift ? 1 : 0,
      requiredFeatures.tieDownStraps ? 1 : 0,
      dispatch.dispatchMode,
      dispatch.dispatchMode === 'auto' ? 'searching' : 'idle',
      dispatch.maxPrice,
      dispatch.minDriverRating,
      dispatch.preferredDriverIds,
      dispatch.excludedDriverIds,
      dispatch.autoAssign,
      dispatch.dispatchBatchSize,
      dispatch.offerTtlSeconds,
    ]
  );

  // Run the first search synchronously, in the same request, so the
  // shipper gets instant "ALIGO is searching"/"offer sent" feedback in the
  // create-listing response instead of waiting for the next scheduler
  // tick. Best-effort: a failure here doesn't fail listing creation —
  // dispatch_status was already defensively set to 'searching' above, and
  // the scheduler's orphaned-listing sweep (dispatchScheduler.js /
  // dispatchService.findOrphanedDispatchListingIds) picks it up regardless.
  if (dispatch.dispatchMode === 'auto' && dispatch.autoAssign) {
    // Lazy require to avoid a circular dependency (dispatchService itself
    // requires this module, for acceptListing) — see releaseListing below
    // for the same pattern.
    const dispatchService = require('./dispatchService');
    try {
      await dispatchService.startDispatch(info.lastInsertRowid);
    } catch (err) {
      console.error(`createListing: startDispatch failed for listing ${info.lastInsertRowid} —`, err.message);
    }
  }

  const listing = await findById(info.lastInsertRowid);
  return { ok: true, listing };
}

// Shipper corrects a mistake (wrong price, address, cargo type, etc.)
// — only while the listing is still open, since changing terms after a
// driver has committed would be unfair to them.
async function updateListing(shipperId, listingId, payload) {
  const error = validateListing(payload);
  if (error) {
    return { ok: false, error };
  }

  const {
    cargoType,
    description,
    pickup,
    dropoff,
    price,
    weightTons = null,
    pickupDeadline = null,
    contactPhone = null,
    contactPhone2 = null,
    requiredFeatures = {},
  } = payload;
  const { routeDistanceKm, routeDurationMin } = await computeRoute(pickup, dropoff);
  const result = await db.run(
    `UPDATE cargo_listings
     SET cargo_type = ?, description = ?, pickup_label = ?, pickup_lat = ?, pickup_lng = ?,
         dropoff_label = ?, dropoff_lat = ?, dropoff_lng = ?, price = ?, weight_tons = ?, pickup_deadline = ?,
         route_distance_km = ?, route_duration_min = ?, contact_phone = ?, contact_phone_2 = ?,
         requires_refrigeration = ?, requires_side_rear_tent = ?, requires_lift = ?, requires_tie_down_straps = ?
     WHERE id = ? AND shipper_id = ? AND status = 'open'`,
    [
      cargoType.trim(),
      description ? String(description).trim() : null,
      pickup.label.trim(),
      pickup.lat,
      pickup.lng,
      dropoff.label.trim(),
      dropoff.lat,
      dropoff.lng,
      price,
      weightTons,
      pickupDeadline ? new Date(pickupDeadline).toISOString() : null,
      routeDistanceKm,
      routeDurationMin,
      contactPhone ? contactPhone.trim() : null,
      contactPhone2 ? contactPhone2.trim() : null,
      requiredFeatures.refrigerated ? 1 : 0,
      requiredFeatures.sideRearTent ? 1 : 0,
      requiredFeatures.lift ? 1 : 0,
      requiredFeatures.tieDownStraps ? 1 : 0,
      listingId,
      shipperId,
    ]
  );

  if (result.changes === 0) {
    const existing = await db.get('SELECT id FROM cargo_listings WHERE id = ?', [
      listingId,
    ]);
    return { ok: false, reason: existing ? 'not_editable' : 'not_found' };
  }

  const listing = await findById(listingId);
  broadcastListing(listing);
  return { ok: true, listing };
}

// `overrideLocation` is the driver's live device GPS position (Mini App,
// browser Geolocation API), which is fresher than their saved profile
// address — a driver moves around, so "nearby" should reflect where they
// actually are right now, not where they were when they filled in their
// profile. Falls back to the profile address when GPS wasn't available
// (permission denied, unsupported, or the caller just didn't send one).
async function listNearby(driverId, overrideLocation) {
  // A driver who never finished onboarding (no vehicle on file, or an
  // incomplete profile) isn't a real operational driver yet — surfaced as
  // a distinct, structured reason rather than either silently showing
  // them every load (missing vehicle used to be treated as "unknown,
  // don't block" purely for *matching*, not for "should this account be
  // browsing at all") or a vague error.
  const driver = await userService.findById(driverId);
  const driverStatus = await onboardingService.getOnboardingStatus(driver);
  if (driverStatus.onboardingStatus !== 'completed') {
    return { ok: false, reason: 'profile_incomplete', onboardingStatus: driverStatus.onboardingStatus };
  }

  let originLat;
  let originLng;
  if (
    overrideLocation &&
    Number.isFinite(overrideLocation.lat) &&
    Number.isFinite(overrideLocation.lng)
  ) {
    originLat = overrideLocation.lat;
    originLng = overrideLocation.lng;
  } else if (driver.lat != null && driver.lng != null) {
    originLat = driver.lat;
    originLng = driver.lng;
  } else {
    // Onboarding is "complete" (location is informational-only there —
    // see onboardingService) but there's still no coordinate to measure
    // distance from and no live GPS override either.
    return {
      ok: false,
      error: 'Complete your profile address to see nearby loads.',
    };
  }

  const vehicle = await db.get('SELECT * FROM driver_vehicles WHERE user_id = ?', [
    driverId,
  ]);

  const rows = await db.all(`${LISTING_SELECT} WHERE cl.status = 'open'`);
  const listings = rows
    .filter(
      (row) =>
        driverMeetsRequirements(vehicle, row) &&
        !driverCapacityExceeded(vehicle, row) &&
        !isPickupDeadlineExpired(row)
    )
    .map((row) => ({
      ...row,
      distanceKm: haversineKm(originLat, originLng, row.pickup_lat, row.pickup_lng),
    }))
    .sort((a, b) => a.distanceKm - b.distanceKm);

  return { ok: true, listings };
}

// Pushes the listing's latest state to anyone (shipper or driver)
// currently watching it, so they don't have to poll to see a status
// change someone else made.
function broadcastListing(listing) {
  emitListingUpdated(listing.id, toPublicListing(listing));
}

async function acceptListing(driverId, listingId) {
  // Defense in depth: listNearby already hides mismatched loads, but a
  // driver could still hit this endpoint directly for a listing that
  // needs a capability their truck doesn't have.
  const listingRow = await db.get('SELECT * FROM cargo_listings WHERE id = ?', [
    listingId,
  ]);
  if (!listingRow) {
    return { ok: false, reason: 'not_found' };
  }
  // Defense in depth again: an auto-dispatch offer or the browse list
  // already excludes an onboarding-incomplete driver (see
  // matchScoreService/dispatchService and listNearby above), but this
  // endpoint is reachable directly too.
  const driver = await userService.findById(driverId);
  const driverStatus = await onboardingService.getOnboardingStatus(driver);
  if (driverStatus.onboardingStatus !== 'completed') {
    return { ok: false, reason: 'profile_incomplete', onboardingStatus: driverStatus.onboardingStatus };
  }
  const vehicle = await db.get('SELECT * FROM driver_vehicles WHERE user_id = ?', [
    driverId,
  ]);
  if (!driverMeetsRequirements(vehicle, listingRow)) {
    return { ok: false, reason: 'vehicle_mismatch' };
  }
  if (driverCapacityExceeded(vehicle, listingRow)) {
    return { ok: false, reason: 'capacity_mismatch' };
  }
  if (isPickupDeadlineExpired(listingRow)) {
    return { ok: false, reason: 'deadline_passed' };
  }

  const result = await db.run(
    "UPDATE cargo_listings SET status = 'accepted', driver_id = ? WHERE id = ? AND status = 'open'",
    [driverId, listingId]
  );

  if (result.changes === 0) {
    const existing = await db.get('SELECT id FROM cargo_listings WHERE id = ?', [
      listingId,
    ]);
    return { ok: false, reason: existing ? 'already_taken' : 'not_found' };
  }

  const listing = await findById(listingId);
  broadcastListing(listing);
  const acceptedTitle = 'Haydovchi topildi!';
  const acceptedBody = `${listing.driver_full_name || 'Haydovchi'} yukingizni qabul qildi.`;
  sendPush(listing.shipper_fcm_token, {
    title: acceptedTitle,
    body: acceptedBody,
    data: { listingId: String(listingId), type: 'accepted' },
  });
  notifyTelegram(listing.shipper_telegram_chat_id, `🚚 ${acceptedTitle}\n${acceptedBody}`);
  notificationService.create(listing.shipper_id, 'accepted', acceptedTitle, acceptedBody, {
    listingId,
  });
  return { ok: true, listing };
}

async function pickupListing(driverId, listingId) {
  const result = await db.run(
    "UPDATE cargo_listings SET status = 'in_transit' WHERE id = ? AND driver_id = ? AND status = 'accepted'",
    [listingId, driverId]
  );

  if (result.changes === 0) {
    const existing = await db.get('SELECT id FROM cargo_listings WHERE id = ?', [
      listingId,
    ]);
    return { ok: false, reason: existing ? 'not_your_delivery' : 'not_found' };
  }

  const listing = await findById(listingId);
  broadcastListing(listing);
  const pickupTitle = 'Yuk olib ketildi';
  const pickupBody = "Haydovchi yukingizni yuklab oldi va yo'lda.";
  sendPush(listing.shipper_fcm_token, {
    title: pickupTitle,
    body: pickupBody,
    data: { listingId: String(listingId), type: 'in_transit' },
  });
  notifyTelegram(listing.shipper_telegram_chat_id, `🚛 ${pickupBody}`);
  notificationService.create(listing.shipper_id, 'in_transit', pickupTitle, pickupBody, {
    listingId,
  });
  return { ok: true, listing };
}

async function completeListing(driverId, listingId) {
  // completed_at (not created_at, which is when the listing was *posted*)
  // is what monthly income/spending stats bucket by — see
  // dashboardService.getMonthlyStats.
  const result = await db.run(
    "UPDATE cargo_listings SET status = 'completed', completed_at = ? WHERE id = ? AND driver_id = ? AND status = 'in_transit'",
    [new Date().toISOString(), listingId, driverId]
  );

  if (result.changes === 0) {
    const existing = await db.get('SELECT id FROM cargo_listings WHERE id = ?', [
      listingId,
    ]);
    return { ok: false, reason: existing ? 'not_your_delivery' : 'not_found' };
  }

  const listing = await findById(listingId);
  broadcastListing(listing);
  const completeTitle = 'Yetkazib berildi!';
  const completeBody = 'Yukingiz muvaffaqiyatli yetkazildi.';
  sendPush(listing.shipper_fcm_token, {
    title: completeTitle,
    body: completeBody,
    data: { listingId: String(listingId), type: 'completed' },
  });
  notifyTelegram(listing.shipper_telegram_chat_id, `✅ ${completeBody}`);
  notificationService.create(listing.shipper_id, 'completed', completeTitle, completeBody, {
    listingId,
  });
  return { ok: true, listing };
}

// Shipper backs out — either before any driver has taken the listing, or
// after (e.g. the driver accepted and then went unresponsive/never showed
// up to pick up) — that gap used to leave a shipper with no in-app
// recourse but to wait indefinitely. Once the cargo is actually picked up
// (in_transit) it's too late to cancel from here; releaseListing is the
// driver's own equivalent for backing out on their end.
async function cancelListing(shipperId, listingId) {
  // Fetched before the update below clears driver_id, in case a driver
  // needs to be notified their accepted load was pulled out from under
  // them — LISTING_SELECT's join to the driver's contact info would
  // otherwise be unrecoverable once driver_id is null.
  const before = await findById(listingId);

  const result = await db.run(
    `UPDATE cargo_listings
     SET status = 'cancelled', driver_id = NULL, driver_lat = NULL,
         driver_lng = NULL, driver_location_updated_at = NULL
     WHERE id = ? AND shipper_id = ? AND status IN ('open', 'accepted')`,
    [listingId, shipperId]
  );

  if (result.changes === 0) {
    const existing = await db.get('SELECT id FROM cargo_listings WHERE id = ?', [
      listingId,
    ]);
    return { ok: false, reason: existing ? 'not_cancellable' : 'not_found' };
  }

  const listing = await findById(listingId);
  broadcastListing(listing);

  if (before.driver_id) {
    const cancelTitle = "Yuk bekor qilindi";
    const cancelBody = "Jo'natuvchi sizga tayinlangan yukni bekor qildi.";
    sendPush(before.driver_fcm_token, {
      title: cancelTitle,
      body: cancelBody,
      data: { listingId: String(listingId), type: 'cancelled' },
    });
    notifyTelegram(before.driver_telegram_chat_id, `❌ ${cancelTitle}. ${cancelBody}`);
    notificationService.create(before.driver_id, 'cancelled', cancelTitle, cancelBody, {
      listingId,
    });
  }

  return { ok: true, listing };
}

// Driver backs out after accepting — reopens the listing for other
// drivers rather than leaving the shipper stranded.
async function releaseListing(driverId, listingId) {
  const result = await db.run(
    `UPDATE cargo_listings
     SET status = 'open', driver_id = NULL, driver_lat = NULL,
         driver_lng = NULL, driver_location_updated_at = NULL
     WHERE id = ? AND driver_id = ? AND status IN ('accepted', 'in_transit')`,
    [listingId, driverId]
  );

  if (result.changes === 0) {
    const existing = await db.get('SELECT id FROM cargo_listings WHERE id = ?', [
      listingId,
    ]);
    return { ok: false, reason: existing ? 'not_your_delivery' : 'not_found' };
  }

  const listing = await findById(listingId);
  broadcastListing(listing);
  const releaseTitle = 'Haydovchi voz kechdi';
  const releaseBody = "Yukingiz yana ochiq e'lonlar ro'yxatiga qaytdi.";
  sendPush(listing.shipper_fcm_token, {
    title: releaseTitle,
    body: releaseBody,
    data: { listingId: String(listingId), type: 'open' },
  });
  notifyTelegram(listing.shipper_telegram_chat_id, `↩️ ${releaseTitle}. ${releaseBody}`);
  notificationService.create(listing.shipper_id, 'open', releaseTitle, releaseBody, {
    listingId,
  });

  // Driver backing out post-accept shouldn't orphan an auto-dispatch
  // listing in dispatch_status='matched' — put it right back into the
  // search (the releasing driver won't be re-offered: findEligibleCandidates
  // excludes anyone who already has an offer row for this listing).
  if (listing.dispatch_mode === 'auto') {
    const dispatchService = require('./dispatchService');
    try {
      await dispatchService.resumeAfterRelease(listingId);
    } catch (err) {
      console.error(`releaseListing: resumeAfterRelease failed for listing ${listingId} —`, err.message);
    }
  }

  return { ok: true, listing };
}

async function updateDriverLocation(driverId, listingId, lat, lng) {
  const updatedAt = new Date().toISOString();
  const result = await db.run(
    `UPDATE cargo_listings
     SET driver_lat = ?, driver_lng = ?, driver_location_updated_at = ?
     WHERE id = ? AND driver_id = ? AND status IN ('accepted', 'in_transit')`,
    [lat, lng, updatedAt, listingId, driverId]
  );

  if (result.changes === 0) {
    const existing = await db.get('SELECT id FROM cargo_listings WHERE id = ?', [
      listingId,
    ]);
    return { ok: false, reason: existing ? 'not_your_delivery' : 'not_found' };
  }

  emitListingLocation(listingId, { lat, lng, updatedAt });
  const listing = await findById(listingId);
  return { ok: true, listing };
}

// Either party rates the other once a listing is completed. Upserts on
// (listing_id, rater_id) so re-submitting edits the existing rating
// instead of erroring or creating a duplicate.
async function rateListing(raterId, listingId, { stars, comment }) {
  if (!Number.isInteger(stars) || stars < 1 || stars > 5) {
    return { ok: false, error: 'Stars must be an integer between 1 and 5.' };
  }

  const listing = await findById(listingId);
  if (!listing) {
    return { ok: false, reason: 'not_found' };
  }
  if (listing.status !== 'completed') {
    return { ok: false, reason: 'not_completed' };
  }

  let rateeId;
  let rateeToken;
  let rateeChatId;
  if (listing.shipper_id === raterId) {
    rateeId = listing.driver_id;
    rateeToken = listing.driver_fcm_token;
    rateeChatId = listing.driver_telegram_chat_id;
  } else if (listing.driver_id === raterId) {
    rateeId = listing.shipper_id;
    rateeToken = listing.shipper_fcm_token;
    rateeChatId = listing.shipper_telegram_chat_id;
  } else {
    return { ok: false, reason: 'forbidden' };
  }

  await db.run(
    `INSERT INTO ratings (listing_id, rater_id, ratee_id, stars, comment)
     VALUES (?, ?, ?, ?, ?)
     ON CONFLICT (listing_id, rater_id)
     DO UPDATE SET stars = excluded.stars, comment = excluded.comment`,
    [listingId, raterId, rateeId, stars, comment ? String(comment).trim() : null]
  );

  const rateTitle = 'Yangi baho';
  const rateBody = `Sizga ${stars}★ baho berildi.`;
  sendPush(rateeToken, {
    title: rateTitle,
    body: rateBody,
    data: { listingId: String(listingId), type: 'rated' },
  });
  notifyTelegram(rateeChatId, `⭐ ${rateBody}`);
  notificationService.create(rateeId, 'rated', rateTitle, rateBody, { listingId });

  const updatedListing = await findById(listingId);
  const [withRating] = await attachMyRatings([updatedListing], raterId);
  return { ok: true, listing: withRating };
}

// Batches "did I already rate this listing" onto a list of rows so list
// endpoints don't need one query per listing.
async function attachMyRatings(rows, userId) {
  if (rows.length === 0) return rows;
  const ids = rows.map((r) => r.id);
  const placeholders = ids.map(() => '?').join(',');
  const myRatings = await db.all(
    `SELECT listing_id, stars, comment FROM ratings WHERE rater_id = ? AND listing_id IN (${placeholders})`,
    [userId, ...ids]
  );
  const byListingId = new Map(myRatings.map((r) => [r.listing_id, r]));
  return rows.map((r) => ({ ...r, my_rating: byListingId.get(r.id) ?? null }));
}

async function getById(userId, listingId) {
  const listing = await findById(listingId);
  if (!listing) {
    return { ok: false, reason: 'not_found' };
  }
  if (listing.shipper_id !== userId && listing.driver_id !== userId) {
    return { ok: false, reason: 'forbidden' };
  }
  const [withRating] = await attachMyRatings([listing], userId);
  return { ok: true, listing: withRating };
}

async function listMine(shipperId) {
  const rows = await db.all(
    `${LISTING_SELECT} WHERE cl.shipper_id = ? ORDER BY cl.created_at DESC, cl.id DESC`,
    [shipperId]
  );
  return attachMyRatings(rows, shipperId);
}

async function listMineAsDriver(driverId) {
  const rows = await db.all(
    `${LISTING_SELECT} WHERE cl.driver_id = ? ORDER BY cl.created_at DESC, cl.id DESC`,
    [driverId]
  );
  return attachMyRatings(rows, driverId);
}

// Postgres returns AVG()/COUNT() as numeric strings (to avoid silent
// precision loss) while better-sqlite3 returns real JS numbers for the
// same query — normalize here so the JSON contract (and the Dart
// `as num?` casts that parse it) doesn't depend on which DB is active.
function toNumberOrNull(value) {
  return value == null ? null : Number(value);
}

function toPublicListing(row, viewerId) {
  const isMatched = row.status !== 'open';
  // The shipper who posted this listing can set a contact number specific
  // to it (e.g. a warehouse loader who isn't them, not just their own
  // account phone), plus an optional second one — see createListing's
  // contactPhone/contactPhone2. Only they (viewerId === shipper) get these
  // raw so the edit form can prefill them, at any status; a matched driver
  // never sees this field directly, only the `shipper` block below, which
  // already applies the same values as the effective contact number.
  const isOwner = viewerId != null && viewerId === row.shipper_id;
  return {
    id: row.id,
    shipperId: row.shipper_id,
    cargoType: row.cargo_type,
    description: row.description,
    pickup: { label: row.pickup_label, lat: row.pickup_lat, lng: row.pickup_lng },
    dropoff: { label: row.dropoff_label, lat: row.dropoff_lat, lng: row.dropoff_lng },
    price: row.price,
    weightTons: row.weight_tons ?? null,
    pickupDeadline: row.pickup_deadline ?? null,
    contactPhone: isOwner ? (row.contact_phone ?? null) : null,
    contactPhone2: isOwner ? (row.contact_phone_2 ?? null) : null,
    status: row.status,
    driverId: row.driver_id,
    // Owner-only, same reasoning as contactPhone above — dispatch controls
    // (max price, preferred/excluded drivers, etc.) are the shipper's own
    // settings for this listing, not something a browsing driver needs.
    dispatchMode: row.dispatch_mode ?? 'manual',
    dispatchStatus: row.dispatch_status ?? 'idle',
    maxPrice: isOwner ? toNumberOrNull(row.max_price) : null,
    minDriverRating: isOwner ? toNumberOrNull(row.min_driver_rating) : null,
    autoAssign: isOwner ? !!row.auto_assign : null,
    dispatchBatchSize: isOwner ? row.dispatch_batch_size ?? null : null,
    distanceKm: row.distanceKm ?? null,
    // Real routed pickup→dropoff distance/duration (Mapbox, computed once
    // at creation/edit time — see computeRoute) — distinct from
    // distanceKm above, which is how far *this driver* currently is from
    // the pickup point.
    routeDistanceKm: toNumberOrNull(row.route_distance_km),
    routeDurationMin: toNumberOrNull(row.route_duration_min),
    createdAt: row.created_at,
    // Only set once, when completeListing() runs — distinct from
    // createdAt (when the listing was *posted*). This is what a payment
    // history screen sorts/displays by, since that's the date the
    // transaction actually happened.
    completedAt: row.completed_at ?? null,
    requiredFeatures: {
      refrigerated: !!row.requires_refrigeration,
      sideRearTent: !!row.requires_side_rear_tent,
      lift: !!row.requires_lift,
      tieDownStraps: !!row.requires_tie_down_straps,
    },
    // Only reveal contact details once the two parties are actually
    // matched — not while a listing is still open and unclaimed. `phone`
    // prefers the listing's own contactPhone override over the shipper's
    // account phone, since that's the number they actually want reached
    // for this particular load.
    shipper: isMatched
      ? {
          fullName: row.shipper_full_name,
          phone: row.contact_phone || row.shipper_phone,
          phone2: row.contact_phone_2 ?? null,
          ratingAvg: toNumberOrNull(row.shipper_rating_avg),
          ratingCount: toNumberOrNull(row.shipper_rating_count) ?? 0,
        }
      : null,
    driver: isMatched && row.driver_id
      ? {
          fullName: row.driver_full_name,
          phone: row.driver_phone,
          ratingAvg: toNumberOrNull(row.driver_rating_avg),
          ratingCount: toNumberOrNull(row.driver_rating_count) ?? 0,
        }
      : null,
    driverLocation: isMatched && row.driver_lat != null && row.driver_lng != null
      ? {
          lat: row.driver_lat,
          lng: row.driver_lng,
          updatedAt: row.driver_location_updated_at,
        }
      : null,
    myRating: row.my_rating
      ? { stars: row.my_rating.stars, comment: row.my_rating.comment }
      : null,
  };
}

module.exports = {
  haversineKm,
  createListing,
  updateListing,
  listNearby,
  acceptListing,
  pickupListing,
  completeListing,
  cancelListing,
  releaseListing,
  updateDriverLocation,
  rateListing,
  getById,
  listMine,
  listMineAsDriver,
  toPublicListing,
  // Exported so matchScoreService/dispatchService can reuse the exact same
  // eligibility rules the manual browse/accept path already enforces,
  // instead of re-deriving them.
  driverMeetsRequirements,
  driverCapacityExceeded,
  isPickupDeadlineExpired,
  findById,
  broadcastListing,
};
