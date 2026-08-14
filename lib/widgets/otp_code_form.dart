import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/network/auth_api.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import 'primary_button.dart';

/// The 6-digit code entry UI, shared by every place ALIGO's redesigned
/// auth flow uses an OTP: email verification during registration
/// (EmailVerificationScreen) and password recovery
/// (ForgotPasswordCodeScreen) — same input/resend/error chrome, different
/// [onSubmit]/[onResend] wiring per caller. Never used for normal login
/// anymore — see LoginScreen.
class OtpCodeForm extends StatefulWidget {
  final String title;
  final String subtitle;
  final String submitLabel;
  final String submittingLabel;
  final Future<void> Function(String code) onSubmit;
  final Future<void> Function() onResend;
  final String changeIdentifierLabel;
  final VoidCallback onChangeIdentifier;

  const OtpCodeForm({
    super.key,
    required this.title,
    required this.subtitle,
    required this.submitLabel,
    required this.submittingLabel,
    required this.onSubmit,
    required this.onResend,
    required this.changeIdentifierLabel,
    required this.onChangeIdentifier,
  });

  @override
  State<OtpCodeForm> createState() => _OtpCodeFormState();
}

class _OtpCodeFormState extends State<OtpCodeForm> {
  final _codeController = TextEditingController();
  bool _isSubmitting = false;
  bool _isResending = false;
  String? _errorText;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String code = _codeController.text.trim();
    if (code.length != 6) {
      setState(() => _errorText = l10n.enterSixDigitCode);
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });
    try {
      await widget.onSubmit(code);
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _resend() async {
    if (_isResending) return;
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    setState(() {
      _isResending = true;
      _errorText = null;
    });
    try {
      await widget.onResend();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.newCodeSent)));
    } on RateLimitException catch (e) {
      if (mounted) setState(() => _errorText = l10n.retryAfterSecondsMessage(e.retryAfterSeconds));
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.title, style: textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(widget.subtitle, style: textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.xl),
        TextField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 6,
          style: textTheme.headlineMedium?.copyWith(letterSpacing: 12),
          decoration: InputDecoration(
            counterText: '',
            hintText: '000000',
            errorText: _errorText,
          ),
          onChanged: (_) {
            if (_errorText != null) setState(() => _errorText = null);
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: widget.submitLabel,
          isLoading: _isSubmitting,
          loadingLabel: widget.submittingLabel,
          onPressed: _submit,
        ),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: TextButton(
            onPressed: _isResending ? null : _resend,
            child: Text(
              _isResending ? l10n.sending : l10n.resendPrompt,
              style: textTheme.bodyMedium?.copyWith(color: scheme.secondary, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: widget.onChangeIdentifier,
            child: Text(widget.changeIdentifierLabel, style: textTheme.bodyMedium),
          ),
        ),
      ],
    );
  }
}
