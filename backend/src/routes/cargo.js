const express = require('express');
const { rateLimit, ipKeyGenerator } = require('express-rate-limit');

const { requireAuth } = require('../middleware/auth');
const cargoListingService = require('../services/cargoListingService');
const pricingService = require('../services/pricingService');
const userService = require('../services/userService');
const dispatchService = require('../services/dispatchService');
const { t } = require('../i18n');

const router = express.Router();

// Anonymous visitors on the public landing page (landing/app.js) can
// tweak the calculator's inputs a few times per visit; this just bounds
// how much anonymous traffic can drive calls to the metered Mapbox
// Directions API via pricingService.fetchRouteDistanceKm.
const publicEstimateLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 60,
  keyGenerator: (req) => ipKeyGenerator(req.ip),
  message: (req) => ({
    error: t('Too many requests. Please try again later.', req.locale),
  }),
});

async function requireRole(req, res, role) {
  const user = await userService.findById(req.userId);
  if (!user || user.role !== role) {
    res
      .status(403)
      .json({ error: t(`Only ${role}s can perform this action.`, req.locale) });
    return null;
  }
  return user;
}

function parseNumber(value) {
  const num = Number(value);
  return Number.isFinite(num) ? num : null;
}

function parseBool(value) {
  return value === true || value === 'true';
}

// Structured, machine-readable form of "finish onboarding first" — reused
// everywhere cargoListingService/profileService return reason:
// 'profile_incomplete', so the app can route straight to the right
// onboarding step (see onboardingService.js) instead of just showing a
// generic error string.
function sendProfileIncomplete(res, req, result) {
  return res.status(403).json({
    error: t('Please complete your profile before doing this.', req.locale),
    code: 'PROFILE_INCOMPLETE',
    onboardingStatus: result.onboardingStatus,
  });
}

function requiredFeaturesFromQuery(query) {
  return {
    refrigerated: parseBool(query.refrigerated),
    sideRearTent: parseBool(query.sideRearTent),
    lift: parseBool(query.lift),
    tieDownStraps: parseBool(query.tieDownStraps),
  };
}

async function estimateHandler(req, res) {
  const { cargoType, pickupLat, pickupLng, dropoffLat, dropoffLng, weightTons } = req.query;

  const pickup = { lat: parseNumber(pickupLat), lng: parseNumber(pickupLng) };
  const dropoff = { lat: parseNumber(dropoffLat), lng: parseNumber(dropoffLng) };
  if (
    typeof cargoType !== 'string' ||
    !cargoType.trim() ||
    pickup.lat == null ||
    pickup.lng == null ||
    dropoff.lat == null ||
    dropoff.lng == null
  ) {
    return res.status(400).json({
      error: t(
        'cargoType, pickup and dropoff coordinates are required.',
        req.locale
      ),
    });
  }

  try {
    const { distanceKm, durationMin } = await pricingService.fetchRouteDistanceKm(pickup, dropoff);
    const suggestedPrice = pricingService.estimatePrice(
      cargoType,
      distanceKm,
      requiredFeaturesFromQuery(req.query),
      parseNumber(weightTons)
    );
    return res.json({ distanceKm, durationMin, suggestedPrice });
  } catch (err) {
    console.error(err);
    return res
      .status(502)
      .json({ error: t('Could not estimate a price right now.', req.locale) });
  }
}

router.get('/estimate', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'shipper');
  if (!user) return;
  return estimateHandler(req, res);
});

// Unauthenticated equivalent of /estimate, for the public landing page's
// price calculator (landing/app.js) — a visitor browsing aligoo.uz has
// no session yet, so the shipper-only /estimate above is unusable there.
router.get('/public-estimate', publicEstimateLimiter, estimateHandler);

