require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');

const db = require('../src/db');
const userService = require('../src/services/userService');
const cargoListingService = require('../src/services/cargoListingService');
const { tick } = require('../src/services/dispatchScheduler');

test.beforeEach(async () => {
  await db.run("UPDATE users SET is_available = 0 WHERE role = 'driver'");
});

let userCounter = 0;
// Phone must be unique per user now (see the idx_users_phone migration).
function uniquePhone(n) {
  return `+99890${(1000000 + n).toString().slice(-7)}`;
}

async function makeDriver({ lat = 41.3, lng = 69.24 } = {}) {
  userCounter += 1;
  const user = await userService.createUser({
    email: `sched-driver${userCounter}@test.com`,
    authProvider: 'email',
    isVerified: true,
  });
  await db.run(
    `UPDATE users SET role = ?, lat = ?, lng = ?, is_available = 1,
       full_name = ?, phone = ?, address = ?, age = ?
     WHERE id = ?`,
    ['driver', lat, lng, 'Test Driver', uniquePhone(userCounter), 'Tashkent', 30, user.id]
  );
  await db.run(
    `INSERT INTO driver_vehicles (user_id, brand_model, color, plate_number, size_label, capacity_tons)
     VALUES (?, 'Truck', 'White', '01A123AA', 'Medium', 30)`,
    [user.id]
  );
  return userService.findById(user.id);
}

async function makeShipper() {
  userCounter += 1;
  const user = await userService.createUser({
    email: `sched-shipper${userCounter}@test.com`,
    authProvider: 'email',
    isVerified: true,
  });
  await db.run(
    `UPDATE users SET role = ?, full_name = ?, phone = ?, address = ?, age = ? WHERE id = ?`,
    ['shipper', 'Test Shipper', uniquePhone(userCounter), 'Tashkent', 30, user.id]
  );
  return userService.findById(user.id);
}

const ROUTE = {
  pickup: { label: 'Tashkent', lat: 41.3, lng: 69.24 },
  dropoff: { label: 'Samarkand', lat: 39.65, lng: 66.96 },
};

test('tick expires a stale offer and advances the listing to the next candidate', async () => {
  const shipper = await makeShipper();
  const driverA = await makeDriver({ lat: 41.3, lng: 69.24 });
  const driverB = await makeDriver({ lat: 41.9, lng: 70.1 });

  const created = await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 500000,
    ...ROUTE,
    dispatchMode: 'auto',
  });
  const [offer] = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  assert.equal(offer.driver_id, driverA.id);
  await db.run('UPDATE offers SET expires_at = ? WHERE id = ?', [
    new Date(Date.now() - 1000).toISOString(),
    offer.id,
  ]);

  await tick();

  const allOffers = await db.all('SELECT * FROM offers WHERE listing_id = ? ORDER BY round', [
    created.listing.id,
  ]);
  assert.equal(allOffers.length, 2);
  assert.equal(allOffers[0].status, 'expired');
  assert.equal(allOffers[1].driver_id, driverB.id);
  assert.equal(allOffers[1].status, 'pending');
});

test('tick recovers a listing stuck in searching with no pending offers (crash-recovery safety net)', async () => {
  const shipper = await makeShipper();
  const driverA = await makeDriver({ lat: 41.3, lng: 69.24 });

  const created = await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 500000,
    ...ROUTE,
    dispatchMode: 'auto',
  });
  // Simulate a crash right after insert, before the synchronous
  // startDispatch call ran: wipe the offer it already sent and reset
  // dispatch_status back to 'searching' with nothing pending.
  await db.run('DELETE FROM offers WHERE listing_id = ?', [created.listing.id]);
  await db.run("UPDATE cargo_listings SET dispatch_status = 'searching' WHERE id = ?", [
    created.listing.id,
  ]);

  await tick();

  const offers = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  assert.equal(offers.length, 1);
  assert.equal(offers[0].driver_id, driverA.id);
});

test('tick does not touch a manual listing even if left in a stray dispatch_status', async () => {
  const shipper = await makeShipper();
  await makeDriver();

  const created = await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 500000,
    ...ROUTE,
  });
  assert.equal(created.listing.dispatch_mode, 'manual');

  await tick();

  const offers = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  assert.equal(offers.length, 0);
});
