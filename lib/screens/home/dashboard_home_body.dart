import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/cargo_api.dart';
import '../../core/network/dashboard_api.dart';
import '../../core/network/notifications_api.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cargo_listing_model.dart';
import '../../models/dashboard_model.dart';
import '../../models/user_model.dart';
import '../../widgets/dashboard/availability_toggle_card.dart';
import '../../widgets/dashboard/cargo_listing_card.dart';
import '../../widgets/dashboard/dashboard_empty_state.dart';
import '../../widgets/dashboard/dashboard_skeletons.dart';
import '../../widgets/dashboard/fade_slide_in.dart';
import '../../widgets/dashboard/hero_section.dart';
import '../../widgets/dashboard/market_overview_card.dart';
import '../../widgets/dashboard/nearby_driver_card.dart';
import '../../widgets/dashboard/notification_preview_tile.dart';
import '../../widgets/dashboard/pressable_scale.dart';
import '../../widgets/dashboard/price_analytics_card.dart';
import '../../widgets/dashboard/route_timeline_card.dart';
import '../../widgets/dashboard/trending_route_card.dart';
import '../../widgets/dashboard/trending_routes_map.dart';
import 'notifications_screen.dart';

/// "Bosh sahifa" tab body: the card-based, role-aware, premium dashboard.
class DashboardHomeBody extends StatefulWidget {
  final String token;
  final UserModel user;
  final VoidCallback onOpenMessages;
  final VoidCallback onOpenProfile;
  final VoidCallback onSearchTap;

  const DashboardHomeBody({
    super.key,
    required this.token,
    required this.user,
    required this.onOpenMessages,
    required this.onOpenProfile,
    required this.onSearchTap,
  });

  @override
  State<DashboardHomeBody> createState() => _DashboardHomeBodyState();
}

class _DashboardHomeBodyState extends State<DashboardHomeBody> {
  final _dashboardApi = DashboardApi();
  final _cargoApi = CargoApi();
  final _notificationsApi = NotificationsApi();
  late UserModel _user;
  late Future<_HomeData> _future;