router.post('/', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'shipper');
  if (!user) return;

  const {
    cargoType,
    description,
    pickup,
    dropoff,
    price,
    weightTons,
    pickupDeadline,
    contactPhone,
    contactPhone2,
    requiredFeatures,
    // Auto-dispatch controls — all optional; omitting every one of these
    // preserves today's exact manual-listing behavior (see
    // cargoListingService.normalizeDispatchOptions).
    dispatchMode,
    maxPrice,
    minDriverRating,
    preferredDriverIds,
    excludedDriverIds,
    autoAssign,
    dispatchBatchSize,
    offerTtlSeconds,
  } = req.body || {};
  const result = await cargoListingService.createListing(req.userId, {
    cargoType,
    description,
    pickup,
    dropoff,
    price,
    weightTons,
    pickupDeadline,
    contactPhone,
    contactPhone2,
    requiredFeatures,
    dispatchMode,
    maxPrice,
    minDriverRating,
    preferredDriverIds,
    excludedDriverIds,
    autoAssign,
    dispatchBatchSize,
    offerTtlSeconds,
  });

  if (!result.ok) {
    if (result.reason === 'profile_incomplete') {
      return sendProfileIncomplete(res, req, result);
    }
    return res.status(400).json({ error: t(result.error, req.locale) });
  }
  return res
    .status(201)
    .json({ listing: cargoListingService.toPublicListing(result.listing, req.userId) });
});

router.put('/:id', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'shipper');
  if (!user) return;

  const listingId = Number(req.params.id);
  if (!Number.isInteger(listingId)) {
    return res.status(400).json({ error: t('Invalid listing id.', req.locale) });
  }

  const {
    cargoType,
    description,
    pickup,
    dropoff,
    price,
    weightTons,
    pickupDeadline,
    contactPhone,
    contactPhone2,
    requiredFeatures,
  } = req.body || {};
  const result = await cargoListingService.updateListing(req.userId, listingId, {
    cargoType,
    description,
    pickup,
    dropoff,
    price,
    weightTons,
    pickupDeadline,
    contactPhone,
    contactPhone2,
    requiredFeatures,
  });

  if (!result.ok) {
    if (result.reason === 'not_found') {
      return res.status(404).json({ error: t('Listing not found.', req.locale) });
    }
    if (result.reason === 'not_editable') {
      return res.status(409).json({
        error: t(
          'This listing can no longer be edited — a driver may have already accepted it.',
          req.locale
        ),
      });
    }
    return res.status(400).json({ error: t(result.error, req.locale) });
  }
  return res.json({ listing: cargoListingService.toPublicListing(result.listing, req.userId) });
});

router.get('/nearby', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'driver');
  if (!user) return;

  const lat = parseNumber(req.query.lat);
  const lng = parseNumber(req.query.lng);
  const overrideLocation = lat != null && lng != null ? { lat, lng } : null;

  const result = await cargoListingService.listNearby(req.userId, overrideLocation);
  if (!result.ok) {
    if (result.reason === 'profile_incomplete') {
      return sendProfileIncomplete(res, req, result);
    }
    return res.status(400).json({ error: t(result.error, req.locale) });
  }
  return res.json({
    listings: result.listings.map((row) => cargoListingService.toPublicListing(row, req.userId)),
  });
});

router.post('/:id/accept', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'driver');
  if (!user) return;

  const listingId = Number(req.params.id);
  if (!Number.isInteger(listingId)) {
    return res.status(400).json({ error: t('Invalid listing id.', req.locale) });
  }

  const result = await cargoListingService.acceptListing(req.userId, listingId);
  if (!result.ok) {
    if (result.reason === 'not_found') {
      return res.status(404).json({ error: t('Listing not found.', req.locale) });
    }
    if (result.reason === 'profile_incomplete') {
      return sendProfileIncomplete(res, req, result);
    }
    if (result.reason === 'vehicle_mismatch') {
      return res.status(409).json({
        error: t(
          'Your vehicle does not have a capability this load requires.',
          req.locale
        ),
        reason: 'vehicle_mismatch',
      });
    }
    if (result.reason === 'capacity_mismatch') {
      return res.status(409).json({
        error: t(
          'This load is heavier than your registered vehicle capacity.',
          req.locale
        ),
        reason: 'capacity_mismatch',
      });
    }
    if (result.reason === 'deadline_passed') {
      return res.status(409).json({
        error: t(
          "This load's pickup deadline has already passed.",
          req.locale
        ),
        reason: 'deadline_passed',
      });
    }
    return res.status(409).json({
      error: t('This load was already accepted by another driver.', req.locale),
      reason: 'already_taken',
    });
  }
  return res.json({ listing: cargoListingService.toPublicListing(result.listing, req.userId) });
});

