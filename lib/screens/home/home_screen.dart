import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/auth/logout_flow.dart';
import '../../core/config/app_config.dart';
import '../../core/nav_rail_position.dart';
import '../../core/network/app_version_api.dart';
import '../../core/network/push_service.dart';
import '../../core/network/support_api.dart';
import '../../core/storage/nav_position_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_model.dart';
import '../../widgets/aligo_bottom_nav.dart';
import '../cargo/my_deliveries_screen.dart';
import '../cargo/my_shipments_screen.dart';
import '../cargo/nearby_loads_screen.dart';
import '../cargo/post_listing_screen.dart';
import '../profile/profile_screen.dart';
import '../support/support_chat_screen.dart';
import 'dashboard_home_body.dart';

/// Hub screen of the Aligo app: a card-based, role-aware Home dashboard
/// behind a bottom nav (rail on wide/web layouts) with 4 tabs plus a
/// floating "+" action for the role's primary flow (post a shipment /
/// find a nearby load).
class HomeScreen extends StatefulWidget {
  final String token;
  final UserModel user;

  const HomeScreen({super.key, required this.token, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool get _isShipper => widget.user.role == UserRole.shipper;

  int _tabIndex = 0;
  bool _railCollapsed = false;
  NavRailPosition _navPosition = NavRailPosition.left;
  final _navPositionStorage = NavPositionStorage();
  AppVersionInfo? _updateInfo;
  bool _updateBannerDismissed = false;
  late final List<Widget> _tabBodies;

  @override
  void initState() {
    super.initState();
    registerForPushNotifications(widget.token);
    _checkForUpdate();
    _loadNavPosition();
    _tabBodies = [
      DashboardHomeBody(
        token: widget.token,
        user: widget.user,
        onOpenMessages: () => _selectTab(2),
        onOpenProfile: () => _selectTab(3),
        onSearchTap: _openRoleAction,
      ),
      _isShipper
          ? MyShipmentsScreen(token: widget.token, user: widget.user)
          : MyDeliveriesScreen(token: widget.token, user: widget.user),
      SupportChatScreen(token: widget.token),
      ProfileScreen(token: widget.token, user: widget.user),
    ];
  }

  Future<void> _loadNavPosition() async {
    String? name;
    try {
      name = await _navPositionStorage.readPosition();
    } catch (_) {
      name = null;
    }
    if (!mounted || name == null) return;
    setState(() => _navPosition = NavRailPosition.fromName(name));
  }

  void _changeNavPosition(NavRailPosition position) {
    setState(() => _navPosition = position);
    _navPositionStorage.savePosition(position.name);
  }

  Future<void> _checkForUpdate() async {
    // Only the sideloaded Android build needs this — the web build is
    // always the latest by definition, and there's no iOS build yet.
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final info = await AppVersionApi().fetchLatest();
    if (!mounted || info == null) return;
    if (info.latestVersionCode > AppConfig.currentVersionCode) {
      setState(() => _updateInfo = info);
    }
  }

  void _selectTab(int index) {
    setState(() => _tabIndex = index);
    if (index == 2) {
      // Fire-and-forget: clears the chat unread badge shown on the
      // dashboard header as soon as the user opens the tab.
      SupportApi().markRead(widget.token);
    }
  }

  void _openRoleAction() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _isShipper
            ? PostListingScreen(token: widget.token, user: widget.user)
            : NearbyLoadsScreen(token: widget.token, user: widget.user),
      ),
    );
  }

  List<NavItemData> _navItems(AppLocalizations l10n) => [
    NavItemData(icon: Icons.home_outlined, selectedIcon: Icons.home, label: l10n.navHome),
    NavItemData(
      icon: Icons.local_shipping_outlined,
      selectedIcon: Icons.local_shipping,
      label: l10n.navLoads,
    ),
    NavItemData(
      icon: Icons.chat_bubble_outline,
      selectedIcon: Icons.chat_bubble,
      label: l10n.navMessages,
    ),
    NavItemData(icon: Icons.person_outline, selectedIcon: Icons.person, label: l10n.navProfile),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final items = _navItems(l10n);
    final IconData actionIcon = _isShipper ? Icons.add : Icons.search;
    final String actionLabel = _isShipper ? l10n.fabPostCargoLabel : l10n.fabPublishRouteLabel;

    final Widget content = Stack(
      children: [
        IndexedStack(index: _tabIndex, children: _tabBodies),
        if (_updateInfo != null && !_updateBannerDismissed)
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: SafeArea(
              top: false,
              child: _UpdateBanner(
                versionName: _updateInfo!.latestVersionName,
                onDownload: () => launchUrl(
                  Uri.parse(_updateInfo!.downloadUrl),
                  mode: LaunchMode.externalApplication,
                ),
                onDismiss: () => setState(() => _updateBannerDismissed = true),
              ),
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= AppBreakpoints.web;
        if (isWide) {
          final Widget rail = AligoNavigationRail(
            items: items,
            selectedIndex: _tabIndex,
            onSelect: _selectTab,
            onAction: _openRoleAction,
            actionIcon: actionIcon,
            actionLabel: actionLabel,
            collapsed: _railCollapsed,
            onToggleCollapse: () => setState(() => _railCollapsed = !_railCollapsed),
            onLogout: () => confirmLogout(context, l10n),
            logoutLabel: l10n.logout,
            position: _navPosition,
            onChangePosition: _changeNavPosition,
          );
          final Widget page = Expanded(
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: content,
                ),
              ),
            ),
          );

          final Widget body = switch (_navPosition) {
            NavRailPosition.left => Row(children: [rail, page]),
            NavRailPosition.right => Row(children: [page, rail]),
            NavRailPosition.top => Column(children: [rail, page]),
            NavRailPosition.bottom => Column(children: [page, rail]),
          };
          return Scaffold(body: body);
        }
        return Scaffold(
          body: content,
          bottomNavigationBar: AligoBottomNav(
            items: items,
            selectedIndex: _tabIndex,
            onSelect: _selectTab,
            onAction: _openRoleAction,
            actionIcon: actionIcon,
            actionLabel: actionLabel,
          ),
        );
      },
    );
  }
}

class _UpdateBanner extends StatelessWidget {
  final String versionName;
  final VoidCallback onDownload;
  final VoidCallback onDismiss;

  const _UpdateBanner({
    required this.versionName,
    required this.onDownload,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Material(
      color: isDark ? AppColors.surfaceDark : AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.system_update, color: AppColors.amber),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.updateAvailableTitle, style: textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    l10n.updateAvailableBody(versionName),
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: onDownload,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(l10n.updateDownloadButton),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.close, size: 18, color: scheme.onSurfaceVariant),
              onPressed: onDismiss,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }
}
