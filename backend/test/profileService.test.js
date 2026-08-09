require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');

const db = require('../src/db');
const userService = require('../src/services/userService');
const profileService = require('../src/services/profileService');

async function makeUser() {
  return userService.createUser({
    email: `profile${Math.random()}@test.com`,
    authProvider: 'email',
    isVerified: true,
  });
}

function driverProfile(vehicleOverrides = {}) {
  return {
    role: 'driver',
    fullName: 'Jasur Karimov',
    phone: '+998901234567',
    address: 'Tashkent',
    age: 30,
    vehicle: {
      brandModel: 'Isuzu NPR',
      color: 'White',
      plateNumber: '01A123AA',
      sizeLabel: 'Enclosed van, medium size',
      capacityTons: 3.5,
      ...vehicleOverrides,
    },
  };
}

test('saveProfile rejects a driver with no vehicle capacity given', async () => {
  const user = await makeUser();
  const result = await profileService.saveProfile(
    user.id,
    driverProfile({ capacityTons: undefined })
  );
  assert.equal(result.ok, false);
  assert.match(result.error, /capacity/i);
});

test('saveProfile rejects a non-positive or absurd vehicle capacity', async () => {
  const user = await makeUser();
  const zero = await profileService.saveProfile(user.id, driverProfile({ capacityTons: 0 }));
  assert.equal(zero.ok, false);

  const tooBig = await profileService.saveProfile(
    user.id,
    driverProfile({ capacityTons: 500 })
  );
  assert.equal(tooBig.ok, false);
});

test('saveProfile stores a valid vehicle capacity for a driver', async () => {
  const user = await makeUser();
  const result = await profileService.saveProfile(user.id, driverProfile({ capacityTons: 3.5 }));
  assert.equal(result.ok, true);

  const vehicle = await db.get('SELECT capacity_tons FROM driver_vehicles WHERE user_id = ?', [
    user.id,
  ]);
  assert.equal(vehicle.capacity_tons, 3.5);
});

test('saveProfile does not require vehicle capacity for a shipper', async () => {
  const user = await makeUser();
  const result = await profileService.saveProfile(user.id, {
    role: 'shipper',
    fullName: 'Nodira Yusupova',
    phone: '+998901234568',
    address: 'Samarkand',
    age: 27,
  });
  assert.equal(result.ok, true);
});
