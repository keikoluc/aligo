import 'driver_vehicle_model.dart';

/// A route-distance-based price suggestion for a not-yet-created listing.
class PriceEstimate {
  final double distanceKm;
  final double durationMin;
  final double suggestedPrice;

  const PriceEstimate({
    required this.distanceKm,
    required this.durationMin,
    required this.suggestedPrice,
  });

  factory PriceEstimate.fromJson(Map<String, dynamic> json) {
    return PriceEstimate(
      distanceKm: (json['distanceKm'] as num).toDouble(),
      durationMin: (json['durationMin'] as num).toDouble(),
      suggestedPrice: (json['suggestedPrice'] as num).toDouble(),
    );
  }
}

/// A named point with coordinates — a cargo listing's pickup or dropoff.
class GeoPoint {
  final String label;
  final double lat;
  final double lng;

  const GeoPoint({required this.label, required this.lat, required this.lng});

  factory GeoPoint.fromJson(Map<String, dynamic> json) {
    return GeoPoint(
      label: json['label'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {'label': label, 'lat': lat, 'lng': lng};
}

/// Lifecycle state of a cargo listing.
enum CargoListingStatus {
  open,
  accepted,
  inTransit,
  completed,
  cancelled;

  static CargoListingStatus fromApiValue(String value) {
    switch (value) {
      case 'accepted':
        return CargoListingStatus.accepted;
      case 'in_transit':
        return CargoListingStatus.inTransit;
      case 'completed':
        return CargoListingStatus.completed;
      case 'cancelled':
        return CargoListingStatus.cancelled;
      default:
        return CargoListingStatus.open;
    }
  }
}

/// Contact details revealed once a listing's two parties are matched,
/// including their aggregate rating from past deliveries.
class ContactInfo {
  final String? fullName;
  final String? phone;
  // A shipper's optional second contact number for this specific listing
  // (e.g. a warehouse loader who isn't them) — only ever set on the
  // shipper side, since only shippers post listings; always null for a
  // driver's ContactInfo.
  final String? phone2;
  final double? ratingAvg;
  final int ratingCount;

  const ContactInfo({
    this.fullName,
    this.phone,
    this.phone2,
    this.ratingAvg,
    this.ratingCount = 0,
  });

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    return ContactInfo(
      fullName: json['fullName'] as String?,
      phone: json['phone'] as String?,
      phone2: json['phone2'] as String?,
      ratingAvg: (json['ratingAvg'] as num?)?.toDouble(),
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// A rating the current user has already submitted for a listing.
class MyRating {
  final int stars;
  final String? comment;

  const MyRating({required this.stars, this.comment});

  factory MyRating.fromJson(Map<String, dynamic> json) {
    return MyRating(
      stars: (json['stars'] as num).toInt(),
      comment: json['comment'] as String?,
    );
  }
}

/// Vehicle capabilities a shipper requires for a listing — reuses
/// [VehicleAmenity] so a driver's own vehicle amenities can be checked
/// against it directly (see [VehicleAmenity.apiKey]).
class RequiredFeatures {
  final Set<VehicleAmenity> features;

  const RequiredFeatures({this.features = const {}});

  bool contains(VehicleAmenity amenity) => features.contains(amenity);
  bool get isEmpty => features.isEmpty;

  factory RequiredFeatures.fromJson(Map<String, dynamic> json) {
    return RequiredFeatures(
      features: {
        for (final amenity in VehicleAmenity.values)
          if (json[amenity.apiKey] == true) amenity,
      },
    );
  }

  Map<String, dynamic> toJson() => {
    for (final amenity in VehicleAmenity.values)
      amenity.apiKey: features.contains(amenity),
  };
}

/// The driver's most recently reported GPS position for a delivery.
class DriverLocation {
  final double lat;
  final double lng;
  final String updatedAt;

  const DriverLocation({
    required this.lat,
    required this.lng,
    required this.updatedAt,
  });

  factory DriverLocation.fromJson(Map<String, dynamic> json) {
    return DriverLocation(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      updatedAt: json['updatedAt'] as String,
    );
  }
}

/// A shipper's posted cargo listing, optionally annotated with the
/// requesting driver's distance to the pickup point.
class CargoListingModel {
  final String id;
  final String cargoType;
  final String? description;
  final GeoPoint pickup;
  final GeoPoint dropoff;
  final double price;
  final double? weightTons;
  final String? pickupDeadline;
  // The shipper's own edit-form values for this listing's contact numbers
  // — only ever populated when the current user *is* the shipper who
  // posted it (see backend toPublicListing's isOwner check); everyone
  // else only ever sees the effective phone via [shipper]'s ContactInfo,
  // once matched.
  final String? contactPhone;
  final String? contactPhone2;
  final CargoListingStatus status;
  final double? distanceKm;
  // Real routed pickup→dropoff distance/duration (Mapbox, computed once on
  // the backend when the listing was created/edited) — distinct from
  // [distanceKm] above, which is how far the current driver is from the
  // pickup point right now, not how long the delivery itself will take.
  final double? routeDistanceKm;
  final double? routeDurationMin;
  final String createdAt;
  // Only set once the listing reaches 'completed' — see
  // cargoListingService.completeListing on the backend. Distinct from
  // createdAt (when the listing was *posted*); this is the date a
  // payment-history view should sort/display by.
  final String? completedAt;
  final ContactInfo? shipper;
  final ContactInfo? driver;
  final DriverLocation? driverLocation;
  final MyRating? myRating;
  final RequiredFeatures requiredFeatures;
  final bool recommended;
  // Auto-dispatch controls — 'manual' (the default, unchanged behavior)
  // or 'auto' ("ALIGO searches and acts for you"). dispatchStatus tracks
  // where an 'auto' listing currently is: idle/searching/offer_sent/
  // matched/exhausted. maxPrice/minDriverRating/autoAssign/
  // dispatchBatchSize are owner-only (mirrors contactPhone's isOwner gate
  // on the backend) — null for anyone browsing a listing that isn't theirs.
  final String dispatchMode;
  final String dispatchStatus;
  final double? maxPrice;
  final double? minDriverRating;
  final bool? autoAssign;
  final int? dispatchBatchSize;

  const CargoListingModel({
    required this.id,
    required this.cargoType,
    this.description,
    required this.pickup,
    required this.dropoff,
    required this.price,
    this.weightTons,
    this.pickupDeadline,
    this.contactPhone,
    this.contactPhone2,
    required this.status,
    this.distanceKm,
    this.routeDistanceKm,
    this.routeDurationMin,
    required this.createdAt,
    this.completedAt,
    this.shipper,
    this.driver,
    this.driverLocation,
    this.myRating,
    this.requiredFeatures = const RequiredFeatures(),
    this.recommended = false,
    this.dispatchMode = 'manual',
    this.dispatchStatus = 'idle',
    this.maxPrice,
    this.minDriverRating,
    this.autoAssign,
    this.dispatchBatchSize,
  });

  bool get isAutoDispatch => dispatchMode == 'auto';

  factory CargoListingModel.fromJson(Map<String, dynamic> json) {
    return CargoListingModel(
      id: json['id'].toString(),
      cargoType: json['cargoType'] as String,
      description: json['description'] as String?,
      pickup: GeoPoint.fromJson(json['pickup'] as Map<String, dynamic>),
      dropoff: GeoPoint.fromJson(json['dropoff'] as Map<String, dynamic>),
      price: (json['price'] as num).toDouble(),
      weightTons: (json['weightTons'] as num?)?.toDouble(),
      pickupDeadline: json['pickupDeadline'] as String?,
      contactPhone: json['contactPhone'] as String?,
      contactPhone2: json['contactPhone2'] as String?,
      status: CargoListingStatus.fromApiValue(json['status'] as String),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      routeDistanceKm: (json['routeDistanceKm'] as num?)?.toDouble(),
      routeDurationMin: (json['routeDurationMin'] as num?)?.toDouble(),
      createdAt: json['createdAt'] as String,
      completedAt: json['completedAt'] as String?,
      recommended: json['recommended'] as bool? ?? false,
      shipper: json['shipper'] != null
          ? ContactInfo.fromJson(json['shipper'] as Map<String, dynamic>)
          : null,
      driver: json['driver'] != null
          ? ContactInfo.fromJson(json['driver'] as Map<String, dynamic>)
          : null,
      driverLocation: json['driverLocation'] != null
          ? DriverLocation.fromJson(json['driverLocation'] as Map<String, dynamic>)
          : null,
      requiredFeatures: json['requiredFeatures'] != null
          ? RequiredFeatures.fromJson(
              json['requiredFeatures'] as Map<String, dynamic>,
            )
          : const RequiredFeatures(),
      myRating: json['myRating'] != null
          ? MyRating.fromJson(json['myRating'] as Map<String, dynamic>)
          : null,
      dispatchMode: json['dispatchMode'] as String? ?? 'manual',
      dispatchStatus: json['dispatchStatus'] as String? ?? 'idle',
      maxPrice: (json['maxPrice'] as num?)?.toDouble(),
      minDriverRating: (json['minDriverRating'] as num?)?.toDouble(),
      autoAssign: json['autoAssign'] as bool?,
      dispatchBatchSize: (json['dispatchBatchSize'] as num?)?.toInt(),
    );
  }

  /// Used to apply a `listing:location` realtime update without
  /// refetching the whole listing over REST.
  CargoListingModel copyWithDriverLocation(DriverLocation location) {
    return CargoListingModel(
      id: id,
      cargoType: cargoType,
      description: description,
      pickup: pickup,
      dropoff: dropoff,
      price: price,
      weightTons: weightTons,
      pickupDeadline: pickupDeadline,
      contactPhone: contactPhone,
      contactPhone2: contactPhone2,
      status: status,
      distanceKm: distanceKm,
      routeDistanceKm: routeDistanceKm,
      routeDurationMin: routeDurationMin,
      createdAt: createdAt,
      completedAt: completedAt,
      shipper: shipper,
      driver: driver,
      driverLocation: location,
      myRating: myRating,
      requiredFeatures: requiredFeatures,
      recommended: recommended,
      dispatchMode: dispatchMode,
      dispatchStatus: dispatchStatus,
      maxPrice: maxPrice,
      minDriverRating: minDriverRating,
      autoAssign: autoAssign,
      dispatchBatchSize: dispatchBatchSize,
    );
  }
}

/// A candidate driver ALIGO considered (and possibly sent an offer to)
/// while auto-dispatching one listing — see `GET /api/cargo/:id/dispatch`.
class DispatchOffer {
  final String id;
  final String driverId;
  final String? driverName;
  final double matchScore;
  final String status;
  final int round;
  final String sentAt;
  final String expiresAt;

  const DispatchOffer({
    required this.id,
    required this.driverId,
    this.driverName,
    required this.matchScore,
    required this.status,
    required this.round,
    required this.sentAt,
    required this.expiresAt,
  });

  factory DispatchOffer.fromJson(Map<String, dynamic> json) {
    return DispatchOffer(
      id: json['id'].toString(),
      driverId: json['driverId'].toString(),
      driverName: json['driverName'] as String?,
      matchScore: (json['matchScore'] as num).toDouble(),
      status: json['status'] as String,
      round: (json['round'] as num).toInt(),
      sentAt: json['sentAt'] as String,
      expiresAt: json['expiresAt'] as String,
    );
  }
}

/// "What is ALIGO currently doing for me?" for one listing — the data
/// source behind DispatchStatusCard's contextual copy.
class DispatchStatus {
  final String dispatchMode;
  final String dispatchStatus;
  final int driversAnalyzed;
  final List<DispatchOffer> offers;

  const DispatchStatus({
    required this.dispatchMode,
    required this.dispatchStatus,
    required this.driversAnalyzed,
    this.offers = const [],
  });

  factory DispatchStatus.fromJson(Map<String, dynamic> json) {
    return DispatchStatus(
      dispatchMode: json['dispatchMode'] as String? ?? 'manual',
      dispatchStatus: json['dispatchStatus'] as String? ?? 'idle',
      driversAnalyzed: (json['driversAnalyzed'] as num?)?.toInt() ?? 0,
      offers: (json['offers'] as List? ?? [])
          .map((e) => DispatchOffer.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// A system-sent offer waiting for a driver's response — "ALIGO brings
/// work to you" — see `GET /api/cargo/offers/mine`.
class PendingOffer {
  final String id;
  final String listingId;
  final double matchScore;
  final String expiresAt;
  final String cargoType;
  final String pickupLabel;
  final String dropoffLabel;
  final double price;

  const PendingOffer({
    required this.id,
    required this.listingId,
    required this.matchScore,
    required this.expiresAt,
    required this.cargoType,
    required this.pickupLabel,
    required this.dropoffLabel,
    required this.price,
  });

  factory PendingOffer.fromJson(Map<String, dynamic> json) {
    return PendingOffer(
      id: json['id'].toString(),
      listingId: json['listingId'].toString(),
      matchScore: (json['matchScore'] as num).toDouble(),
      expiresAt: json['expiresAt'] as String,
      cargoType: json['cargoType'] as String,
      pickupLabel: json['pickupLabel'] as String,
      dropoffLabel: json['dropoffLabel'] as String,
      price: (json['price'] as num).toDouble(),
    );
  }
}
