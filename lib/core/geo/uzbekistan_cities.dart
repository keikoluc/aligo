/// Hand-maintained lat/lng lookup for Uzbekistan's major cities, used only
/// to plot the Home dashboard's trending-routes mini map. Not sourced from
/// the backend — `pickup_label`/`dropoff_label` on a cargo listing are
/// free-text geocoding results, so this is a best-effort match by name,
/// not a guarantee every route can be plotted.
const Map<String, ({double lat, double lng})> uzbekistanCities = {
  'Toshkent': (lat: 41.2995, lng: 69.2401),
  'Tashkent': (lat: 41.2995, lng: 69.2401),
  'Samarqand': (lat: 39.6270, lng: 66.9750),
  'Samarkand': (lat: 39.6270, lng: 66.9750),
  'Buxoro': (lat: 39.7747, lng: 64.4286),
  'Bukhara': (lat: 39.7747, lng: 64.4286),
  'Andijon': (lat: 40.7821, lng: 72.3442),
  'Andijan': (lat: 40.7821, lng: 72.3442),
  'Namangan': (lat: 40.9983, lng: 71.6726),
  "Farg'ona": (lat: 40.3864, lng: 71.7864),
  'Fergana': (lat: 40.3864, lng: 71.7864),
  'Qarshi': (lat: 38.8606, lng: 65.7891),
  'Termiz': (lat: 37.2242, lng: 67.2783),
  'Termez': (lat: 37.2242, lng: 67.2783),
  'Nukus': (lat: 42.4531, lng: 59.6103),
  'Urganch': (lat: 41.5500, lng: 60.6333),
  'Urgench': (lat: 41.5500, lng: 60.6333),
  'Jizzax': (lat: 40.1158, lng: 67.8422),
  'Guliston': (lat: 40.4897, lng: 68.7842),
  'Navoiy': (lat: 40.0844, lng: 65.3792),
  "Qo'qon": (lat: 40.5283, lng: 70.9425),
  'Margilan': (lat: 40.4722, lng: 71.7247),
  "Marg'ilon": (lat: 40.4722, lng: 71.7247),
  'Chirchiq': (lat: 41.4686, lng: 69.5822),
  'Angren': (lat: 41.0167, lng: 70.1439),
  'Nurafshon': (lat: 41.0161, lng: 69.3450),
};

/// Approximate bounding box of Uzbekistan, used to project a lat/lng into
/// a 0..1 fraction of a canvas.
const double _minLat = 37.0;
const double _maxLat = 45.7;
const double _minLng = 55.9;
const double _maxLng = 73.3;

/// Case/whitespace-tolerant lookup — cargo listing labels come from free
/// geocoding search results, so exact-key matches would miss a lot.
({double lat, double lng})? findCity(String label) {
  final String needle = label.trim().toLowerCase();
  for (final entry in uzbekistanCities.entries) {
    if (entry.key.toLowerCase() == needle) return entry.value;
  }
  for (final entry in uzbekistanCities.entries) {
    if (needle.contains(entry.key.toLowerCase())) return entry.value;
  }
  return null;
}

/// Projects a lat/lng into a fractional (0..1, 0..1) position — multiply
/// by the canvas size to get pixel coordinates. Latitude is flipped since
/// screen y grows downward while latitude grows northward.
({double dx, double dy}) projectFraction(double lat, double lng) {
  final double dx = (lng - _minLng) / (_maxLng - _minLng);
  final double dy = 1 - (lat - _minLat) / (_maxLat - _minLat);
  return (dx: dx.clamp(0, 1), dy: dy.clamp(0, 1));
}
