// Placeholder per-category rates in UZS. Tune these to real-world
// economics once we have data — they're a starting estimate, not a
// pricing policy decision baked in from research.
const RATE_TABLE = {
  general: { label: 'Umumiy yuk', baseFare: 15000, perKm: 1500 },
  furniture: { label: 'Mebel', baseFare: 25000, perKm: 2200 },
  construction: { label: 'Qurilish materiallari', baseFare: 30000, perKm: 2500 },
  perishable: { label: 'Oziq-ovqat / tez buziluvchi', baseFare: 20000, perKm: 1800 },
  equipment: { label: 'Texnika / uskuna', baseFare: 25000, perKm: 2000 },
};

const DEFAULT_RATE = RATE_TABLE.general;

// Per-km surcharges (UZS/km) for special vehicle capabilities the shipper
// requires (not just whatever the eventual driver's truck happens to have
// — see cargoListingService's matching filter). Keys match
// VehicleAmenity.apiKey on the Flutter side and driver_vehicles' has_*
// columns on the backend.
//
// These used to be flat amounts added once regardless of trip length —
// so a refrigerated 1km hop and a refrigerated 500km haul both paid the
// same +15000. Running a reefer unit (or any of these) for 500km burns
// real fuel/wear the whole way, not just at pickup, so the surcharge
// needs to scale with distance like everything else in this formula.
const FEATURE_SURCHARGES = {
  refrigerated: 1000,
  sideRearTent: 500,
  lift: 700,
  tieDownStraps: 350,
};

// A heavier load needs a bigger truck and burns more fuel per km, so cost
// should scale with weight too, not just distance — before this, a 500kg
// parcel and a 20-ton load priced identically. The first BASELINE_TONS is
// folded into the flat per-km rate already (most listings are under it, so
// this only kicks in for the loads that actually need a bigger vehicle);
// placeholder like the rest of RATE_TABLE, not researched pricing policy.
const BASELINE_WEIGHT_TONS = 1;
const WEIGHT_RATE_PER_TON_PER_KM = 150;

function rateFor(cargoType) {
  return RATE_TABLE[cargoType] || DEFAULT_RATE;
}

// Rounds to the nearest 1000 UZS so suggested prices don't look like a
// raw formula output (e.g. 47500 -> 48000).
function roundPrice(amount) {
  return Math.round(amount / 1000) * 1000;
}

function estimatePrice(cargoType, distanceKm, requiredFeatures = {}, weightTons = null) {
  const rate = rateFor(cargoType);
  let total = rate.baseFare + rate.perKm * distanceKm;
  if (typeof weightTons === 'number' && Number.isFinite(weightTons) && weightTons > BASELINE_WEIGHT_TONS) {
    total += (weightTons - BASELINE_WEIGHT_TONS) * WEIGHT_RATE_PER_TON_PER_KM * distanceKm;
  }
  for (const [feature, ratePerKm] of Object.entries(FEATURE_SURCHARGES)) {
    if (requiredFeatures[feature]) total += ratePerKm * distanceKm;
  }
  return roundPrice(total);
}

async function fetchRouteDistanceKm(pickup, dropoff) {
  const token = process.env.MAPBOX_ACCESS_TOKEN;
  if (!token) {
    throw new Error('MAPBOX_ACCESS_TOKEN is not configured on the backend.');
  }

  const coords = `${pickup.lng},${pickup.lat};${dropoff.lng},${dropoff.lat}`;
  const url =
    `https://api.mapbox.com/directions/v5/mapbox/driving/${coords}` +
    `?alternatives=false&overview=false&access_token=${token}`;

  const response = await fetch(url);
  if (!response.ok) {
    throw new Error(`Mapbox Directions request failed (${response.status}).`);
  }

  const body = await response.json();
  const route = body.routes && body.routes[0];
  if (!route) {
    throw new Error('No driving route found between these points.');
  }

  return {
    distanceKm: route.distance / 1000,
    durationMin: route.duration / 60,
  };
}

module.exports = {
  RATE_TABLE,
  FEATURE_SURCHARGES,
  estimatePrice,
  fetchRouteDistanceKm,
};
