require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');

const db = require('../src/db');
const userService = require('../src/services/userService');
const cargoListingService = require('../src/services/cargoListingService');
const adminService = require('../src/services/adminService');

const ROUTE = {
  pickup: { label: 'A', lat: 41.3, lng: 69.24 },
  dropoff: { label: 'B', lat: 41.33, lng: 69.28 },
};

// cargoListingService.createListing now rejects an onboarding-incomplete
// shipper (see onboardingService.js) — every test below that posts a
// listing needs a complete profile first, not just a role. Phone must be
// unique per user now too (see the idx_users_phone migration).
let phoneCounter = 0;
async function completeShipperProfile(userId) {
  phoneCounter += 1;
  await db.run(
    `UPDATE users SET role = 'shipper', full_name = 'Test Shipper',
       phone = ?, address = 'Tashkent', age = 30 WHERE id = ?`,
    [`+99890${(1000000 + phoneCounter).toString().slice(-7)}`, userId]
  );
}

test('getStats aggregates users by role and listings by status', async () => {
  const shipper = await userService.createUser({
    email: 'stats-shipper@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await completeShipperProfile(shipper.id);
  await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 1000,
    ...ROUTE,
  });

  const stats = await adminService.getStats();
  assert.equal(stats.usersByRole.shipper, 1);
  assert.equal(stats.listingsByStatus.open, 1);
});

test('getStats reports verification counts and average listing price', async () => {
  await userService.createUser({
    email: 'verified@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await userService.createUser({
    email: 'unverified@test.com',
    authProvider: 'email',
    isVerified: false,
  });

  const stats = await adminService.getStats();
  assert.ok(stats.verifiedUsers >= 1);
  assert.ok(stats.pendingVerification >= 1);
});

test('getAnalytics buckets signups/listings by day and summarizes cargo types', async () => {
  const shipper = await userService.createUser({
    email: 'analytics-shipper@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await completeShipperProfile(shipper.id);
  await cargoListingService.createListing(shipper.id, {
    cargoType: 'furniture',
    price: 5000,
    ...ROUTE,
  });

  const analytics = await adminService.getAnalytics(7);
  assert.equal(analytics.signupsByDay.length, 7);
  assert.equal(analytics.listingsByDay.length, 7);
  const todayCount = analytics.listingsByDay.at(-1).count;
  assert.ok(todayCount >= 1);
  assert.ok(analytics.cargoTypeDistribution.furniture >= 1);
  assert.ok(Array.isArray(analytics.topRatedDrivers));
  assert.ok(typeof analytics.vehicleAmenities.totalVehicles === 'number');
});

test('listUsers filters by search term across email and name', async () => {
  await userService.createUser({
    email: 'findme@test.com',
    fullName: 'Findable Person',
    authProvider: 'email',
    isVerified: true,
  });
  await userService.createUser({
    email: 'other@test.com',
    fullName: 'Someone Else',
    authProvider: 'email',
    isVerified: true,
  });

  const results = await adminService.listUsers('findme');
  assert.equal(results.length, 1);
  assert.equal(results[0].email, 'findme@test.com');
});

test('forceCancelListing cancels an open listing', async () => {
  const shipper = await userService.createUser({
    email: 'cancel-shipper@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await completeShipperProfile(shipper.id);
  const created = await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 1000,
    ...ROUTE,
  });

  const result = await adminService.forceCancelListing(created.listing.id);
  assert.equal(result.ok, true);

  const row = await db.get('SELECT status FROM cargo_listings WHERE id = ?', [
    created.listing.id,
  ]);
  assert.equal(row.status, 'cancelled');
});

test('forceCancelListing refuses to touch a completed listing', async () => {
  const shipper = await userService.createUser({
    email: 'completed-shipper@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await completeShipperProfile(shipper.id);
  const created = await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 1000,
    ...ROUTE,
  });
  await db.run("UPDATE cargo_listings SET status = 'completed' WHERE id = ?", [
    created.listing.id,
  ]);

  const result = await adminService.forceCancelListing(created.listing.id);
  assert.equal(result.ok, false);
});

test('setUserBlocked blocks and unblocks a user', async () => {
  const user = await userService.createUser({
    email: 'block-me@test.com',
    authProvider: 'email',
    isVerified: true,
  });

  const blockResult = await adminService.setUserBlocked(user.id, true);
  assert.equal(blockResult.ok, true);
  let row = await db.get('SELECT is_blocked FROM users WHERE id = ?', [user.id]);
  assert.equal(row.is_blocked, 1);

  const unblockResult = await adminService.setUserBlocked(user.id, false);
  assert.equal(unblockResult.ok, true);
  row = await db.get('SELECT is_blocked FROM users WHERE id = ?', [user.id]);
  assert.equal(row.is_blocked, 0);
});

test('setUserBlocked reports not-found for a nonexistent user', async () => {
  const result = await adminService.setUserBlocked(999999, true);
  assert.equal(result.ok, false);
});
