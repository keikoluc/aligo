import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/auth_api.dart';
import '../../core/onboarding_routing.dart';
import '../../core/storage/session_storage.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth/auth_form_scaffold.dart';
import '../../widgets/auth/auth_panel_highlight.dart';
import '../../widgets/auth/auth_side_panel.dart';
import '../../widgets/primary_button.dart';

/// Last step of password recovery: the phone was verified via an emailed
/// OTP on the previous screen, so this one only asks for the new
/// password itself and calls `POST /api/auth/reset-password`, which
/// auto-logs the user in on success. Also doubles as the "set your first
/// password" path for a passwordless account (Google-only sign-ups, or
/// pre-redesign accounts) — same call, same screen.
class NewPasswordScreen extends StatefulWidget {
  final String phone;
  final String code;

  const NewPasswordScreen({super.key, required this.phone, required this.code});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();

  final _authApi = AuthApi();
  final _sessionStorage = SessionStorage();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (value == null || value.length < 8) return l10n.passwordTooShortClient;
    return null;
  }

  String? _validatePasswordConfirm(String? value) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (value != _passwordController.text) {
      return l10n.passwordsDoNotMatchClient;
    }
    return null;
  }

  Future<void> _handleReset() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final result = await _authApi.resetPassword(
        phone: widget.phone,
        code: widget.code,
        newPassword: _passwordController.text,
        newPasswordConfirm: _passwordConfirmController.text,
      );
      await _sessionStorage.saveToken(result.token);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) =>
              routeForOnboarding(token: result.token, user: result.user),
        ),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return AuthFormScaffold(
      title: l10n.newPasswordTitle,
      sidePanel: AuthSidePanel(
        child: AuthPanelHighlight(
          headline: l10n.loginSidePanelHeadline,
          subtext: l10n.loginSidePanelSubtitle,
        ),
      ),
      formContent: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.newPasswordSubtitle, style: textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              controller: _passwordController,
              label: l10n.passwordLabel,
              hint: l10n.passwordHint,
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              textInputAction: TextInputAction.next,
              validator: _validatePassword,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _passwordConfirmController,
              label: l10n.passwordConfirmLabel,
              hint: l10n.enterPasswordConfirm,
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: _validatePasswordConfirm,
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: l10n.resetPasswordButton,
              isLoading: _isSubmitting,
              loadingLabel: l10n.resettingPasswordLabel,
              onPressed: _handleReset,
            ),
          ],
        ),
      ),
    );
  }
}
