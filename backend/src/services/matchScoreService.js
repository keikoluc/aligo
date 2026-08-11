const db = require('../db');
const {
  haversineKm,
  driverMeetsRequirements,
  driverCapacityExceeded,
  isPickupDeadlineExpired,
} = require('./cargoListingService');
const { parseJsonArray } = require('./driverPreferencesService');
const { computeOnboardingStatus } = require('./onboardingService');

// The single source of truth for "how good a fit is this driver for this
// cargo?" — used both by the auto-dispatch engine (dispatchService) to
// actually rank and select who gets an offer, and by the dashboard's
// "AI match" badges (replacing the two heuristics that used to live,
// duplicated, in dashboardService.score() and routes/dashboard.js's
// markRecommended()). Deterministic, rule-based, no ML — see the plan's
// explicit "AI should not be the core" constraint for v1.
//
// Pure and synchronous by design (no I/O) so it's trivially unit-testable;
// callers fetch whatever DB rows they need and pass them in.

const WEIGHTS = {
  distance: 0.25,
  price: 0.15,
  rating: 0.15,
  acceptanceRate: 0.15,
  preferredRoute: 0.1,
  deadlineUrgency: 0.1,
  returnTripFit: 0.1,
};

const PREFERRED_DRIVER_BONUS = 0.05;
const AVG_ROAD_SPEED_KMH = 50; // conservative, for ETA-vs-deadline headroom only

function toNumberOrNull(value) {
  return value == null || value === '' ? null : Number(value);
}

function computePriceScore(listing, driverPreferences) {
  const minPrice = driverPreferences?.min_price;
  if (minPrice == null || minPrice <= 0) return 0.7; // no floor declared — neutral
  const ratio = listing.price / minPrice;
  // Right at the driver's floor scores 0.5; comfortably above it climbs to 1.
  return Math.max(0, Math.min(1, 0.5 + (ratio - 1) * 0.5));
}

function computeRatingScore(ratingAvg) {
  // Unrated (new) drivers get a neutral-ish default rather than being
  // punished into permanent low ranking — same "unknown doesn't block"
  // philosophy the existing capacity-matching code already uses.
  return ratingAvg != null ? Math.max(0, Math.min(1, ratingAvg / 5)) : 0.6;
}

function computeAcceptanceScore(driverStats) {
  const accepted = driverStats?.accepted || 0;
  const declined = driverStats?.declined || 0;
  const expired = driverStats?.expired || 0;
  const resolved = accepted + declined + expired;
  if (resolved === 0) return 0.7; // no history yet — don't cold-start-punish
  return accepted / resolved;
}

function computePreferredRouteScore(listing, driverPreferences) {
  const regions = parseJsonArray(driverPreferences?.preferred_regions);
  if (regions.length === 0) return 0.5; // no preference declared — neutral
  const pickup = String(listing.pickup_label || '').toLowerCase();
  const dropoff = String(listing.dropoff_label || '').toLowerCase();
  const matches = regions.some((region) => {
    const needle = String(region).toLowerCase().trim();
    return needle && (pickup.includes(needle) || dropoff.includes(needle));
  });
  return matches ? 1 : 0.3;
}

function computeDeadlineUrgencyScore(listing, distanceKm) {
  if (!listing.pickup_deadline) return 0.5; // no deadline pressure either way
  const hoursUntilDeadline =
    (new Date(listing.pickup_deadline).getTime() - Date.now()) / 3_600_000;
  if (hoursUntilDeadline <= 0) return 0; // hard filter should already exclude this
  const etaHours = distanceKm != null ? distanceKm / AVG_ROAD_SPEED_KMH : hoursUntilDeadline / 2;
  const headroomHours = hoursUntilDeadline - etaHours;
  // >=2h of headroom scores near-max; cutting it close (or missing it)
  // scores low, rewarding drivers who can comfortably make the deadline.
  return Math.max(0, Math.min(1, 0.5 + headroomHours / 4));
}

function computeReturnTripFitScore(listing, driver) {
  if (driver.available_dropoff_lat == null || driver.available_dropoff_lng == null) {
    return 0.5; // no declared destination — neutral
  }
  const distanceFromDeclaredDropoff = haversineKm(
    driver.available_dropoff_lat,
    driver.available_dropoff_lng,
    listing.pickup_lat,
    listing.pickup_lng
  );
  // Reward pickups that line up with where the driver already said they're
  // heading — the same "return trip" signal my_deliveries_screen.dart
  // already informally suggests to drivers after a delivery.
  return Math.max(0.5, Math.min(1, 1 / (1 + distanceFromDeclaredDropoff)));
}

/**
 * @param {object} params
 * @param {object} params.listing - cargo_listings row (must include the
 *   dispatch columns: max_price, min_driver_rating, preferred_driver_ids,
 *   excluded_driver_ids — all optional/nullable).
 * @param {object} params.driver - users row for the candidate driver
 *   (id, lat, lng, is_available, available_dropoff_lat/lng, rating_avg).
 * @param {object|null} params.vehicle - driver_vehicles row, or null.
 * @param {object|null} params.driverPreferences - driver_preferences row, or null.
 * @param {object} [params.driverStats] - { accepted, declined, expired } trailing offer counts.
 * @returns {{ total: number, breakdown: object, hardFail: string|null }}
 */
