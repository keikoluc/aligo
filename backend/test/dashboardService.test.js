require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');

const db = require('../src/db');
const userService = require('../src/services/userService');
const cargoListingService = require('../src/services/cargoListingService');
const profileService = require('../src/services/profileService');
const dashboardService = require('../src/services/dashboardService');

let userCounter = 0;
// Phone must be unique per user now (see the idx_users_phone migration).
function uniquePhone(n) {
  return `+99890${(1000000 + n).toString().slice(-7)}`;
}

// A fully onboarding-complete user by default — cargoListingService's
// createListing/acceptListing (used throughout this file to set up
// listings) now reject an onboarding-incomplete account (see
// onboardingService.js).
async function makeUser(role) {
  userCounter += 1;
  const user = await userService.createUser({
    email: `${role}${userCounter}@dash-test.com`,
    authProvider: 'email',
    isVerified: true,
  });
  await db.run(
    `UPDATE users SET role = ?, lat = ?, lng = ?, full_name = ?, phone = ?, address = ?, age = ?
     WHERE id = ?`,
    [role, 41.3, 69.24, `Test ${role}`, uniquePhone(userCounter), 'Tashkent', 30, user.id]
  );
  if (role === 'driver') {
    await db.run(
      `INSERT INTO driver_vehicles (user_id, brand_model, color, plate_number, size_label, capacity_tons)
       VALUES (?, 'Truck', 'White', '01A123AA', 'Medium', 20)`,
      [user.id]
    );
  }
  return userService.findById(user.id);
}

const ROUTE = {
  pickup: { label: 'Tashkent', lat: 41.3, lng: 69.24 },
  dropoff: { label: 'Samarkand', lat: 39.65, lng: 66.96 },
};

test('listNearbyDrivers only returns drivers who toggled availability on', async () => {
  const offlineDriver = await makeUser('driver');
  const onlineDriver = await makeUser('driver');

  const online = await profileService.setAvailability(onlineDriver.id, {
    isAvailable: true,
    lat: 41.31,
    lng: 69.25,
  });
  assert.equal(online.ok, true);

  const drivers = await dashboardService.listNearbyDrivers(41.3, 69.24);
  const ids = drivers.map((d) => d.id);
  assert.ok(ids.includes(onlineDriver.id));
  assert.ok(!ids.includes(offlineDriver.id));
});

test('setAvailability rejects a non-driver', async () => {
  const shipper = await makeUser('shipper');
  const result = await profileService.setAvailability(shipper.id, {
    isAvailable: true,
    lat: 41.3,
    lng: 69.24,
  });
  assert.equal(result.ok, false);
});

test('setAvailability going online requires a location', async () => {
  const driver = await makeUser('driver');
  const result = await profileService.setAvailability(driver.id, { isAvailable: true });
  assert.equal(result.ok, false);
  assert.match(result.error, /location/i);
});

test('setAvailability going offline clears the declared destination', async () => {
  const driver = await makeUser('driver');
  await profileService.setAvailability(driver.id, {
    isAvailable: true,
    lat: 41.3,
    lng: 69.24,
    dropoff: { label: 'Samarkand', lat: 39.65, lng: 66.96 },
  });
  const offline = await profileService.setAvailability(driver.id, { isAvailable: false });
  assert.equal(offline.ok, true);
  assert.equal(offline.user.available_dropoff_label, null);
  assert.equal(offline.user.is_available, 0);
});

test('listNearbyCargo returns every open listing regardless of vehicle requirements', async () => {
  const shipper = await makeUser('shipper');
  await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 500000,
    ...ROUTE,
    requiredFeatures: { refrigerated: true },
  });

  const listings = await dashboardService.listNearbyCargo(41.3, 69.24);
  assert.ok(listings.length >= 1);
  assert.ok(listings.every((l) => l.status === 'open'));
});

test('getUrgentCargo only returns listings with a near-term pickup deadline', async () => {
  const shipper = await makeUser('shipper');
  const soon = new Date(Date.now() + 60 * 60 * 1000).toISOString();
  const far = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString();

  const urgent = await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 400000,
    ...ROUTE,
    pickupDeadline: soon,
  });
  await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 400000,
    ...ROUTE,
    pickupDeadline: far,
  });
  await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 400000,
    ...ROUTE,
  });

  const results = await dashboardService.getUrgentCargo(41.3, 69.24, 6);
  const ids = results.map((r) => r.id);
  assert.ok(ids.includes(urgent.listing.id));
  assert.equal(results.length, 1);
});

