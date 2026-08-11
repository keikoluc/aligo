import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../screens/home/home_screen.dart';
import '../screens/onboarding/profile_form_screen.dart';
import '../screens/onboarding/role_select_screen.dart';

/// The single place that decides which screen a signed-in user should
/// land on, based on `user.onboardingStatus` (see backend
/// onboardingService.js) — NOT `user.role == null`, which used to be the
/// (broken) proxy for "onboarding done". Used at session resume
/// (main.dart) and at every step of the sign-in funnel (OtpScreen,
/// RegisterScreen, LoginScreen's Google branch) so a user who closes the
/// app mid-onboarding always reopens on the exact step they left off on,
/// never OTP again, never dropped into a half-built Home screen.
Widget routeForOnboarding({required String token, required UserModel user}) {
  switch (user.onboardingStatus) {
    case 'role_required':
      return RoleSelectScreen(token: token, user: user);
    case 'profile_required':
    case 'vehicle_required':
      // role is guaranteed non-null here — role_required is the only
      // status that means it isn't, and it's handled above.
      return ProfileFormScreen(
        token: token,
        user: user,
        role: user.role!,
        existingVehicle: user.vehicle,
      );
    case 'completed':
    default:
      // Null/unrecognized onboardingStatus (e.g. a response that predates
      // this field) falls back to "complete" — see UserModel.onboardingComplete
      // — rather than risking trapping an otherwise-normal session.
      return HomeScreen(token: token, user: user);
  }
}
