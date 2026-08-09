require('./helpers/testEnv');
const test = require('node:test');
const assert = require('node:assert/strict');

const pricingService = require('../src/services/pricingService');

test('estimatePrice applies the matching category rate', () => {
  // furniture: base 25000 + 2200/km * 10km = 47000
  assert.equal(pricingService.estimatePrice('furniture', 10), 47000);
});

test('estimatePrice falls back to the general rate for an unknown category', () => {
  const known = pricingService.estimatePrice('general', 5);
  const unknown = pricingService.estimatePrice('not-a-real-category', 5);
  assert.equal(unknown, known);
});

test('estimatePrice rounds to the nearest 1000', () => {
  // general: base 15000 + 1500/km * 1.3km = 16950 -> rounds to 17000
  assert.equal(pricingService.estimatePrice('general', 1.3), 17000);
});

test('estimatePrice adds a per-km surcharge for each required vehicle feature', () => {
  const base = pricingService.estimatePrice('general', 5);
  const withRefrigeration = pricingService.estimatePrice('general', 5, {
    refrigerated: true,
  });
  assert.equal(
    withRefrigeration,
    base + pricingService.FEATURE_SURCHARGES.refrigerated * 5
  );
});

test('estimatePrice stacks surcharges for multiple required features', () => {
  // distance=10 keeps every term here an exact multiple of roundPrice's
  // 1000 rounding unit (1500*10, 1000*10, 700*10 all land on round
  // thousands) — otherwise summing two *separately*-rounded estimates
  // wouldn't reliably equal one estimate rounded once at the end.
  const base = pricingService.estimatePrice('general', 10);
  const withBoth = pricingService.estimatePrice('general', 10, {
    refrigerated: true,
    lift: true,
  });
  assert.equal(
    withBoth,
    base +
      pricingService.FEATURE_SURCHARGES.refrigerated * 10 +
      pricingService.FEATURE_SURCHARGES.lift * 10
  );
});

test("estimatePrice's feature surcharge scales with distance, not a flat add-on", () => {
  const shortTrip = pricingService.estimatePrice('general', 1, { refrigerated: true });
  const longTrip = pricingService.estimatePrice('general', 100, { refrigerated: true });
  const shortBase = pricingService.estimatePrice('general', 1);
  const longBase = pricingService.estimatePrice('general', 100);
  // The refrigeration surcharge itself (surcharged price minus its own
  // base fare) should be ~100x bigger for a 100km trip than a 1km one,
  // not the same flat amount either way.
  const shortSurcharge = shortTrip - shortBase;
  const longSurcharge = longTrip - longBase;
  assert.ok(longSurcharge > shortSurcharge * 50);
});

test('estimatePrice ignores features set to false', () => {
  const base = pricingService.estimatePrice('general', 5);
  const withFalseFeatures = pricingService.estimatePrice('general', 5, {
    refrigerated: false,
    lift: false,
  });
  assert.equal(withFalseFeatures, base);
});

test('estimatePrice ignores weight at or under the baseline', () => {
  const base = pricingService.estimatePrice('general', 5);
  assert.equal(pricingService.estimatePrice('general', 5, {}, 1), base);
  assert.equal(pricingService.estimatePrice('general', 5, {}, 0.5), base);
});

test('estimatePrice adds a per-ton-per-km surcharge for weight over the baseline', () => {
  const base = pricingService.estimatePrice('general', 5);
  // 4 tons over baseline * 150/ton/km * 5km = 3000 extra -> same 1000 rounding as the rest
  const heavy = pricingService.estimatePrice('general', 5, {}, 5);
  assert.equal(heavy, base + 3000);
});

test('estimatePrice ignores a missing or invalid weight', () => {
  const base = pricingService.estimatePrice('general', 5);
  assert.equal(pricingService.estimatePrice('general', 5, {}, null), base);
  assert.equal(pricingService.estimatePrice('general', 5, {}, undefined), base);
  assert.equal(pricingService.estimatePrice('general', 5, {}, NaN), base);
});

test('estimatePrice stacks the weight surcharge with feature surcharges', () => {
  // distance=10 and weight=3 (2 tons over the baseline) keep every term
  // an exact multiple of roundPrice's 1000 rounding unit — see the
  // "stacks surcharges for multiple required features" test above for
  // why that matters here.
  const base = pricingService.estimatePrice('general', 10);
  const withBoth = pricingService.estimatePrice('general', 10, { lift: true }, 3);
  // weight surcharge: (3 - 1) tons * 150/ton/km * 10km = 3000
  assert.equal(withBoth, base + pricingService.FEATURE_SURCHARGES.lift * 10 + 3000);
});

test('fetchRouteDistanceKm fails clearly when no Mapbox token is configured', async () => {
  await assert.rejects(
    () =>
      pricingService.fetchRouteDistanceKm(
        { lat: 41.3, lng: 69.24 },
        { lat: 41.33, lng: 69.28 }
      ),
    /MAPBOX_ACCESS_TOKEN/
  );
});
