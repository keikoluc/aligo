import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'core/config/app_config.dart';
import 'core/current_locale.dart';
import 'core/current_theme_mode.dart';
import 'core/network/api_exception.dart';
import 'core/network/profile_api.dart';
import 'core/storage/locale_storage.dart';
import 'core/storage/session_storage.dart';
import 'core/storage/theme_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/web/session_handoff.dart';
import 'l10n/app_localizations.dart';
import 'models/user_model.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/language/language_picker_screen.dart';
import 'screens/onboarding/role_select_screen.dart';
import 'widgets/aligo_map_view.dart';
import 'widgets/primary_button.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AligoMapView.isSupported) {
    MapboxOptions.setAccessToken(AppConfig.mapboxAccessToken);
  }
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Only Android has Firebase config (google-services.json) so far —
    // don't block startup on platforms without it.
  }
  runApp(const AligoApp());
}

/// Root widget of the Aligo premium logistics ecosystem.
class AligoApp extends StatefulWidget {
  const AligoApp({super.key});

  /// Switches the app's language at runtime and re-renders everything
  /// under [AligoApp] in the new locale. Call after persisting the
  /// choice with [LocaleStorage].
  static void setLocale(BuildContext context, Locale locale) {
    context.findAncestorStateOfType<_AligoAppState>()?._setLocale(locale);
  }

  /// Switches the app's appearance (light/dark/follow system) at runtime.
  /// Call after persisting the choice with [ThemeStorage].
  static void setThemeMode(BuildContext context, ThemeMode themeMode) {
    context.findAncestorStateOfType<_AligoAppState>()?._setThemeMode(themeMode);
  }

  @override
  State<AligoApp> createState() => _AligoAppState();
}

class _AligoAppState extends State<AligoApp> {
  final _localeStorage = LocaleStorage();
  final _sessionStorage = SessionStorage();
  final _themeStorage = ThemeStorage();
  Locale? _locale;
  ThemeMode _themeMode = ThemeMode.system;
  bool _checkedStoredLocale = false;
  Widget? _initialHome;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    String? code;
    try {
      code = await _localeStorage.readLanguageCode();
    } catch (_) {
      // Treat a broken/unavailable secure storage the same as "no
      // choice saved yet" rather than hanging on a blank screen.
      code = null;
    }
    final Locale? locale = code != null ? Locale(code) : null;
    if (locale != null) currentLocaleNotifier.value = locale;

    String? themeModeName;
    try {
      themeModeName = await _themeStorage.readThemeMode();
    } catch (_) {
      themeModeName = null;
    }
    final ThemeMode themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == themeModeName,
      orElse: () => ThemeMode.system,
    );
    currentThemeModeNotifier.value = themeMode;

    // A handoff token means the landing page's own login modal
    // (aligoo.uz) already verified this user — save it before deciding
    // where to send them, so opening /app/ signs them straight in
    // instead of asking for email again.
    final String? handoffToken = consumeHandoffToken();
    if (handoffToken != null) {
      await _sessionStorage.saveToken(handoffToken);
    }

    // Only bother resuming a session once a language is already chosen —
    // a brand-new install has no session to resume anyway. A handoff
    // token skips the picker too, since it means there's a session to
    // resume regardless; the app falls back to locale auto-resolution
    // until the user picks one from the in-app language toggle.
    final Widget initialHome = (locale == null && handoffToken == null)
        ? const LanguagePickerScreen()
        : await _resumeSession();

    if (!mounted) return;
    setState(() {
      _locale = locale;
      _themeMode = themeMode;
      _checkedStoredLocale = true;
      _initialHome = initialHome;
    });
  }

  // The app only ever persisted the session token (SessionStorage), never
  // read it back — so every fresh launch/reload dropped a signed-in user
  // straight back onto the login screen. Resolve it against the backend
  // once at startup instead, same as any normal "remembered session".
  Future<Widget> _resumeSession() async {
    String? token;
    try {
      token = await _sessionStorage.readToken();
    } catch (_) {
      token = null;
    }
    if (token == null) return const LoginScreen();

    // Only a backend-confirmed invalid/expired token (401) should sign
    // the user out. A flaky connection, or the backend free-tier Render
    // instance waking up from an idle sleep (can take ~50s), used to be
    // treated the same way, silently discarding an otherwise valid
    // session and bouncing a brand-new user straight back to the login
    // screen. Retry those instead of giving up on the first hiccup; the
    // backoff below adds up to ~65s across 6 attempts to comfortably
    // outlast a cold start.
    //
    // Any other *confirmed* HTTP response (statusCode != null — e.g. a
    // 403 for a blocked account) is not a connectivity problem and will
    // never succeed no matter how long we retry, so surface its real
    // message immediately instead of burning through the backoff and
    // then lying with "couldn't reach server".
    const int maxAttempts = 6;
    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final UserModel user = await ProfileApi().getMe(token: token);
        return user.role == null
            ? RoleSelectScreen(token: token, user: user)
            : HomeScreen(token: token, user: user);
      } catch (err) {
        if (err is ApiException && err.statusCode == 401) {
          await _sessionStorage.clear();
          return const LoginScreen();
        }
        if (err is ApiException && err.statusCode != null) {
          return _SessionResumeErrorScreen(
            message: err.message,
            onRetry: _retryResumeSession,
          );
        }
        if (attempt == maxAttempts) {
          return _SessionResumeErrorScreen(onRetry: _retryResumeSession);
        }
        await Future.delayed(Duration(seconds: attempt * 5));
      }
    }
    return const LoginScreen();
  }

  Future<void> _retryResumeSession() async {
    final Widget home = await _resumeSession();
    if (!mounted) return;
    setState(() => _initialHome = home);
  }

  void _setLocale(Locale locale) {
    currentLocaleNotifier.value = locale;
    setState(() => _locale = locale);
  }

  void _setThemeMode(ThemeMode themeMode) {
    currentThemeModeNotifier.value = themeMode;
    setState(() => _themeMode = themeMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aligo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: !_checkedStoredLocale
          ? const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            )
          : _initialHome,
    );
  }
}

/// Shown when [_AligoAppState._resumeSession] can't confirm a stored
/// session is actually invalid (vs. just unreachable) after retrying —
/// keeps the token intact so the user can retry instead of being
/// silently signed out.
class _SessionResumeErrorScreen extends StatefulWidget {
  final Future<void> Function() onRetry;

  /// Overrides the generic "couldn't reach server" copy when the backend
  /// actually responded with a specific reason (e.g. a blocked account).
  final String? message;

  const _SessionResumeErrorScreen({required this.onRetry, this.message});

  @override
  State<_SessionResumeErrorScreen> createState() =>
      _SessionResumeErrorScreenState();
}

class _SessionResumeErrorScreenState extends State<_SessionResumeErrorScreen> {
  bool _isRetrying = false;

  Future<void> _handleRetry() async {
    setState(() => _isRetrying = true);
    await widget.onRetry();
    if (mounted) setState(() => _isRetrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded, size: 48),
                const SizedBox(height: AppSpacing.md),
                Text(
                  widget.message ?? l10n.couldNotReachServer,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: l10n.retryButton,
                  isLoading: _isRetrying,
                  onPressed: _handleRetry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