router.post('/:id/pickup', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'driver');
  if (!user) return;

  const listingId = Number(req.params.id);
  if (!Number.isInteger(listingId)) {
    return res.status(400).json({ error: t('Invalid listing id.', req.locale) });
  }

  const result = await cargoListingService.pickupListing(req.userId, listingId);
  if (!result.ok) {
    if (result.reason === 'not_found') {
      return res.status(404).json({ error: t('Listing not found.', req.locale) });
    }
    return res.status(409).json({
      error: t(
        'This delivery is not currently assigned to you, or was already picked up.',
        req.locale
      ),
      reason: 'not_your_delivery',
    });
  }
  return res.json({ listing: cargoListingService.toPublicListing(result.listing, req.userId) });
});

router.post('/:id/complete', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'driver');
  if (!user) return;

  const listingId = Number(req.params.id);
  if (!Number.isInteger(listingId)) {
    return res.status(400).json({ error: t('Invalid listing id.', req.locale) });
  }

  const result = await cargoListingService.completeListing(req.userId, listingId);
  if (!result.ok) {
    if (result.reason === 'not_found') {
      return res.status(404).json({ error: t('Listing not found.', req.locale) });
    }
    return res.status(409).json({
      error: t(
        'This delivery is not currently assigned to you, or the cargo has not been picked up yet.',
        req.locale
      ),
      reason: 'not_your_delivery',
    });
  }
  return res.json({ listing: cargoListingService.toPublicListing(result.listing, req.userId) });
});

router.post('/:id/cancel', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'shipper');
  if (!user) return;

  const listingId = Number(req.params.id);
  if (!Number.isInteger(listingId)) {
    return res.status(400).json({ error: t('Invalid listing id.', req.locale) });
  }

  const result = await cargoListingService.cancelListing(req.userId, listingId);
  if (!result.ok) {
    if (result.reason === 'not_found') {
      return res.status(404).json({ error: t('Listing not found.', req.locale) });
    }
    return res.status(409).json({
      error: t(
        'This listing can no longer be cancelled — the cargo may have already been picked up.',
        req.locale
      ),
      reason: 'not_cancellable',
    });
  }
  return res.json({ listing: cargoListingService.toPublicListing(result.listing, req.userId) });
});

router.post('/:id/release', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'driver');
  if (!user) return;

  const listingId = Number(req.params.id);
  if (!Number.isInteger(listingId)) {
    return res.status(400).json({ error: t('Invalid listing id.', req.locale) });
  }

  const result = await cargoListingService.releaseListing(req.userId, listingId);
  if (!result.ok) {
    if (result.reason === 'not_found') {
      return res.status(404).json({ error: t('Listing not found.', req.locale) });
    }
    return res.status(409).json({
      error: t('This delivery is not currently assigned to you.', req.locale),
      reason: 'not_your_delivery',
    });
  }
  return res.json({ listing: cargoListingService.toPublicListing(result.listing, req.userId) });
});

router.post('/:id/rate', requireAuth, async (req, res) => {
  const listingId = Number(req.params.id);
  if (!Number.isInteger(listingId)) {
    return res.status(400).json({ error: t('Invalid listing id.', req.locale) });
  }

  const { stars, comment } = req.body || {};
  const result = await cargoListingService.rateListing(req.userId, listingId, {
    stars,
    comment,
  });
  if (!result.ok) {
    if (result.reason === 'not_found') {
      return res.status(404).json({ error: t('Listing not found.', req.locale) });
    }
    if (result.reason === 'not_completed') {
      return res
        .status(409)
        .json({ error: t('You can only rate a completed delivery.', req.locale) });
    }
    if (result.reason === 'forbidden') {
      return res
        .status(403)
        .json({ error: t('You are not part of this listing.', req.locale) });
    }
    return res.status(400).json({ error: t(result.error, req.locale) });
  }
  return res.json({ listing: cargoListingService.toPublicListing(result.listing, req.userId) });
});

