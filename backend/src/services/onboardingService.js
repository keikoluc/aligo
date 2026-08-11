const db = require('../db');
const userService = require('./userService');

// Where a user's onboarding actually stands, computed from the same data
// every other part of the backend already reads/writes — no new column,
// no separate "onboarding complete" flag that could drift out of sync
// with the real profile. This is the single source of truth for both
// startup routing (Flutter) and for gating operational endpoints
// (createListing/acceptListing/listNearby/dispatch matching) so a
// half-onboarded account can never quietly act as a fully operational
// one just because `role` happens to be set.
//
// role is set as soon as RegisterScreen/RoleSelectScreen submit it —
// *before* ProfileFormScreen collects the rest (see auth.js /register) —
// so `role != null` was never a safe proxy for "onboarding done". These
// four states are, in order:
//   role_required    -> no role chosen yet
//   profile_required -> role set, but name/phone/address/age missing
//   vehicle_required -> driver only: profile done, no vehicle on file
//   completed        -> everything the app actually requires is present

// Mirrors profileService.validate()'s own requirements exactly, so
// "onboarding complete" and "the form would accept this" never disagree.
const REQUIRED_VEHICLE_TEXT_FIELDS = ['brand_model', 'color', 'plate_number', 'size_label'];

function hasText(value) {
  return typeof value === 'string' && value.trim().length > 0;
}

// Pure — no DB access, so this can be called directly by anything that
// already has the user/vehicle rows in hand (matchScoreService, tests)
// without an extra query, and by getOnboardingStatus below for everyone
// else.
function computeOnboardingStatus(user, vehicle) {
  if (!user.role) {
    return { onboardingStatus: 'role_required', missingFields: ['role'] };
  }

  const missingFields = [];
  if (!hasText(user.full_name)) missingFields.push('fullName');
  if (!hasText(user.phone)) missingFields.push('phone');
  if (!hasText(user.address)) missingFields.push('address');
  if (user.age == null) missingFields.push('age');

  // Informational, never blocking: geocoding a typed address into
  // lat/lng is a best-effort step at submit time (see
  // ProfileFormScreen._submit), so a user who filled in everything the
  // form asked for can still legitimately have no coordinates yet. Listing
  // this lets the app nudge them to fix it without re-trapping them in
  // onboarding for something outside their control.
  const missingLocation = user.lat == null || user.lng == null;

  if (missingFields.length > 0) {
    return {
      onboardingStatus: 'profile_required',
      missingFields: missingLocation ? [...missingFields, 'location'] : missingFields,
    };
  }

  if (user.role === 'driver') {
    const vehicleMissing =
      !vehicle || REQUIRED_VEHICLE_TEXT_FIELDS.some((field) => !hasText(vehicle[field]));
    if (vehicleMissing) {
      return {
        onboardingStatus: 'vehicle_required',
        missingFields: missingLocation ? ['vehicle', 'location'] : ['vehicle'],
      };
    }
  }

  return {
    onboardingStatus: 'completed',
    missingFields: missingLocation ? ['location'] : [],
  };
}

async function fetchVehicle(userId) {
  return db.get('SELECT * FROM driver_vehicles WHERE user_id = ?', [userId]);
}

// DB-backed convenience wrapper for callers that don't already have the
// vehicle row (routes, mostly). Only fetches it for drivers — a shipper's
// status never depends on driver_vehicles.
async function getOnboardingStatus(user) {
  const vehicle = user.role === 'driver' ? await fetchVehicle(user.id) : null;
  return computeOnboardingStatus(user, vehicle);
}

async function isOnboardingComplete(user) {
  const { onboardingStatus } = await getOnboardingStatus(user);
  return onboardingStatus === 'completed';
}

// Same shape DriverVehicleModel.toJson() produces on the Flutter side, so
// a fetched vehicle can be fed straight back into the edit form without a
// separate parsing path.
function toPublicVehicle(vehicle) {
  if (!vehicle) return null;
  return {
    brandModel: vehicle.brand_model,
    color: vehicle.color,
    plateNumber: vehicle.plate_number,
    sizeLabel: vehicle.size_label,
    capacityTons: vehicle.capacity_tons ?? null,
    amenities: {
      refrigerated: !!vehicle.has_refrigeration,
      sideRearTent: !!vehicle.has_side_rear_tent,
      lift: !!vehicle.has_lift,
      tieDownStraps: !!vehicle.has_tie_down_straps,
    },
  };
}

// The one function every user-serializing route should call instead of
// userService.toPublicUser directly — same public user shape, plus
// onboardingStatus/missingFields (so the app knows where to route) and
// vehicle (so an edit/resume form can prefill it instead of asking a
// driver to re-type a truck they already registered).
async function toPublicUserWithOnboarding(user) {
  const vehicle = user.role === 'driver' ? await fetchVehicle(user.id) : null;
  const { onboardingStatus, missingFields } = computeOnboardingStatus(user, vehicle);
  return {
    ...userService.toPublicUser(user),
    onboardingStatus,
    missingFields,
    vehicle: toPublicVehicle(vehicle),
  };
}

module.exports = {
  computeOnboardingStatus,
  getOnboardingStatus,
  isOnboardingComplete,
  fetchVehicle,
  toPublicVehicle,
  toPublicUserWithOnboarding,
};
