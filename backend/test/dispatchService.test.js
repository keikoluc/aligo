require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');

const db = require('../src/db');
const userService = require('../src/services/userService');
const cargoListingService = require('../src/services/cargoListingService');
const dispatchService = require('../src/services/dispatchService');

// Every test in this file shares one in-memory DB (per the sqlite test
// setup — see helpers/testEnv), so a driver created by an earlier test is
// still "available" and a real eligible candidate for a later test's
// listing unless neutralized first. Candidate-selection tests below need
// an exact, closed pool of drivers to make deterministic assertions about
// who gets offered what.
test.beforeEach(async () => {
  await db.run("UPDATE users SET is_available = 0 WHERE role = 'driver'");
});

let userCounter = 0;
// Phone must be unique per user now (see the idx_users_phone migration).
function uniquePhone(n) {
  return `+99890${(1000000 + n).toString().slice(-7)}`;
}

async function makeDriver({ lat = 41.3, lng = 69.24, available = true } = {}) {
  userCounter += 1;
  const user = await userService.createUser({
    email: `driver${userCounter}@test.com`,
    authProvider: 'email',
    isVerified: true,
  });
  await db.run(
    `UPDATE users SET role = ?, lat = ?, lng = ?, is_available = ?,
       full_name = ?, phone = ?, address = ?, age = ?
     WHERE id = ?`,
    ['driver', lat, lng, available ? 1 : 0, 'Test Driver', uniquePhone(userCounter), 'Tashkent', 30, user.id]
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
    email: `shipper${userCounter}@test.com`,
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

async function makeAutoListing(shipperId, overrides = {}) {
  return cargoListingService.createListing(shipperId, {
    cargoType: 'general',
    price: 500000,
    ...ROUTE,
    dispatchMode: 'auto',
    ...overrides,
  });
}

test('an auto-dispatch listing sends an offer to an eligible driver synchronously on creation', async () => {
  const shipper = await makeShipper();
  const driver = await makeDriver();

  const created = await makeAutoListing(shipper.id);
  assert.equal(created.ok, true);
  assert.equal(created.listing.dispatch_status, 'offer_sent');

  const offers = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  assert.equal(offers.length, 1);
  assert.equal(offers[0].driver_id, driver.id);
  assert.equal(offers[0].status, 'pending');
});

test('with no eligible drivers, dispatch marks the listing exhausted but leaves it open', async () => {
  const shipper = await makeShipper();
  const created = await makeAutoListing(shipper.id);
  assert.equal(created.listing.dispatch_status, 'exhausted');
  assert.equal(created.listing.status, 'open');
});

test('a manual (default) listing never gets an offer', async () => {
  const shipper = await makeShipper();
  await makeDriver();
  const created = await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 500000,
    ...ROUTE,
  });
  assert.equal(created.listing.dispatch_mode, 'manual');
  const offers = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  assert.equal(offers.length, 0);
});

test('dispatch batch size sends offers to multiple candidates in the same round', async () => {
  const shipper = await makeShipper();
  const driverA = await makeDriver({ lat: 41.3, lng: 69.24 });
  const driverB = await makeDriver({ lat: 41.31, lng: 69.25 });
  await makeDriver({ lat: 45, lng: 75 }); // far away, still eligible, ranked lower

  const created = await makeAutoListing(shipper.id, { dispatchBatchSize: 2 });
  const offers = await db.all('SELECT * FROM offers WHERE listing_id = ? ORDER BY driver_id', [
    created.listing.id,
  ]);
  assert.equal(offers.length, 2);
  const offeredDriverIds = offers.map((o) => o.driver_id).sort();
  assert.deepEqual(offeredDriverIds, [driverA.id, driverB.id].sort());
});

test('accepting an offer assigns the driver and supersedes sibling pending offers', async () => {
  const shipper = await makeShipper();
  const driverA = await makeDriver({ lat: 41.3, lng: 69.24 });
  const driverB = await makeDriver({ lat: 41.31, lng: 69.25 });

  const created = await makeAutoListing(shipper.id, { dispatchBatchSize: 2 });
  const offers = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  const offerForA = offers.find((o) => o.driver_id === driverA.id);
  const offerForB = offers.find((o) => o.driver_id === driverB.id);

  const result = await dispatchService.respondToOffer(driverA.id, offerForA.id, 'accept');
  assert.equal(result.ok, true);
  assert.equal(result.listing.status, 'accepted');
  assert.equal(result.listing.driver_id, driverA.id);

  const refreshedB = await db.get('SELECT * FROM offers WHERE id = ?', [offerForB.id]);
  assert.equal(refreshedB.status, 'superseded');

  const listing = await db.get('SELECT * FROM cargo_listings WHERE id = ?', [created.listing.id]);
  assert.equal(listing.dispatch_status, 'matched');
});

test('declining the only pending offer advances dispatch to the next candidate', async () => {
  const shipper = await makeShipper();
  const driverA = await makeDriver({ lat: 41.3, lng: 69.24 });
  const driverB = await makeDriver({ lat: 41.9, lng: 70.1 }); // farther, so second round

  const created = await makeAutoListing(shipper.id); // batch size 1 (default)
  const firstOffers = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  assert.equal(firstOffers.length, 1);
  assert.equal(firstOffers[0].driver_id, driverA.id); // closer driver goes first

  const declineResult = await dispatchService.respondToOffer(driverA.id, firstOffers[0].id, 'decline');
  assert.equal(declineResult.ok, true);

  const allOffers = await db.all('SELECT * FROM offers WHERE listing_id = ? ORDER BY round', [
    created.listing.id,
  ]);
  assert.equal(allOffers.length, 2);
  assert.equal(allOffers[0].status, 'declined');
  assert.equal(allOffers[1].driver_id, driverB.id);
  assert.equal(allOffers[1].status, 'pending');
  assert.equal(allOffers[1].round, 2);
});

