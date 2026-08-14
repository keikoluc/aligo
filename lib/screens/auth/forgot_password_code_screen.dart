import 'package:flutter/material.dart';

import '../../core/network/auth_api.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/otp_code_form.dart';
import 'new_password_screen.dart';

/// Second step of password recovery: enters the code emailed to the
/// address on file for [phone] (see `POST /api/auth/forgot-password`).
/// There's no standalone "verify this code" endpoint for recovery — the
/// code is actually checked when [NewPasswordScreen] submits it together
/// with the new password (`POST /api/auth/reset-password`), so this
/// screen just collects the digits and hands them along; a wrong code
/// surfaces as an error on the next screen instead of this one.
class ForgotPasswordCodeScreen extends StatelessWidget {
  final String phone;

  const ForgotPasswordCodeScreen({super.key, required this.phone});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final AuthApi authApi = AuthApi();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.forgotPasswordTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: OtpCodeForm(
            title: l10n.enterCodeTitle,
            subtitle: l10n.otpSentToEmailOnFile,
            submitLabel: l10n.continueButton,
            submittingLabel: l10n.sending,
            onSubmit: (code) async {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => NewPasswordScreen(phone: phone, code: code),
                ),
              );
            },
            onResend: () => authApi.forgotPassword(phone),
            changeIdentifierLabel: l10n.changePhoneLink,
            onChangeIdentifier: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }
}
