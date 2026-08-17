import 'package:flutter/material.dart';

import '../../core/network/auth_api.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/auth/auth_form_scaffold.dart';
import '../../widgets/auth/auth_panel_highlight.dart';
import '../../widgets/auth/auth_side_panel.dart';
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

    return AuthFormScaffold(
      title: l10n.forgotPasswordTitle,
      sidePanel: AuthSidePanel(
        child: AuthPanelHighlight(
          headline: l10n.loginSidePanelHeadline,
          subtext: l10n.loginSidePanelSubtitle,
        ),
      ),
      formContent: OtpCodeForm(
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
    );
  }
}