test('getTrendingRoutes groups by pickup/dropoff label with counts and average price', async () => {
  const shipper = await makeUser('shipper');
  await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 300000,
    ...ROUTE,
  });
  await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 700000,
    ...ROUTE,
  });

  const routes = await dashboardService.getTrendingRoutes(10);
  const route = routes.find(
    (r) => r.pickupLabel === 'Tashkent' && r.dropoffLabel === 'Samarkand'
  );
  assert.ok(route);
  assert.ok(route.cargoCount >= 2);
  assert.ok(route.avgPrice > 0);
});

test('getPriceAnalytics falls back to the busiest route when none is given', async () => {
  const shipper = await makeUser('shipper');
  await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 500000,
    ...ROUTE,
  });

  const analytics = await dashboardService.getPriceAnalytics();
  assert.ok(analytics);
  assert.equal(analytics.pickupLabel, 'Tashkent');
  assert.ok(analytics.avgPrice > 0);
  assert.ok(Array.isArray(analytics.weeklyTrend));
});

test('getPriceAnalytics returns null for a route with no listings', async () => {
  const analytics = await dashboardService.getPriceAnalytics('Nowhere', 'Nowhere Else');
  assert.equal(analytics, null);
});

async function makeCompletedDelivery(shipperId, driverId, price) {
  const created = await cargoListingService.createListing(shipperId, {
    cargoType: 'general',
    price,
    ...ROUTE,
  });
  await cargoListingService.acceptListing(driverId, created.listing.id);
  await cargoListingService.pickupListing(driverId, created.listing.id);
  return cargoListingService.completeListing(driverId, created.listing.id);
}

test('getMonthlyStats sums a driver\'s completed deliveries this month', async () => {
  const shipper = await makeUser('shipper');
  const driver = await makeUser('driver');
  await makeCompletedDelivery(shipper.id, driver.id, 100000);
  await makeCompletedDelivery(shipper.id, driver.id, 50000);

  const stats = await dashboardService.getMonthlyStats(driver.id, 'driver');
  assert.equal(stats.count, 2);
  assert.equal(stats.total, 150000);
});

test('getMonthlyStats sums a shipper\'s completed spend this month', async () => {
  const shipper = await makeUser('shipper');
  const driver = await makeUser('driver');
  await makeCompletedDelivery(shipper.id, driver.id, 100000);

  const stats = await dashboardService.getMonthlyStats(shipper.id, 'shipper');
  assert.equal(stats.count, 1);
  assert.equal(stats.total, 100000);
});

test('getMonthlyStats ignores listings that are not yet completed', async () => {
  const shipper = await makeUser('shipper');
  const driver = await makeUser('driver');
  const created = await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 100000,
    ...ROUTE,
  });
  await cargoListingService.acceptListing(driver.id, created.listing.id);
  // Still 'accepted' — not completed, shouldn't count yet.

  const stats = await dashboardService.getMonthlyStats(driver.id, 'driver');
  assert.equal(stats.count, 0);
  assert.equal(stats.total, 0);
});

test('getMonthlyStats excludes deliveries completed before this calendar month', async () => {
  const shipper = await makeUser('shipper');
  const driver = await makeUser('driver');
  const result = await makeCompletedDelivery(shipper.id, driver.id, 100000);
  // Backdate completed_at to well before this month, simulating a
  // delivery that actually finished last month (or earlier).
  await db.run('UPDATE cargo_listings SET completed_at = ? WHERE id = ?', [
    '2000-01-01T00:00:00.000Z',
    result.listing.id,
  ]);

  const stats = await dashboardService.getMonthlyStats(driver.id, 'driver');
  assert.equal(stats.count, 0);
  assert.equal(stats.total, 0);
});

test('getMonthlyStats returns zero for a user with no completed deliveries at all', async () => {
  const driver = await makeUser('driver');
  const stats = await dashboardService.getMonthlyStats(driver.id, 'driver');
  assert.equal(stats.count, 0);
  assert.equal(stats.total, 0);
});