router.post('/:id/location', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'driver');
  if (!user) return;

  const listingId = Number(req.params.id);
  if (!Number.isInteger(listingId)) {
    return res.status(400).json({ error: t('Invalid listing id.', req.locale) });
  }

  const { lat, lng } = req.body || {};
  if (typeof lat !== 'number' || typeof lng !== 'number') {
    return res.status(400).json({ error: t('lat and lng must be numbers.', req.locale) });
  }

  const result = await cargoListingService.updateDriverLocation(
    req.userId,
    listingId,
    lat,
    lng
  );
  if (!result.ok) {
    if (result.reason === 'not_found') {
      return res.status(404).json({ error: t('Listing not found.', req.locale) });
    }
    return res.status(409).json({
      error: t(
        'This delivery is not currently assigned to you, or is not active.',
        req.locale
      ),
      reason: 'not_your_delivery',
    });
  }
  return res.json({ listing: cargoListingService.toPublicListing(result.listing, req.userId) });
});

// Current auto-dispatch progress for one listing — the data source for
// the dashboard's "N drivers analyzed, offer sent, waiting for
// confirmation" status copy. Access-controlled like GET /:id (only the
// shipper who posted it, at least until it's matched to a driver).
router.get('/:id/dispatch', requireAuth, async (req, res) => {
  const listingId = Number(req.params.id);
  if (!Number.isInteger(listingId)) {
    return res.status(400).json({ error: t('Invalid listing id.', req.locale) });
  }
  const access = await cargoListingService.getById(req.userId, listingId);
  if (!access.ok) {
    if (access.reason === 'not_found') {
      return res.status(404).json({ error: t('Listing not found.', req.locale) });
    }
    return res
      .status(403)
      .json({ error: t('You do not have access to this listing.', req.locale) });
  }
  const status = await dispatchService.getDispatchStatus(listingId);
  return res.json(status);
});

// A driver's currently pending system-sent offers — "ALIGO brings work to
// you" instead of the driver having to browse for it.
router.get('/offers/mine', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'driver');
  if (!user) return;
  const offers = await dispatchService.listPendingOffersForDriver(req.userId);
  return res.json({ offers });
});

router.post('/offers/:offerId/accept', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'driver');
  if (!user) return;

  const offerId = Number(req.params.offerId);
  if (!Number.isInteger(offerId)) {
    return res.status(400).json({ error: t('Invalid offer id.', req.locale) });
  }
  const result = await dispatchService.respondToOffer(req.userId, offerId, 'accept');
  if (!result.ok) {
    return res.status(409).json({
      error: t('This offer is no longer available.', req.locale),
      reason: result.reason,
    });
  }
  return res.json({ listing: cargoListingService.toPublicListing(result.listing, req.userId) });
});

router.post('/offers/:offerId/decline', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'driver');
  if (!user) return;

  const offerId = Number(req.params.offerId);
  if (!Number.isInteger(offerId)) {
    return res.status(400).json({ error: t('Invalid offer id.', req.locale) });
  }
  const result = await dispatchService.respondToOffer(req.userId, offerId, 'decline');
  if (!result.ok) {
    return res.status(409).json({
      error: t('This offer is no longer available.', req.locale),
      reason: result.reason,
    });
  }
  return res.json({ ok: true });
});

router.get('/mine', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'shipper');
  if (!user) return;

  const rows = await cargoListingService.listMine(req.userId);
  return res.json({ listings: rows.map((row) => cargoListingService.toPublicListing(row, req.userId)) });
});

router.get('/deliveries', requireAuth, async (req, res) => {
  const user = await requireRole(req, res, 'driver');
  if (!user) return;

  const rows = await cargoListingService.listMineAsDriver(req.userId);
  return res.json({ listings: rows.map((row) => cargoListingService.toPublicListing(row, req.userId)) });
});

// Wildcard GET /:id must be declared last among GET routes so it doesn't
// shadow the literal paths above (/nearby, /mine, /deliveries). Either the
// shipper or the assigned driver may fetch a listing this way, so it's
// authorized via getById rather than requireRole.
router.get('/:id', requireAuth, async (req, res) => {
  const listingId = Number(req.params.id);
  if (!Number.isInteger(listingId)) {
    return res.status(400).json({ error: t('Invalid listing id.', req.locale) });
  }

  const result = await cargoListingService.getById(req.userId, listingId);
  if (!result.ok) {
    if (result.reason === 'not_found') {
      return res.status(404).json({ error: t('Listing not found.', req.locale) });
    }
    return res
      .status(403)
      .json({ error: t('You do not have access to this listing.', req.locale) });
  }
  return res.json({ listing: cargoListingService.toPublicListing(result.listing, req.userId) });
});

module.exports = router;
