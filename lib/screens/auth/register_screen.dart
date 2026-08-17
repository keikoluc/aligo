import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/auth_api.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_model.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth/auth_form_scaffold.dart';
import '../../widgets/auth/auth_side_panel.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/selection_card.dart';
import 'email_verification_screen.dart';

/// Registration collects only the common fields ALIGO needs from
/// everyone (name/phone/email/password/role) — role-specific business
/// data (vehicle, address, etc.) is deferred to the existing onboarding
/// funnel (see routeForOnboarding/ProfileFormScreen), which
/// EmailVerificationScreen hands off to once the email is confirmed.
/// The account is created in a pending, unverified state on submit; it
/// isn't usable to log in until that OTP is confirmed.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();

  final _authApi = AuthApi();

  UserRole? _selectedRole;
  bool _isSubmitting = false;
  String? _roleError;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppLocalizations.of(context)!.enterFullName;
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppLocalizations.of(context)!.enterPhoneNumber;
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (value == null || value.trim().isEmpty) return l10n.invalidEmail;
    if (!value.contains('@') || !value.contains('.')) return l10n.invalidEmail;
    return null;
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

  Future<void> _handleCreateAccount() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool formOk = _formKey.currentState!.validate();
    setState(
      () => _roleError = _selectedRole == null ? l10n.selectRoleRequired : null,
    );
    if (!formOk || _selectedRole == null) return;

    setState(() => _isSubmitting = true);
    try {
      final RegisterResult result = await _authApi.register(
        fullName: _fullNameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        passwordConfirm: _passwordConfirmController.text,
        role: _selectedRole!,
      );
      if (!mounted) return;
      // The account exists but is pending until the emailed code is
      // confirmed — EmailVerificationScreen takes it from here and,
      // once verified, hands off to routeForOnboarding() for the
      // role/profile/vehicle steps this form deliberately skipped.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => EmailVerificationScreen(email: result.email),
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
      title: l10n.registerTitle,
      formMaxWidth: 520,
      sidePanel: AuthSidePanel(
        child: _RegisterStepTracker(
          steps: [
            l10n.registerStepBasicInfo,
            l10n.registerStepVerifyEmail,
            l10n.registerStepCompleteProfile,
          ],
        ),
      ),
      formContent: Form(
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
              textInputAction: TextInputAction.next,
              validator: _validateName,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _phoneController,
              label: l10n.phoneNumberLabel,
              hint: l10n.phoneNumberHint,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: _validatePhone,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _emailController,
              label: l10n.emailAddressLabel,
              hint: l10n.emailAddressHint,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: _validateEmail,
            ),
            const SizedBox(height: AppSpacing.md),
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
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.roleSelectTitle, style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            SelectionCard(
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
            SelectionCard(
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
    );
  }
}

/// The desktop side panel's content on Register: a simple 1-2-3 tracker
/// showing where "fill in the basics" sits relative to the rest of the
/// sign-up funnel (email verification, then the existing onboarding
/// profile/vehicle steps) — orientation, not a functional stepper (there's
/// no back/forward between these; each is its own screen/flow already).
class _RegisterStepTracker extends StatelessWidget {
  final List<String> steps;

  const _RegisterStepTracker({required this.steps});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < steps.length; i++) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == 0 ? scheme.secondary : scheme.outline,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${i + 1}',
                  style: textTheme.labelMedium?.copyWith(
                    color: i == 0
                        ? scheme.onSecondary
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    steps[i],
                    style: textTheme.bodyLarge?.copyWith(
                      color: i == 0
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (i != steps.length - 1)
            Padding(
              padding: const EdgeInsets.only(left: 13.5),
              child: SizedBox(
                height: AppSpacing.lg,
                child: VerticalDivider(
                  color: scheme.outline,
                  width: 1,
                  thickness: 1.5,
                ),
              ),
            ),
        ],
      ],
    );
  }
}
