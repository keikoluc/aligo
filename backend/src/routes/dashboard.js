const express = require('express');

const { requireAuth } = require('../middleware/auth');
const dashboardService = require('../services/dashboardService');
const notificationService = require('../services/notificationService');
const cargoListingService = require('../services/cargoListingService');

const router = express.Router();

function parseCoord(value) {
  const num = Number(value);
  return Number.isFinite(num) ? num : null;
}

// Recency-weighted "recommended" flag for a driver's matched-cargo list —
// same transparent scoring idea as dashboardService's driver ranking, kept
// here since it needs cargoListingService's already-public listing shape.
function markRecommended(listings, limit = 3) {
  const now = Date.now();
  const scored = listings
    .map((listing) => {
      const ageHours = (now - new Date(listing.createdAt).getTime()) / 3_600_000;
      const distanceScore = 1 / (1 + (listing.distanceKm ?? 50));
      const recencyScore = 1 / (1 + Math.max(ageHours, 0));
      return { listing, score: distanceScore * 0.7 + recencyScore * 0.3 };
    })
    .sort((a, b) => b.score - a.score)
    .slice(0, limit)
    .map((s) => s.listing.id);
  const recommendedIds = new Set(scored);
  return listings.map((listing) => ({
    ...listing,
    recommended: recommendedIds.has(listing.id),
  }));
}

// One aggregated payload for the whole Home dashboard so the app only
// needs a single round trip on launch/refresh, mirroring the aggregation
// style already used for the admin panel's stats/analytics endpoints.
router.get('/home', requireAuth, async (req, res) => {
  const user = req.user;
  const lat = parseCoord(req.query.lat) ?? user.lat;
  const lng = parseCoord(req.query.lng) ?? user.lng;

  const [badges, trendingRoutes, priceAnalytics] = await Promise.all([
    notificationService.unreadCounts(user.id),
    dashboardService.getTrendingRoutes(),
    dashboardService.getPriceAnalytics(),
  ]);
  const base = { badges, trendingRoutes, priceAnalytics };

  if (lat == null || lng == null) {
    return res.json({ ...base, nearbyDrivers: [], nearbyCargo: [], urgentCargo: [] });
  }

  if (user.role === 'shipper') {
    const [nearbyDrivers, nearbyCargo] = await Promise.all([
      dashboardService.listNearbyDrivers(lat, lng),
      dashboardService.listNearbyCargo(lat, lng),
    ]);
    return res.json({ ...base, nearbyDrivers, nearbyCargo, urgentCargo: [] });
  }

  // Driver: "nearbyCargo" here means loads they actually qualify for
  // (same vehicle-requirement filtering as GET /cargo/nearby), not the
  // shipper's unfiltered market-activity view.
  const [nearbyResult, urgentCargo] = await Promise.all([
    cargoListingService.listNearby(user.id, { lat, lng }),
    dashboardService.getUrgentCargo(lat, lng),
  ]);
  const nearbyCargo = nearbyResult.ok
    ? markRecommended(nearbyResult.listings.map(cargoListingService.toPublicListing))
    : [];

  return res.json({ ...base, nearbyDrivers: [], nearbyCargo, urgentCargo });
});

module.exports = router;
