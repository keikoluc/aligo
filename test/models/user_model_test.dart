import 'package:flutter_test/flutter_test.dart';
import 'package:aligo/models/driver_vehicle_model.dart';
import 'package:aligo/models/user_model.dart';

void main() {
  group('UserModel.onboardingComplete', () {
    test('is true when onboardingStatus is "completed"', () {
      final user = UserModel(id: '1', onboardingStatus: 'completed');
      expect(user.onboardingComplete, isTrue);
    });

    test('is true when onboardingStatus is absent (predates this field)', () {
      final user = UserModel(id: '1');
      expect(user.onboardingComplete, isTrue);
    });

    test('is false for role_required/profile_required/vehicle_required', () {
      for (final status in ['role_required', 'profile_required', 'vehicle_required']) {
        final user = UserModel(id: '1', onboardingStatus: status);
        expect(user.onboardingComplete, isFalse, reason: status);
      }
    });
  });

  group('UserModel.fromJson', () {
    test('parses onboardingStatus, missingFields, and a driver vehicle', () {
      final user = UserModel.fromJson({
        'id': 7,
        'role': 'driver',
        'onboardingStatus': 'vehicle_required',
        'missingFields': ['vehicle'],
        'vehicle': null,
      });
      expect(user.onboardingStatus, 'vehicle_required');
      expect(user.missingFields, ['vehicle']);
      expect(user.vehicle, isNull);
      expect(user.onboardingComplete, isFalse);
    });

    test('parses a completed driver profile with its registered vehicle', () {
      final user = UserModel.fromJson({
        'id': 7,
        'role': 'driver',
        'onboardingStatus': 'completed',
        'missingFields': <String>[],
        'vehicle': {
          'brandModel': 'Isuzu NPR',
          'color': 'White',
          'plateNumber': '01A123AA',
          'sizeLabel': 'Medium',
          'capacityTons': 15,
          'amenities': {'refrigerated': true, 'sideRearTent': false, 'lift': false, 'tieDownStraps': false},
        },
      });
      expect(user.onboardingComplete, isTrue);
      expect(user.vehicle!.brandModel, 'Isuzu NPR');
      expect(user.vehicle!.capacityTons, 15);
      expect(user.vehicle!.amenities.contains(VehicleAmenity.refrigerated), isTrue);
    });

    test('missingFields defaults to an empty list when absent', () {
      final user = UserModel.fromJson({'id': 1});
      expect(user.missingFields, isEmpty);
    });
  });
}
