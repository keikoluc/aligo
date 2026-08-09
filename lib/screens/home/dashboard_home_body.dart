import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/cargo_api.dart';
import '../../core/network/dashboard_api.dart';
import '../../core/network/notifications_api.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cargo_listing_model.dart';
import '../../models/dashboard_model.dart';
import '../../models/user_model.dart';
import '../../widgets/dashboard/availability_toggle_card.dart';
import '../../widgets/dashboard/cargo_listing_card.dart';
import '../../widgets/dashboard/dashboard_empty_state.dart';
import '../../widgets/dashboard/dashboard_skeletons.dart';
import '../../widgets/dashboard/dispatch_status_card.dart';
import '../../widgets/dashboard/fade_slide_in.dart';
import '../../widgets/dashboard/hero_section.dart';
import '../../widgets/dashboard/market_overview_card.dart';
import '../../widgets/dashboard/monthly_stats_card.dart';
import '../../widgets/dashboard/nearby_driver_card.dart';
import '../../widgets/dashboard/notification_preview_tile.dart';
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
                child: DispatchStatusCard(
                  token: widget.token,
                  isShipper: _isShipper,
                  onBrowseManually: widget.onSearchTap,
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
                  // The market-wide average across what's actually active
                  // right now — not data.home.priceAnalytics, which is one
                  // specific route's average and would misrepresent the
                  // whole market whenever that route only has a listing
                  // or two.
                  avgPrice: _averagePrice([...data.home.nearbyCargo, ...data.home.urgentCargo]),
                  topRoute: data.home.trendingRoutes.isNotEmpty ? data.home.trendingRoutes.first : null,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FadeSlideIn(
                index: nextIndex(),
                child: MonthlyStatsCard(stats: data.home.monthlyStats, isShipper: _isShipper),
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
                          // Urgent cards run price + route + weight/distance/eta
                          // + a countdown chip + the "Batafsil" button — 170 was
                          // sized for an earlier, shorter version of this card
                          // and had started clipping the button off the bottom.
                          // Measured (see cargo_listing_card_overflow_test.dart):
                          // a long-haul listing needs ~360; 370 leaves a margin.
                          height: 370,
                          children: [
                            for (final c in data.home.urgentCargo)
                              CargoListingCard(
                                listing: c,
                                urgent: true,
                                token: widget.token,
                                canAccept: true,
                                onAccepted: _refresh,
                              ),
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
                        // See the urgentCargo _HorizontalList above — same
                        // clipped-button issue, non-urgent cards just don't
                        // have the extra countdown-chip row so need a bit less.
                        // Measured (see cargo_listing_card_overflow_test.dart):
                        // a long-haul listing needs ~260; 270 leaves a margin.
                        height: 270,
                        children: [
                          for (final c in data.home.nearbyCargo)
                            CargoListingCard(
                              listing: c,
                              token: widget.token,
                              canAccept: !_isShipper,
                              onAccepted: _refresh,
                            ),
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

  double? _averagePrice(List<CargoListingModel> listings) {
    if (listings.isEmpty) return null;
    final double total = listings.fold(0, (sum, l) => sum + l.price);
    return total / listings.length;
  }
}

class _HomeData {
  final DashboardHomeModel home;
  final List<CargoListingModel> myRoute;
  final NotificationModel? latestNotification;

  const _HomeData({required this.home, required this.myRoute, this.latestNotification});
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

/// Horizontal scroller on phone widths; on wide/desktop layouts the cards
/// wrap into a dense multi-column grid instead, since a desktop dashboard
/// has the width to show several cards at once without scrolling.
class _HorizontalList extends StatelessWidget {
  final double height;
  final List<Widget> children;

  const _HorizontalList({required this.height, required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= AppBreakpoints.web;
        if (isWide) {
          return Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: children,
          );
        }
        return SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: children.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) => children[index],
          ),
        );
      },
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