function computeMatchScore({ listing, driver, vehicle, driverPreferences, driverStats = {} }) {
  // --- Hard filters: any of these excludes the driver from the candidate
  // pool entirely, reusing the exact same eligibility rules the manual
  // browse/accept path already enforces (not re-derived here). ---
  //
  // An onboarding-incomplete driver (no role/profile, or — for a driver —
  // no vehicle on file at all) never gets an auto-dispatch offer, same as
  // they're excluded from the manual browse list (listNearby) and from
  // acceptListing. A *missing* vehicle here is a hard "not eligible", not
  // the lenient "unknown capacity, don't block" treatment
  // driverCapacityExceeded below applies once a vehicle does exist —
  // those are different questions (driverCapacityExceeded is about a
  // registered legacy vehicle with no capacity_tons on file yet).
  if (computeOnboardingStatus(driver, vehicle).onboardingStatus !== 'completed') {
    return { total: 0, breakdown: null, hardFail: 'profile_incomplete' };
  }
  if (!driverMeetsRequirements(vehicle, listing)) {
    return { total: 0, breakdown: null, hardFail: 'vehicle_mismatch' };
  }
  if (driverCapacityExceeded(vehicle, listing)) {
    return { total: 0, breakdown: null, hardFail: 'capacity_mismatch' };
  }
  if (isPickupDeadlineExpired(listing)) {
    return { total: 0, breakdown: null, hardFail: 'deadline_passed' };
  }
  if (parseJsonArray(listing.excluded_driver_ids).includes(driver.id)) {
    return { total: 0, breakdown: null, hardFail: 'excluded_by_shipper' };
  }
  if (!driver.is_available) {
    return { total: 0, breakdown: null, hardFail: 'driver_offline' };
  }
  if (driverPreferences && !driverPreferences.auto_offers_enabled) {
    return { total: 0, breakdown: null, hardFail: 'auto_offers_disabled' };
  }
  const ratingAvg = toNumberOrNull(driver.rating_avg);
  if (listing.min_driver_rating != null && ratingAvg != null && ratingAvg < listing.min_driver_rating) {
    return { total: 0, breakdown: null, hardFail: 'rating_too_low' };
  }
  if (
    driverPreferences?.min_price != null &&
    listing.price < driverPreferences.min_price
  ) {
    return { total: 0, breakdown: null, hardFail: 'below_driver_min_price' };
  }
  const distanceKm =
    driver.lat != null && driver.lng != null
      ? haversineKm(driver.lat, driver.lng, listing.pickup_lat, listing.pickup_lng)
      : null;
  if (
    driverPreferences?.max_distance_km != null &&
    distanceKm != null &&
    distanceKm > driverPreferences.max_distance_km
  ) {
    return { total: 0, breakdown: null, hardFail: 'too_far' };
  }

  // --- Weighted factors (each normalized 0-1) ---
  const breakdown = {
    distance: distanceKm != null ? 1 / (1 + distanceKm) : 0.5,
    price: computePriceScore(listing, driverPreferences),
    rating: computeRatingScore(ratingAvg),
    acceptanceRate: computeAcceptanceScore(driverStats),
    preferredRoute: computePreferredRouteScore(listing, driverPreferences),
    deadlineUrgency: computeDeadlineUrgencyScore(listing, distanceKm),
    returnTripFit: computeReturnTripFitScore(listing, driver),
  };

  let total = Object.entries(WEIGHTS).reduce(
    (sum, [factor, weight]) => sum + breakdown[factor] * weight,
    0
  );

  // Preferred-driver is a nudge, not an override, so a poor-fit "preferred"
  // driver doesn't dominate a much better-matched stranger.
  if (parseJsonArray(listing.preferred_driver_ids).includes(driver.id)) {
    total += PREFERRED_DRIVER_BONUS;
  }

  total = Math.max(0, Math.min(1, total));
  return { total, breakdown, hardFail: null };
}

// Trailing acceptance-rate history for a driver, from the offers table
// itself — no separate stats table needed. Capped to a recent window so a
// driver's history isn't dominated by activity from a year ago.
async function fetchDriverStats(driverId, { limit = 50 } = {}) {
  const rows = await db.all(
    `SELECT status FROM offers WHERE driver_id = ? AND status IN ('accepted','declined','expired')
     ORDER BY sent_at DESC LIMIT ?`,
    [driverId, limit]
  );
  return rows.reduce(
    (acc, row) => {
      if (row.status === 'accepted') acc.accepted += 1;
      else if (row.status === 'declined') acc.declined += 1;
      else if (row.status === 'expired') acc.expired += 1;
      return acc;
    },
    { accepted: 0, declined: 0, expired: 0 }
  );
}

module.exports = { computeMatchScore, fetchDriverStats, WEIGHTS, PREFERRED_DRIVER_BONUS };
