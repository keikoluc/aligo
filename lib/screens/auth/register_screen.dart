import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/auth_api.dart';
import '../../core/onboarding_routing.dart';
import '../../core/storage/session_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_model.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

/// Step 3 of the auth flow — shown only when [OtpScreen] reports that a
/// verified email has no account yet. Collects the one thing an
/// existing user already has on file (a name) and the one thing every
/// account needs before it's usable (a role), then creates the account.
///
/// A returning user's [OtpScreen] call never routes here.
class RegisterScreen extends StatefulWidget {
  final String email;
  final String registrationToken;

  const RegisterScreen({
    super.key,
    required this.email,
    required this.registrationToken,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();

  final _authApi = AuthApi();
  final _sessionStorage = SessionStorage();

  UserRole? _selectedRole;
  bool _isSubmitting = false;
  String? _roleError;

  @override
  void dispose() {
    _fullNameController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppLocalizations.of(context)!.enterFullName;
    }
    return null;
  }

  Future<void> _handleCreateAccount() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool formOk = _formKey.currentState!.validate();
    setState(() => _roleError = _selectedRole == null ? l10n.selectRoleRequired : null);
    if (!formOk || _selectedRole == null) return;

    setState(() => _isSubmitting = true);
    try {
      final AuthResult result = await _authApi.register(
        registrationToken: widget.registrationToken,
        fullName: _fullNameController.text.trim(),
        role: _selectedRole!,
      );
      await _sessionStorage.saveToken(result.token);
      if (!mounted) return;
      // Account now exists with a name and role (onboardingStatus is
      // 'profile_required' at this point — see onboardingService.js) —
      // routeForOnboarding hands off to the profile-completion step
      // (phone, address, and vehicle details for drivers) rather than
      // dropping the user straight into the dashboard without that
      // information. Going through the same shared router (instead of
      // pushing ProfileFormScreen directly) is what makes closing the app
      // right here and reopening it later resume at this exact step
      // instead of skipping straight to Home — see main.dart/_resumeSession.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => routeForOnboarding(token: result.token, user: result.user),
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

    return Scaffold(
      appBar: AppBar(title: Text(l10n.registerTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.registerSubtitle, style: textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  controller: _fullNameController,
                  label: l10n.fullNameLabel,
                  hint: l10n.fullNameHint,
                  prefixIcon: Icons.person_outline,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  validator: _validateName,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(l10n.roleSelectTitle, style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                _SelectableRoleCard(
                  icon: Icons.inventory_2_outlined,
                  title: l10n.shipperRoleTitle,
                  subtitle: l10n.shipperRoleSubtitle,
                  selected: _selectedRole == UserRole.shipper,
                  onTap: () => setState(() {
                    _selectedRole = UserRole.shipper;
                    _roleError = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.sm),
                _SelectableRoleCard(
                  icon: Icons.local_shipping_outlined,
                  title: l10n.driverRoleTitle,
                  subtitle: l10n.driverRoleSubtitle,
                  selected: _selectedRole == UserRole.driver,
                  onTap: () => setState(() {
                    _selectedRole = UserRole.driver;
                    _roleError = null;
                  }),
                ),
                if (_roleError != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _roleError!,
                    style: textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: l10n.createAccountButton,
                  isLoading: _isSubmitting,
                  loadingLabel: l10n.creatingAccountLabel,
                  onPressed: _handleCreateAccount,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectableRoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _SelectableRoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.slateLight : AppColors.offWhite,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: selected ? scheme.secondary : scheme.outline,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected ? AppColors.amber : scheme.outline,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Icon(icon, color: AppColors.slate, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? scheme.secondary : scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
