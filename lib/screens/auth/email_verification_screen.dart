import 'package:flutter/material.dart';

import '../../core/network/auth_api.dart';
import '../../core/onboarding_routing.dart';
import '../../core/storage/session_storage.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/auth/auth_form_scaffold.dart';
import '../../widgets/auth/auth_panel_highlight.dart';
import '../../widgets/auth/auth_side_panel.dart';
import '../../widgets/otp_code_form.dart';

/// Registration's final step: confirms the email OTP sent by
/// [RegisterScreen], then activates the account and logs the user
/// straight in — see routes/auth.js's `/verify-email`. Never reachable
/// from normal login (see LoginScreen) — OTP is registration
/// verification and password recovery only, not a sign-in path.
class EmailVerificationScreen extends StatefulWidget {
  final String email;

  const EmailVerificationScreen({super.key, required this.email});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final _authApi = AuthApi();
  final _sessionStorage = SessionStorage();

  Future<void> _handleVerify(String code) async {
    final result = await _authApi.verifyEmail(email: widget.email, code: code);
    await _sessionStorage.saveToken(result.token);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) =>
            routeForOnboarding(token: result.token, user: result.user),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return AuthFormScaffold(
      title: l10n.verifyEmailTitle,
      sidePanel: AuthSidePanel(
        child: AuthPanelHighlight(
          headline: l10n.loginSidePanelHeadline,
          subtext: l10n.loginSidePanelSubtitle,
        ),
      ),
      formContent: OtpCodeForm(
        title: l10n.enterCodeTitle,
        subtitle: l10n.otpSentTo(widget.email),
        submitLabel: l10n.verifyAndContinue,
        submittingLabel: l10n.verifyingLabel,
        onSubmit: _handleVerify,
        onResend: () => _authApi.resendVerification(widget.email),
        changeIdentifierLabel: l10n.changeEmail,
        // The email field is still filled in on RegisterScreen
        // underneath — popping back to it is the fix for a typo.
        onChangeIdentifier: () => Navigator.of(context).pop(),
      ),
    );
  }
}
