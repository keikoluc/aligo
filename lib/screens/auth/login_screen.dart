import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/auth_api.dart';
import '../../core/network/google_auth_service.dart';
import '../../core/onboarding_routing.dart';
import '../../core/storage/session_storage.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/aligo_logo.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/google_logo.dart';
import '../../widgets/primary_button.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Daily login — phone number + password, no OTP. OTP only ever shows
/// up during registration (email verification) or password recovery
/// (see RegisterScreen/ForgotPasswordScreen) — never as a normal
/// sign-in step, so a returning user never waits on a code just to open
/// the app.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  final _authApi = AuthApi();
  final _sessionStorage = SessionStorage();

  bool _isSubmitting = false;
  bool _isGoogleSubmitting = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppLocalizations.of(context)!.enterPhoneNumber;
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.enterPassword;
    }
    return null;
  }

  Future<void> _handleLogin() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      final result = await _authApi.login(
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
      );
      await _sessionStorage.saveToken(result.token);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => routeForOnboarding(token: result.token, user: result.user),
        ),
      );
    } on NoPasswordSetException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ForgotPasswordScreen(initialPhone: _phoneController.text.trim()),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isGoogleSubmitting = true);
    try {
      final String? idToken = await GoogleAuthService.signInAndGetIdToken();
      if (idToken == null) return;

      final result = await _authApi.signInWithGoogle(idToken);
      await _sessionStorage.saveToken(result.token);
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => routeForOnboarding(token: result.token, user: result.user),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.googleSignInFailed('$e')),
        ),
      );
    } finally {
      if (mounted) setState(() => _isGoogleSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSpacing.lg),
                        const Center(child: AligoLogo()),
                        const SizedBox(height: AppSpacing.lg),
                        Center(
                          child: Text(
                            l10n.loginWelcomeTitle,
                            style: textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            l10n.loginWelcomeSubtitle,
                            style: textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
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
                          controller: _passwordController,
                          label: l10n.passwordLabel,
                          hint: l10n.enterPassword,
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          validator: _validatePassword,
                          onChanged: (_) {},
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(builder: (_) => const ForgotPasswordScreen()),
                            ),
                            child: Text(l10n.forgotPasswordLink),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        PrimaryButton(
                          label: l10n.loginButton,
                          isLoading: _isSubmitting,
                          loadingLabel: l10n.loggingInLabel,
                          onPressed: _handleLogin,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(l10n.noAccountYet, style: textTheme.bodyMedium),
                              TextButton(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
                                ),
                                child: Text(l10n.createAccountLink),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            Expanded(child: Divider(color: scheme.outline)),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                l10n.orContinueWith,
                                style: textTheme.bodySmall,
                              ),
                            ),
                            Expanded(child: Divider(color: scheme.outline)),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _isGoogleSubmitting
                                    ? null
                                    : _handleGoogleSignIn,
                                icon: _isGoogleSubmitting
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const GoogleLogo(size: 18),
                                label: Text(l10n.google),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {},
                                icon: const Icon(Icons.apple, size: 20),
                                label: Text(l10n.apple),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        const SizedBox(height: AppSpacing.lg),
                        if (kIsWeb) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Center(
                            child: TextButton.icon(
                              onPressed: () => launchUrl(
                                Uri.parse('https://aligoo.uz/download/'),
                                mode: LaunchMode.externalApplication,
                              ),
                              icon: const Icon(Icons.android, size: 18),
                              label: Text(l10n.getAndroidApp),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
