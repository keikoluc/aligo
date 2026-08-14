require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');

const db = require('../src/db');
const userService = require('../src/services/userService');
const profileService = require('../src/services/profileService');
const cargoListingService = require('../src/services/cargoListingService');
const onboardingService = require('../src/services/onboardingService');

const { computeOnboardingStatus, getOnboardingStatus, toPublicUserWithOnboarding } =
  onboardingService;

const COMPLETE_USER = {
  role: 'driver',
  full_name: 'Test Driver',
  phone: '+998900000000',
  address: 'Tashkent',
  age: 30,
  lat: 41.3,
  lng: 69.24,
};

const COMPLETE_VEHICLE = {
  brand_model: 'Isuzu NPR',
  color: 'White',
  plate_number: '01A123AA',
  size_label: 'Medium',
};

test('computeOnboardingStatus: no role at all', () => {
  const result = computeOnboardingStatus({ ...COMPLETE_USER, role: null }, null);
  assert.equal(result.onboardingStatus, 'role_required');
  assert.deepEqual(result.missingFields, ['role']);
});

test('computeOnboardingStatus: role set but every profile field missing', () => {
  const result = computeOnboardingStatus(
    { role: 'shipper', full_name: null, phone: null, address: null, age: null, lat: null, lng: null },
    null
  );
  assert.equal(result.onboardingStatus, 'profile_required');
  assert.deepEqual(result.missingFields, ['fullName', 'phone', 'address', 'age', 'location']);
});

test('computeOnboardingStatus: profile complete shipper needs nothing else', () => {
  const result = computeOnboardingStatus({ ...COMPLETE_USER, role: 'shipper' }, null);
  assert.equal(result.onboardingStatus, 'completed');
  assert.deepEqual(result.missingFields, []);
});

test('computeOnboardingStatus: driver profile complete but no vehicle row at all', () => {
  const result = computeOnboardingStatus(COMPLETE_USER, null);
  assert.equal(result.onboardingStatus, 'vehicle_required');
  assert.deepEqual(result.missingFields, ['vehicle']);
});

test('computeOnboardingStatus: driver profile complete but vehicle missing a required text field', () => {
  const result = computeOnboardingStatus(COMPLETE_USER, { ...COMPLETE_VEHICLE, plate_number: '' });
  assert.equal(result.onboardingStatus, 'vehicle_required');
});

test('computeOnboardingStatus: driver fully onboarded', () => {
  const result = computeOnboardingStatus(COMPLETE_USER, COMPLETE_VEHICLE);
  assert.equal(result.onboardingStatus, 'completed');
  assert.deepEqual(result.missingFields, []);
});

test('computeOnboardingStatus: missing vehicle capacity_tons does not block completion (legacy compat)', () => {
  // Capacity became mandatory in profileService.validate() after some
  // drivers had already onboarded — driverCapacityExceeded already treats
  // a null capacity as "unknown, don't block" for matching purposes, and
  // onboarding status follows the same philosophy rather than retroactively
  // locking out pre-existing drivers.
  const result = computeOnboardingStatus(COMPLETE_USER, { ...COMPLETE_VEHICLE, capacity_tons: null });
  assert.equal(result.onboardingStatus, 'completed');
});

test('computeOnboardingStatus: location missing is informational only, never blocks completion', () => {
  const result = computeOnboardingStatus(
    { ...COMPLETE_USER, role: 'shipper', lat: null, lng: null },
    null
  );
  assert.equal(result.onboardingStatus, 'completed');
  assert.deepEqual(result.missingFields, ['location']);
});

