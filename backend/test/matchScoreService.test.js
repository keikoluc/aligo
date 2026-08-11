require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');

const db = require('../src/db');
const { computeMatchScore, fetchDriverStats } = require('../src/services/matchScoreService');

const BASE_LISTING = {
  id: 1,
  pickup_lat: 41.3,
  pickup_lng: 69.24,
  pickup_label: 'Tashkent',
  dropoff_label: 'Samarkand',
  price: 500000,
  weight_tons: null,
  pickup_deadline: null,
  requires_refrigeration: 0,
  requires_side_rear_tent: 0,
  requires_lift: 0,
  requires_tie_down_straps: 0,
  max_price: null,
  min_driver_rating: null,
  preferred_driver_ids: null,
  excluded_driver_ids: null,
};

// A fully onboarding-complete driver by default — computeMatchScore's
// onboarding hard-filter (see onboardingService.js) now runs before any
// of the other checks, so every fixture below needs enough profile
// fields to pass it; individual tests override just the field they're
// actually exercising.
const BASE_DRIVER = {
  id: 42,
  role: 'driver',
  full_name: 'Test Driver',
  phone: '+998900000000',
  address: 'Tashkent',
  age: 30,
  lat: 41.3,
  lng: 69.24,
  is_available: 1,
  rating_avg: null,
  available_dropoff_lat: null,
  available_dropoff_lng: null,
};

const BASE_VEHICLE = {
  brand_model: 'Isuzu NPR',
  color: 'White',
  plate_number: '01A123AA',
  size_label: 'Medium',
  has_refrigeration: 0,
  has_side_rear_tent: 0,
  has_lift: 0,
  has_tie_down_straps: 0,
  capacity_tons: 20,
};

test('computeMatchScore: a fully generic driver/listing pair scores in range with no hard failure', () => {
  const { total, breakdown, hardFail } = computeMatchScore({
    listing: BASE_LISTING,
    driver: BASE_DRIVER,
    vehicle: BASE_VEHICLE,
    driverPreferences: null,
  });
  assert.equal(hardFail, null);
  assert.ok(total > 0 && total <= 1);
  assert.ok(breakdown.distance > 0.9); // driver is right at the pickup point
});

test('computeMatchScore: vehicle capability mismatch is a hard filter', () => {
  const listing = { ...BASE_LISTING, requires_refrigeration: 1 };
  const { hardFail } = computeMatchScore({
    listing,
    driver: BASE_DRIVER,
    vehicle: { ...BASE_VEHICLE, has_refrigeration: 0 },
    driverPreferences: null,
  });
  assert.equal(hardFail, 'vehicle_mismatch');
});

test('computeMatchScore: capacity exceeded is a hard filter', () => {
  const listing = { ...BASE_LISTING, weight_tons: 20 };
  const { hardFail } = computeMatchScore({
    listing,
    driver: BASE_DRIVER,
    vehicle: { ...BASE_VEHICLE, capacity_tons: 10 },
    driverPreferences: null,
  });
  assert.equal(hardFail, 'capacity_mismatch');
});

test('computeMatchScore: expired pickup deadline is a hard filter', () => {
  const listing = { ...BASE_LISTING, pickup_deadline: new Date(Date.now() - 3600_000).toISOString() };
  const { hardFail } = computeMatchScore({
    listing,
    driver: BASE_DRIVER,
    vehicle: BASE_VEHICLE,
    driverPreferences: null,
  });
  assert.equal(hardFail, 'deadline_passed');
});

test('computeMatchScore: shipper-excluded driver is filtered out', () => {
  const listing = { ...BASE_LISTING, excluded_driver_ids: JSON.stringify([42]) };
  const { hardFail } = computeMatchScore({
    listing,
    driver: BASE_DRIVER,
    vehicle: BASE_VEHICLE,
    driverPreferences: null,
  });
  assert.equal(hardFail, 'excluded_by_shipper');
});

test('computeMatchScore: offline driver is filtered out', () => {
  const { hardFail } = computeMatchScore({
    listing: BASE_LISTING,
    driver: { ...BASE_DRIVER, is_available: 0 },
    vehicle: BASE_VEHICLE,
    driverPreferences: null,
  });
  assert.equal(hardFail, 'driver_offline');
});

test('computeMatchScore: driver who disabled auto-offers is filtered out', () => {
  const { hardFail } = computeMatchScore({
    listing: BASE_LISTING,
    driver: BASE_DRIVER,
    vehicle: BASE_VEHICLE,
    driverPreferences: { auto_offers_enabled: 0 },
  });
  assert.equal(hardFail, 'auto_offers_disabled');
});