test('a driver already considered for a listing is never offered a second round', async () => {
  const shipper = await makeShipper();
  const driverA = await makeDriver({ lat: 41.3, lng: 69.24 });

  const created = await makeAutoListing(shipper.id);
  const [offer] = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  await dispatchService.respondToOffer(driverA.id, offer.id, 'decline');

  const listing = await db.get('SELECT * FROM cargo_listings WHERE id = ?', [created.listing.id]);
  assert.equal(listing.dispatch_status, 'exhausted'); // only driver was already considered
  const offers = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  assert.equal(offers.length, 1); // no second offer to the same driver
});

test('expireStaleOffers expires a timed-out offer and advances dispatch to the next candidate', async () => {
  const shipper = await makeShipper();
  const driverA = await makeDriver({ lat: 41.3, lng: 69.24 });
  const driverB = await makeDriver({ lat: 41.9, lng: 70.1 });

  const created = await makeAutoListing(shipper.id);
  const firstOffers = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  assert.equal(firstOffers[0].driver_id, driverA.id);
  // Force it into the past rather than a negative offerTtlSeconds — the
  // create-time validation rejects non-positive TTLs (correctly), so the
  // only way to simulate "already timed out" is to backdate expires_at
  // directly, same as what the real clock would eventually do.
  await db.run('UPDATE offers SET expires_at = ? WHERE id = ?', [
    new Date(Date.now() - 1000).toISOString(),
    firstOffers[0].id,
  ]);

  const affected = await dispatchService.expireStaleOffers();
  assert.ok(affected.includes(created.listing.id));
  await dispatchService.advanceOrExhaust(created.listing.id);

  const allOffers = await db.all('SELECT * FROM offers WHERE listing_id = ? ORDER BY round', [
    created.listing.id,
  ]);
  assert.equal(allOffers[0].status, 'expired');
  assert.equal(allOffers[1].driver_id, driverB.id);
});

test('a manual accept on an auto-dispatch listing supersedes the pending offer instead of erroring', async () => {
  const shipper = await makeShipper();
  const driverA = await makeDriver({ lat: 41.3, lng: 69.24 }); // gets the offer
  const driverB = await makeDriver({ lat: 41.31, lng: 69.25 }); // accepts manually

  const created = await makeAutoListing(shipper.id);
  const [offer] = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);

  const manualAccept = await cargoListingService.acceptListing(driverB.id, created.listing.id);
  assert.equal(manualAccept.ok, true);
  assert.equal(manualAccept.listing.driver_id, driverB.id);

  const offerResponse = await dispatchService.respondToOffer(driverA.id, offer.id, 'accept');
  assert.equal(offerResponse.ok, false);

  const refreshedOffer = await db.get('SELECT * FROM offers WHERE id = ?', [offer.id]);
  assert.equal(refreshedOffer.status, 'superseded');
});

test('releasing an auto-dispatch listing post-accept resumes dispatch, excluding the releasing driver', async () => {
  const shipper = await makeShipper();
  const driverA = await makeDriver({ lat: 41.3, lng: 69.24 });
  const driverB = await makeDriver({ lat: 41.31, lng: 69.25 });

  const created = await makeAutoListing(shipper.id);
  const [offer] = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  await dispatchService.respondToOffer(driverA.id, offer.id, 'accept');

  const released = await cargoListingService.releaseListing(driverA.id, created.listing.id);
  assert.equal(released.ok, true);
  assert.equal(released.listing.status, 'open');

  const listing = await db.get('SELECT * FROM cargo_listings WHERE id = ?', [created.listing.id]);
  assert.equal(listing.dispatch_status, 'offer_sent');
  const offers = await db.all('SELECT * FROM offers WHERE listing_id = ? ORDER BY round', [
    created.listing.id,
  ]);
  assert.equal(offers.length, 2);
  assert.equal(offers[1].driver_id, driverB.id); // A is excluded, only B left
});

test('getDispatchStatus reports the active round and drivers-analyzed count', async () => {
  const shipper = await makeShipper();
  await makeDriver({ lat: 41.3, lng: 69.24 });
  const created = await makeAutoListing(shipper.id);

  const status = await dispatchService.getDispatchStatus(created.listing.id);
  assert.equal(status.dispatchStatus, 'offer_sent');
  assert.equal(status.driversAnalyzed, 1);
  assert.equal(status.offers.length, 1);
  assert.equal(status.offers[0].status, 'pending');
});

test('listPendingOffersForDriver returns only that driver\'s unexpired pending offers', async () => {
  const shipper = await makeShipper();
  const driverA = await makeDriver({ lat: 41.3, lng: 69.24 });
  await makeAutoListing(shipper.id);

  const pending = await dispatchService.listPendingOffersForDriver(driverA.id);
  assert.equal(pending.length, 1);
  assert.equal(pending[0].cargoType, 'general');
});

test('auto_assign=false parks the listing in searching without sending an offer', async () => {
  const shipper = await makeShipper();
  await makeDriver({ lat: 41.3, lng: 69.24 });

  const created = await makeAutoListing(shipper.id, { autoAssign: false });
  assert.equal(created.listing.dispatch_status, 'searching');
  const offers = await db.all('SELECT * FROM offers WHERE listing_id = ?', [created.listing.id]);
  assert.equal(offers.length, 0);
});