test('getOnboardingStatus: DB-backed wrapper matches the pure function against real rows', async () => {
  const shipper = await userService.createUser({
    email: 'onboarding-shipper@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  let status = await getOnboardingStatus(shipper);
  assert.equal(status.onboardingStatus, 'role_required');

  await profileService.saveProfile(shipper.id, {
    role: 'shipper',
    fullName: 'Shipper Name',
    phone: '+998901112233',
    address: 'Samarkand',
    age: 25,
  });
  const updated = await userService.findById(shipper.id);
  status = await getOnboardingStatus(updated);
  assert.equal(status.onboardingStatus, 'completed');
});

test('getOnboardingStatus: a driver stays vehicle_required until saveProfile stores a vehicle', async () => {
  const driver = await userService.createUser({
    email: 'onboarding-driver@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await db.run(
    `UPDATE users SET role = 'driver', full_name = 'D', phone = '+998901000001', address = 'Tashkent', age = 30
     WHERE id = ?`,
    [driver.id]
  );
  let status = await getOnboardingStatus(await userService.findById(driver.id));
  assert.equal(status.onboardingStatus, 'vehicle_required');

  await profileService.saveProfile(driver.id, {
    role: 'driver',
    fullName: 'D',
    phone: '+998901000001',
    address: 'Tashkent',
    age: 30,
    vehicle: {
      brandModel: 'Isuzu',
      color: 'White',
      plateNumber: '01A111AA',
      sizeLabel: 'Medium',
      capacityTons: 15,
    },
  });
  status = await getOnboardingStatus(await userService.findById(driver.id));
  assert.equal(status.onboardingStatus, 'completed');
});

test('toPublicUserWithOnboarding: includes onboardingStatus, missingFields, and a prefillable vehicle', async () => {
  const driver = await userService.createUser({
    email: 'onboarding-public@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await profileService.saveProfile(driver.id, {
    role: 'driver',
    fullName: 'D',
    phone: '+998900000000',
    address: 'Tashkent',
    age: 30,
    lat: 41.3,
    lng: 69.24,
    vehicle: {
      brandModel: 'Isuzu',
      color: 'White',
      plateNumber: '01A111AA',
      sizeLabel: 'Medium',
      amenities: { refrigerated: true },
      capacityTons: 15,
    },
  });
  const payload = await toPublicUserWithOnboarding(await userService.findById(driver.id));
  assert.equal(payload.onboardingStatus, 'completed');
  assert.deepEqual(payload.missingFields, []);
  assert.equal(payload.vehicle.brandModel, 'Isuzu');
  assert.equal(payload.vehicle.plateNumber, '01A111AA');
  assert.equal(payload.vehicle.amenities.refrigerated, true);
});

// --- Business-operation gating ---

const ROUTE = {
  pickup: { label: 'A', lat: 41.3, lng: 69.24 },
  dropoff: { label: 'B', lat: 41.33, lng: 69.28 },
};

test('createListing rejects an onboarding-incomplete shipper', async () => {
  const shipper = await userService.createUser({
    email: 'incomplete-shipper@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await db.run("UPDATE users SET role = 'shipper' WHERE id = ?", [shipper.id]); // no phone/address/age

  const result = await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 1000,
    ...ROUTE,
  });
  assert.equal(result.ok, false);
  assert.equal(result.reason, 'profile_incomplete');
  assert.equal(result.onboardingStatus, 'profile_required');
});

test('acceptListing rejects an onboarding-incomplete driver even if a listing exists to accept', async () => {
  const shipper = await userService.createUser({
    email: 'complete-shipper2@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await db.run(
    `UPDATE users SET role = 'shipper', full_name = 'S', phone = '+998901000002', address = 'Tashkent', age = 30
     WHERE id = ?`,
    [shipper.id]
  );
  const created = await cargoListingService.createListing(shipper.id, {
    cargoType: 'general',
    price: 1000,
    ...ROUTE,
  });
  assert.equal(created.ok, true);

  const driver = await userService.createUser({
    email: 'no-vehicle-driver@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await db.run(
    `UPDATE users SET role = 'driver', full_name = 'D', phone = '+998901000003', address = 'Tashkent', age = 30
     WHERE id = ?`,
    [driver.id]
  ); // driver profile complete, but no vehicle row at all

  const result = await cargoListingService.acceptListing(driver.id, created.listing.id);
  assert.equal(result.ok, false);
  assert.equal(result.reason, 'profile_incomplete');
  assert.equal(result.onboardingStatus, 'vehicle_required');
});

test('listNearby rejects an onboarding-incomplete driver (role set, nothing else)', async () => {
  const driver = await userService.createUser({
    email: 'bare-role-driver@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await db.run("UPDATE users SET role = 'driver' WHERE id = ?", [driver.id]);

  const result = await cargoListingService.listNearby(driver.id, { lat: 41.3, lng: 69.24 });
  assert.equal(result.ok, false);
  assert.equal(result.reason, 'profile_incomplete');
  assert.equal(result.onboardingStatus, 'profile_required');
});

test('setAvailability refuses to bring an onboarding-incomplete driver online', async () => {
  const driver = await userService.createUser({
    email: 'incomplete-availability@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await db.run(
    `UPDATE users SET role = 'driver', full_name = 'D', phone = '+998901000004', address = 'Tashkent', age = 30
     WHERE id = ?`,
    [driver.id]
  ); // still no vehicle

  const result = await profileService.setAvailability(driver.id, {
    isAvailable: true,
    lat: 41.3,
    lng: 69.24,
  });
  assert.equal(result.ok, false);
  assert.equal(result.reason, 'profile_incomplete');
  assert.equal(result.onboardingStatus, 'vehicle_required');
});

test('setAvailability still allows an onboarding-incomplete driver to go offline', async () => {
  const driver = await userService.createUser({
    email: 'incomplete-offline@test.com',
    authProvider: 'email',
    isVerified: true,
  });
  await db.run("UPDATE users SET role = 'driver' WHERE id = ?", [driver.id]);

  const result = await profileService.setAvailability(driver.id, { isAvailable: false });
  assert.equal(result.ok, true);
});