test('computeMatchScore: listing price below the driver\'s declared minimum is filtered out', () => {
  const { hardFail } = computeMatchScore({
    listing: { ...BASE_LISTING, price: 100 },
    driver: BASE_DRIVER,
    vehicle: BASE_VEHICLE,
    driverPreferences: { auto_offers_enabled: 1, min_price: 1000 },
  });
  assert.equal(hardFail, 'below_driver_min_price');
});

test('computeMatchScore: pickup beyond the driver\'s declared max distance is filtered out', () => {
  const listing = { ...BASE_LISTING, pickup_lat: 45, pickup_lng: 75 }; // far away
  const { hardFail } = computeMatchScore({
    listing,
    driver: BASE_DRIVER,
    vehicle: BASE_VEHICLE,
    driverPreferences: { auto_offers_enabled: 1, max_distance_km: 5 },
  });
  assert.equal(hardFail, 'too_far');
});

test('computeMatchScore: minimum driver rating filter lets unrated drivers through', () => {
  const listing = { ...BASE_LISTING, min_driver_rating: 4.5 };
  const { hardFail } = computeMatchScore({
    listing,
    driver: { ...BASE_DRIVER, rating_avg: null },
    vehicle: BASE_VEHICLE,
    driverPreferences: null,
  });
  assert.equal(hardFail, null); // unknown rating doesn't block, same as capacity philosophy
});

test('computeMatchScore: minimum driver rating filter blocks a known low rating', () => {
  const listing = { ...BASE_LISTING, min_driver_rating: 4.5 };
  const { hardFail } = computeMatchScore({
    listing,
    driver: { ...BASE_DRIVER, rating_avg: 3.2 },
    vehicle: BASE_VEHICLE,
    driverPreferences: null,
  });
  assert.equal(hardFail, 'rating_too_low');
});

test('computeMatchScore: closer driver scores higher than a farther one, all else equal', () => {
  const near = computeMatchScore({
    listing: BASE_LISTING,
    driver: { ...BASE_DRIVER, lat: 41.31, lng: 69.25 },
    vehicle: BASE_VEHICLE,
    driverPreferences: null,
  });
  const far = computeMatchScore({
    listing: BASE_LISTING,
    driver: { ...BASE_DRIVER, lat: 41.9, lng: 70.1 },
    vehicle: BASE_VEHICLE,
    driverPreferences: null,
  });
  assert.ok(near.total > far.total);
});

test('computeMatchScore: preferred-driver bonus nudges the score up without dominating it', () => {
  const listing = { ...BASE_LISTING, preferred_driver_ids: JSON.stringify([42]) };
  const withoutBonus = computeMatchScore({
    listing: BASE_LISTING,
    driver: BASE_DRIVER,
    vehicle: BASE_VEHICLE,
    driverPreferences: null,
  });
  const withBonus = computeMatchScore({
    listing,
    driver: BASE_DRIVER,
    vehicle: BASE_VEHICLE,
    driverPreferences: null,
  });
  assert.ok(withBonus.total > withoutBonus.total);
  assert.ok(withBonus.total - withoutBonus.total <= 0.05 + 1e-9);
});

test('computeMatchScore: total is always clamped to [0, 1]', () => {
  const listing = { ...BASE_LISTING, preferred_driver_ids: JSON.stringify([42]) };
  const { total } = computeMatchScore({
    listing,
    driver: { ...BASE_DRIVER, rating_avg: 5 },
    vehicle: BASE_VEHICLE,
    driverPreferences: null,
  });
  assert.ok(total >= 0 && total <= 1);
});

test('fetchDriverStats: neutral default with no offer history', async () => {
  const stats = await fetchDriverStats(999999);
  assert.deepEqual(stats, { accepted: 0, declined: 0, expired: 0 });
});

test('fetchDriverStats: counts trailing offers by status', async () => {
  const userService = require('../src/services/userService');
  const shipper = await userService.createUser({ email: 'stats-shipper@test.com', authProvider: 'email', isVerified: true });
  const driver = await userService.createUser({ email: 'stats-driver@test.com', authProvider: 'email', isVerified: true });
  const listing = await db.run(
    `INSERT INTO cargo_listings (shipper_id, cargo_type, pickup_label, pickup_lat, pickup_lng, dropoff_label, dropoff_lat, dropoff_lng, price)
     VALUES (?, 'general', 'A', 41.3, 69.24, 'B', 41.33, 69.28, 50000)`,
    [shipper.id]
  );
  for (const status of ['accepted', 'declined', 'declined', 'expired']) {
    await db.run(
      `INSERT INTO offers (listing_id, driver_id, match_score, round, status, expires_at)
       VALUES (?, ?, 0.5, 1, ?, ?)`,
      [listing.lastInsertRowid, driver.id, status, new Date().toISOString()]
    );
  }
  const stats = await fetchDriverStats(driver.id);
  assert.deepEqual(stats, { accepted: 1, declined: 2, expired: 1 });
});
