const express = require('express');

const { requireAuth } = require('../middleware/auth');
const dashboardService = require('../services/dashboardService');
const notificationService = require('../services/notificationService');
const cargoListingService = require('../services/cargoListingService');
const { computeMatchScore, fetchDriverStats } = require('../services/matchScoreService');
const driverPreferencesService = require('../services/driverPreferencesService');
const db = require('../db');

const router = express.Router();

function parseCoord(value) {
  const num = Number(value);
  return Number.isFinite(num) ? num : null;
}

// Ranks a driver's matched-cargo list with the same shared scorer the
// auto-dispatch engine actually acts on (matchScoreService), instead of
// the standalone distance+recency heuristic this used to be — so the
// "recommended" flag here means the same thing it means everywhere else.
async function markRecommended(driverUser, listingRows, limit = 3) {
  const [vehicle, preferencesRow, driverStats] = await Promise.all([
    db.get('SELECT * FROM driver_vehicles WHERE user_id = ?', [driverUser.id]),
    driverPreferencesService.findRawByUserId(driverUser.id),
    fetchDriverStats(driverUser.id),
  ]);

  const scored = listingRows
    .map((listingRow) => ({
      listingRow,
      total: computeMatchScore({
        listing: listingRow,
        driver: driverUser,
        vehicle,
        driverPreferences: preferencesRow,
        driverStats,
      }).total,
    }))
    .sort((a, b) => b.total - a.total)
    .slice(0, limit)
    .map((s) => s.listingRow.id);
  const recommendedIds = new Set(scored);

  return listingRows.map((listingRow) => ({
    ...cargoListingService.toPublicListing(listingRow),
    distanceKm: listingRow.distanceKm ?? null,
    recommended: recommendedIds.has(listingRow.id),
  }));
}

// One aggregated payload for the whole Home dashboard so the app only
// needs a single round trip on launch/refresh, mirroring the aggregation
// style already used for the admin panel's stats/analytics endpoints.
router.get('/home', requireAuth, async (req, res) => {
  const user = req.user;
  const lat = parseCoord(req.query.lat) ?? user.lat;
  const lng = parseCoord(req.query.lng) ?? user.lng;

  const [badges, trendingRoutes, priceAnalytics, monthlyStats] = await Promise.all([
    notificationService.unreadCounts(user.id),
    dashboardService.getTrendingRoutes(),
    dashboardService.getPriceAnalytics(),
    dashboardService.getMonthlyStats(user.id, user.role),
  ]);
  const base = { badges, trendingRoutes, priceAnalytics, monthlyStats };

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
  // Scored against the driver's *resolved* location (GPS override if sent,
  // else profile address — same precedence listNearby itself used above),
  // not necessarily the stale lat/lng on the account row.
  const nearbyCargo = nearbyResult.ok
    ? await markRecommended({ ...user, lat, lng }, nearbyResult.listings)
    : [];

  return res.json({ ...base, nearbyDrivers: [], nearbyCargo, urgentCargo });
});

module.exports = router;
