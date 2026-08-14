import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/profile_api.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_model.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

/// Lets a signed-in user change their password, or — for a Google-only
/// account that never had one — set a password for the first time so
/// phone+password login becomes available going forward. Which mode
/// this is in is driven entirely by [UserModel.hasPassword]; the
/// backend (`PUT /api/profile/password`) enforces the same rule
/// independently, so this is a UX nicety, not the real gate.
class ChangePasswordScreen extends StatefulWidget {
  final String token;
  final UserModel user;

  const ChangePasswordScreen({super.key, required this.token, required this.user});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _newPasswordConfirmController = TextEditingController();

  final _profileApi = ProfileApi();
  bool _isSubmitting = false;

  bool get _isSettingFirstPassword => !widget.user.hasPassword;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _newPasswordConfirmController.dispose();
    super.dispose();
  }

  String? _validateCurrentPassword(String? value) {
    if (_isSettingFirstPassword) return null;
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) return l10n.enterCurrentPassword;
    return null;
  }

  String? _validateNewPassword(String? value) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (value == null || value.length < 8) return l10n.passwordTooShortClient;
    return null;
  }

  String? _validateNewPasswordConfirm(String? value) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (value != _newPasswordController.text) return l10n.passwordsDoNotMatchClient;
    return null;
  }

  Future<void> _handleSave() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      await _profileApi.changePassword(
        token: widget.token,
        currentPassword: _isSettingFirstPassword ? null : _currentPasswordController.text,
        newPassword: _newPasswordController.text,
        newPasswordConfirm: _newPasswordConfirmController.text,
      );
      if (!mounted) return;
      final AppLocalizations l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.passwordChangedMessage)));
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isSettingFirstPassword ? l10n.setPasswordTitle : l10n.changePasswordTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isSettingFirstPassword)
                  Text(l10n.setPasswordSubtitle, style: textTheme.bodyMedium),
                if (_isSettingFirstPassword) const SizedBox(height: AppSpacing.xl),
                if (!_isSettingFirstPassword) ...[
                  AppTextField(
                    controller: _currentPasswordController,
                    label: l10n.currentPasswordLabel,
                    hint: l10n.enterCurrentPassword,
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    textInputAction: TextInputAction.next,
                    validator: _validateCurrentPassword,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppTextField(
                  controller: _newPasswordController,
                  label: l10n.passwordLabel,
                  hint: l10n.passwordHint,
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  textInputAction: TextInputAction.next,
                  validator: _validateNewPassword,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _newPasswordConfirmController,
                  label: l10n.passwordConfirmLabel,
                  hint: l10n.enterPasswordConfirm,
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: _validateNewPasswordConfirm,
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: l10n.saveButton,
                  isLoading: _isSubmitting,
                  loadingLabel: l10n.savingLabel,
                  onPressed: _handleSave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
