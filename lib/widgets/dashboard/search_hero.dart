import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'pressable_scale.dart';

/// Prominent "where are you sending your cargo?" search card fronting the
/// dashboard. The origin/destination/weight chips are shortcuts into the
/// role's real flow (post a shipment / browse loads) rather than a live
/// filtered search — there's no filtered-search endpoint on the backend
/// yet, so each chip opens the same screen where that exact field lives.
class SearchHero extends StatelessWidget {
  final bool isShipper;
  final VoidCallback onSearchTap;

  const SearchHero({super.key, required this.isShipper, required this.onSearchTap});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= AppBreakpoints.web;

        final chips = [
          _FilterChipButton(icon: Icons.trip_origin, label: l10n.availabilityOriginLabel, onTap: onSearchTap),
          _FilterChipButton(icon: Icons.location_on_outlined, label: l10n.destinationLabel, onTap: onSearchTap),
          _FilterChipButton(icon: Icons.scale_outlined, label: l10n.weightLabel, onTap: onSearchTap),
        ];

        final searchButton = SizedBox(
          height: 48,
          child: PressableScale(
            onTap: onSearchTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                boxShadow: AppShadows.glow(AppColors.primaryBlue),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.search, color: Colors.white, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    l10n.searchButton,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        );

        return Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 6)),
              BoxShadow(
                color: AppColors.primaryBlue.withValues(alpha: 0.10),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.searchHeroTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              if (isWide)
                Row(
                  children: [
                    for (final chip in chips) ...[Expanded(child: chip), const SizedBox(width: AppSpacing.sm)],
                    searchButton,
                  ],
                )
              else
                Column(
                  children: [
                    for (final chip in chips) ...[chip, const SizedBox(height: AppSpacing.sm)],
                    SizedBox(width: double.infinity, child: searchButton),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChipButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _FilterChipButton({required this.icon, required this.label, required this.onTap});

  @override
  State<_FilterChipButton> createState() => _FilterChipButtonState();
}

class _FilterChipButtonState extends State<_FilterChipButton> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color base = isDark ? AppColors.slateLight : AppColors.offWhite;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          decoration: BoxDecoration(
            color: _hovering ? AppColors.primaryBlue.withValues(alpha: 0.08) : base,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: _hovering ? AppColors.primaryBlue.withValues(alpha: 0.4) : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 18, color: AppColors.primaryBlue),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  widget.label,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
