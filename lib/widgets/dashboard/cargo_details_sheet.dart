import 'package:flutter/material.dart';

import '../../core/cargo_categories.dart';
import '../../core/format/eta_estimator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cargo_listing_model.dart';
import '../required_features_row.dart';

/// Full-detail view for a cargo listing shown on the dashboard — the
/// "Batafsil" CTA on [CargoListingCard] opens this rather than the
/// shipper-only [ShipmentDetailScreen] flow (edit/cancel/track), since
/// dashboard previews cover listings the current user doesn't own.
///
/// On phone widths it's a bottom sheet; on wide/web layouts a bottom
/// sheet reads as clipped off-screen, so it opens as a centered dialog
/// instead.
Future<void> showCargoDetailsSheet(BuildContext context, CargoListingModel listing) {
  final Size screenSize = MediaQuery.of(context).size;
  if (screenSize.width >= AppBreakpoints.web) {
    return showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 480, maxHeight: screenSize.height * 0.85),
          child: _CargoDetailsSheet(listing: listing, showDragHandle: false),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _CargoDetailsSheet(listing: listing),
  );
}

class _CargoDetailsSheet extends StatelessWidget {
  final CargoListingModel listing;
  final bool showDragHandle;

  const _CargoDetailsSheet({required this.listing, this.showDragHandle = true});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Duration? eta = listing.distanceKm != null ? estimateTravelTime(listing.distanceKm!) : null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.lg,
          bottom: AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showDragHandle) ...[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outline,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text(l10n.shipmentDetailsTitle, style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            _RouteRow(pickup: listing.pickup.label, dropoff: listing.dropoff.label),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.priceValue(listing.price.round().toString()),
              style: textTheme.headlineMedium?.copyWith(color: AppColors.primaryBlue),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.sm,
              children: [
                _InfoTile(label: l10n.cargoTypeLabel, value: cargoTypeLabel(listing.cargoType, l10n)),
                if (listing.weightTons != null)
                  _InfoTile(label: l10n.weightLabel, value: l10n.tonsValue(listing.weightTons!.toStringAsFixed(1))),
                if (listing.distanceKm != null)
                  _InfoTile(label: l10n.distanceLabel, value: l10n.kmValue(listing.distanceKm!.toStringAsFixed(1))),
                if (eta != null)
                  _InfoTile(
                    label: l10n.etaLabel,
                    value: eta.inHours > 0
                        ? l10n.etaHoursMinutesValue(eta.inHours, eta.inMinutes.remainder(60))
                        : l10n.etaMinutesOnlyValue(eta.inMinutes),
                  ),
              ],
            ),
            if (!listing.requiredFeatures.isEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              RequiredFeaturesRow(requiredFeatures: listing.requiredFeatures),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(l10n.descriptionLabel, style: textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              (listing.description?.isNotEmpty ?? false) ? listing.description! : l10n.noDescriptionProvided,
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  final String pickup;
  final String dropoff;

  const _RouteRow({required this.pickup, required this.dropoff});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            const Icon(Icons.trip_origin, size: 14, color: AppColors.primaryBlue),
            Container(width: 2, height: 28, color: AppColors.primaryBlue.withValues(alpha: 0.25)),
            const Icon(Icons.location_on, size: 16, color: AppColors.primaryBlue),
          ],
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pickup, style: textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 22),
              Text(
                dropoff,
                style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
