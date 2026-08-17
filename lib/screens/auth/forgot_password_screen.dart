import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/auth_api.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth/auth_form_scaffold.dart';
import '../../widgets/auth/auth_panel_highlight.dart';
import '../../widgets/auth/auth_side_panel.dart';
import '../../widgets/primary_button.dart';
import 'forgot_password_code_screen.dart';

/// First step of password recovery: phone number only. The backend
/// always responds the same way whether or not the phone matches an
/// account (`POST /api/auth/forgot-password`) — no account-enumeration
/// leak — so this screen always advances to the code-entry step,
/// exactly like the message it shows implies.
class ForgotPasswordScreen extends StatefulWidget {
  final String? initialPhone;

  const ForgotPasswordScreen({super.key, this.initialPhone});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _phoneController = TextEditingController(
    text: widget.initialPhone,
  );

  final _authApi = AuthApi();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppLocalizations.of(context)!.enterPhoneNumber;
    }
    return null;
  }

  Future<void> _handleSendCode() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final String phone = _phoneController.text.trim();
    setState(() => _isSubmitting = true);
    try {
      await _authApi.forgotPassword(phone);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ForgotPasswordCodeScreen(phone: phone),
        ),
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
      title: l10n.forgotPasswordTitle,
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
            Text(l10n.forgotPasswordSubtitle, style: textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              controller: _phoneController,
              label: l10n.phoneNumberLabel,
              hint: l10n.phoneNumberHint,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              validator: _validatePhone,
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: l10n.sendCodeButton,
              isLoading: _isSubmitting,
              loadingLabel: l10n.sendingCodeLabel,
              onPressed: _handleSendCode,
            ),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.backToLoginLink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
