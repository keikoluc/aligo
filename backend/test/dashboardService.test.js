require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');

const db = require('../src/db');
const userService = require('../src/services/userService');
const cargoListingService = require('../src/services/cargoListingService');
const profileService = require('../src/services/profileService');
const dashboardService = require('../src/services/dashboardService');

let userCounter = 0;
async function makeUser(role) {
  userCounter += 1;
  const user = await userService.createUser({
    email: `${role}${userCounter}@dash-test.com`,
    authProvider: 'email',
    isVerified: true,
  });
  await db.run('UPDATE users SET role = ?, lat = ?, lng = ? WHERE id = ?', [
    role,
    41.3,
    69.24,
    user.id,
  ]);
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