  bool get _isShipper => _user.role == UserRole.shipper;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _future = _load();
  }

  Future<_HomeData> _load() async {
    final home = await _dashboardApi.fetchHome(
      token: widget.token,
      lat: _user.lat,
      lng: _user.lng,
    );
    List<CargoListingModel> myRoute = const [];
    if (!_isShipper) {
      final deliveries = await _cargoApi.fetchDeliveries(widget.token);
      myRoute = deliveries
          .where(
            (d) =>
                d.status == CargoListingStatus.accepted ||
                d.status == CargoListingStatus.inTransit,
          )
          .toList();
    }
    NotificationModel? latestNotification;
    try {
      final notifications = await _notificationsApi.fetchList(widget.token);
      if (notifications.isNotEmpty) latestNotification = notifications.first;
    } on ApiException {
      // Non-fatal — the rest of the dashboard still works without it.
    }
    return _HomeData(home: home, myRoute: myRoute, latestNotification: latestNotification);
  }

  void _refresh() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_HomeData>(
      future: _future,
      builder: (context, snapshot) {
        final AppLocalizations l10n = AppLocalizations.of(context)!;

        if (snapshot.connectionState != ConnectionState.done) {
          return _LoadingSkeleton(isShipper: _isShipper);
        }
        if (snapshot.hasError) {
          final message = snapshot.error is ApiException
              ? (snapshot.error as ApiException).message
              : l10n.somethingWentWrong;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton(onPressed: _refresh, child: Text(l10n.retryButton)),
                ],
              ),
            ),
          );
        }

        final data = snapshot.data!;
        int sectionIndex = 0;
        int nextIndex() => sectionIndex++;

        return RefreshIndicator(
          onRefresh: () async => _refresh(),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              FadeSlideIn(
                index: nextIndex(),
                child: HeroSection(
                  user: _user,
                  nearbyDriverCount: data.home.nearbyDrivers.length,
                  cargoCount: data.home.nearbyCargo.length,
                  urgentCount: data.home.urgentCargo.length,
                  badges: data.home.badges,
                  onOpenNotifications: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => NotificationsScreen(token: widget.token),
                    ),
                  ),
                  onOpenMessages: widget.onOpenMessages,
                  onOpenProfile: widget.onOpenProfile,
                ),
              ),
              if (data.latestNotification != null) ...[
                const SizedBox(height: AppSpacing.sm),
                FadeSlideIn(
                  index: sectionIndex,
                  child: NotificationPreviewTile(
                    notification: data.latestNotification!,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => NotificationsScreen(token: widget.token),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              FadeSlideIn(
                index: nextIndex(),
                child: PressableScale(
                  onTap: widget.onSearchTap,
                  child: _SearchPill(isShipper: _isShipper),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (!_isShipper) ...[
                FadeSlideIn(
                  index: nextIndex(),
                  child: AvailabilityToggleCard(
                    token: widget.token,
                    user: _user,
                    onChanged: _refresh,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              FadeSlideIn(
                index: nextIndex(),
                child: MarketOverviewCard(
                  activeCargoCount: data.home.nearbyCargo.length + data.home.urgentCargo.length,
                  activeDriverCount: data.home.nearbyDrivers.length,
                  priceAnalytics: data.home.priceAnalytics,
                  topRoute: data.home.trendingRoutes.isNotEmpty ? data.home.trendingRoutes.first : null,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_isShipper) ...[
                FadeSlideIn(index: nextIndex(), child: _SectionTitle(l10n.nearbyDriversTitle)),
                FadeSlideIn(
                  index: sectionIndex,
                  child: data.home.nearbyDrivers.isEmpty
                      ? DashboardEmptyState(
                          icon: Icons.local_shipping_outlined,
                          message: l10n.emptyNearbyDrivers,
                        )
                      : _HorizontalList(
                          height: 260,
                          children: [
                            for (final d in data.home.nearbyDrivers) NearbyDriverCard(driver: d),
                          ],
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (!_isShipper && data.myRoute.isNotEmpty) ...[
                FadeSlideIn(index: nextIndex(), child: RouteTimelineCard(deliveries: data.myRoute)),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (!_isShipper) ...[
                FadeSlideIn(index: nextIndex(), child: _SectionTitle(l10n.urgentCargoTitle)),
                FadeSlideIn(
                  index: sectionIndex,
                  child: data.home.urgentCargo.isEmpty
                      ? DashboardEmptyState(icon: Icons.bolt, message: l10n.emptyUrgentCargo)
                      : _HorizontalList(
                          height: 170,
                          children: [
                            for (final c in data.home.urgentCargo)
                              CargoListingCard(listing: c, urgent: true),
                          ],
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              FadeSlideIn(
                index: nextIndex(),
                child: _SectionTitle(_isShipper ? l10n.nearbyCargoTitle : l10n.matchedCargoTitle),
              ),
              FadeSlideIn(
                index: sectionIndex,
                child: data.home.nearbyCargo.isEmpty
                    ? DashboardEmptyState(
                        icon: Icons.inventory_2_outlined,
                        message: _isShipper ? l10n.emptyNearbyCargo : l10n.emptyMatchedCargo,
                      )
                    : _HorizontalList(
                        height: 170,
                        children: [
                          for (final c in data.home.nearbyCargo) CargoListingCard(listing: c),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (data.home.trendingRoutes.isNotEmpty) ...[
                FadeSlideIn(index: nextIndex(), child: _SectionTitle(l10n.trendingRoutesTitle)),
                FadeSlideIn(index: sectionIndex, child: TrendingRoutesMap(routes: data.home.trendingRoutes)),
                const SizedBox(height: AppSpacing.sm),
                FadeSlideIn(
                  index: sectionIndex,
                  child: _HorizontalList(
                    height: 150,
                    children: [
                      for (final r in data.home.trendingRoutes) TrendingRouteCard(route: r),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (data.home.priceAnalytics != null) ...[
                FadeSlideIn(index: nextIndex(), child: _SectionTitle(l10n.priceAnalyticsTitle)),
                FadeSlideIn(
                  index: sectionIndex,
                  child: PriceAnalyticsCard(analytics: data.home.priceAnalytics!),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _HomeData {
  final DashboardHomeModel home;
  final List<CargoListingModel> myRoute;
  final NotificationModel? latestNotification;

  const _HomeData({required this.home, required this.myRoute, this.latestNotification});
}

class _SearchPill extends StatelessWidget {
  final bool isShipper;

  const _SearchPill({required this.isShipper});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4)),
          BoxShadow(color: AppColors.primaryBlue.withValues(alpha: 0.14), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppColors.primaryBlue),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              isShipper ? l10n.smartSearchShipperHint : l10n.smartSearchDriverHint,
              style: Theme.of(context).textTheme.bodyLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _HorizontalList extends StatelessWidget {
  final double height;
  final List<Widget> children;

  const _HorizontalList({required this.height, required this.children});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) => children[index],
      ),
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  final bool isShipper;

  const _LoadingSkeleton({required this.isShipper});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: const [
        HeroSkeleton(),
        SizedBox(height: AppSpacing.lg),
        MarketOverviewSkeleton(),
        SizedBox(height: AppSpacing.lg),
        HorizontalCardsSkeleton(height: 200),
        SizedBox(height: AppSpacing.lg),
        HorizontalCardsSkeleton(),
        SizedBox(height: AppSpacing.lg),
        ChartCardSkeleton(),
      ],
    );
  }
}
