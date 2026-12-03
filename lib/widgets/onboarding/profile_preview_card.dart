import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../aligo_logo.dart';

/// A live "Aligo ID" pass that fills in while the user types the profile
/// form — shows exactly what partners will see on their side, so the
/// form's fields read as purposeful rather than bureaucratic.
class ProfilePreviewCard extends StatelessWidget {
  final String name;
  final String phone;
  final String address;
  final String age;
  final bool isDriver;
  final String brandModel;
  final String color;
  final String plate;
  final String capacity;

  /// Slight tilt for the wide side panel; 0 inline on phones.
  final double tiltDegrees;

  const ProfilePreviewCard({
    super.key,
    required this.name,
    required this.phone,
    required this.address,
    required this.age,
    required this.isDriver,
    this.brandModel = '',
    this.color = '',
    this.plate = '',
    this.capacity = '',
    this.tiltDegrees = 0,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p.characters.first.toUpperCase());
    return letters.isEmpty ? '?' : letters.join();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final String vehicleLine = [
      brandModel.trim(),
      color.trim(),
      if (capacity.trim().isNotEmpty) l10n.tonsValue(capacity.trim()),
    ].where((s) => s.isNotEmpty).join(', ');

    final Widget card = Container(
      width: 400,
      decoration: BoxDecoration(
        color: isDark ? AppColors.slateLight : AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppColors.slateMist,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
            blurRadius: 48,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header band — brand + role, with the lanyard slot of a pass.
          Container(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.amber, Color(0xFFF97316)],
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.slate.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                        AppColors.slate,
                        BlendMode.srcIn,
                      ),
                      child: const AligoLogo(size: 78),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.slate,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isDriver
                                ? Icons.local_shipping_rounded
                                : Icons.inventory_2_rounded,
                            size: 13,
                            color: AppColors.amber,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isDriver ? l10n.driverFallback : l10n.shipperFallback,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.secondary.withValues(alpha: 0.15),
                        border: Border.all(
                          color: scheme.secondary.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        _initials,
                        style: textTheme.titleMedium?.copyWith(
                          color: isDark ? AppColors.amber : AppColors.amberDark,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.trim().isEmpty ? l10n.fullNameLabel : name.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge?.copyWith(
                              letterSpacing: -0.3,
                              color: name.trim().isEmpty
                                  ? scheme.onSurfaceVariant
                                  : scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: AppColors.amber,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.newMemberBadge,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _InfoRow(icon: Icons.phone_rounded, value: phone),
                _InfoRow(icon: Icons.location_on_rounded, value: address),
                _InfoRow(
                  icon: Icons.cake_rounded,
                  value: age.trim().isEmpty ? '' : l10n.ageYears(age.trim()),
                ),
                if (isDriver) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      UzPlate(text: plate),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          vehicleLine.isEmpty ? '—' : vehicleLine,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurface,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (tiltDegrees == 0) return card;
    return Transform.rotate(angle: tiltDegrees * math.pi / 180, child: card);
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String value;

  const _InfoRow({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool empty = value.trim().isEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: empty
                ? Container(
                    height: 8,
                    margin: const EdgeInsets.only(right: 120),
                    decoration: BoxDecoration(
                      color: scheme.outline.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  )
                : Text(
                    value.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// An Uzbek vehicle registration plate: region code in its own box on the
/// left, the main number, and the flag + "UZ" on the right. Accepts the
/// free-text plate as typed ("01 A 123 BC"); the leading two digits become
/// the region code when present.
class UzPlate extends StatelessWidget {
  final String text;
  final double height;

  const UzPlate({super.key, required this.text, this.height = 34});

  @override
  Widget build(BuildContext context) {
    final String raw = text.trim().toUpperCase();
    final Match? m = RegExp(r'^(\d{2})\s*(.*)$').firstMatch(raw);
    final String region = m?.group(1) ?? '01';
    final String rest = raw.isEmpty
        ? 'A 123 BC'
        : (m != null ? m.group(2)!.trim() : raw);
    final bool placeholder = raw.isEmpty;
    final Color ink = placeholder ? AppColors.slateAsh : AppColors.slate;
    final TextStyle numStyle = TextStyle(
      fontSize: height * 0.5,
      fontWeight: FontWeight.w800,
      color: ink,
      letterSpacing: 0.5,
      height: 1,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppColors.slate, width: 1.6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(region, style: numStyle),
          ),
          Container(width: 1.4, color: AppColors.slate),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: Text(rest, style: numStyle),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 14,
                  height: 9,
                  child: Column(
                    children: [
                      Expanded(child: Container(color: const Color(0xFF1EB5E9))),
                      Container(height: 0.6, color: const Color(0xFFCE1126)),
                      Expanded(child: Container(color: AppColors.white)),
                      Container(height: 0.6, color: const Color(0xFFCE1126)),
                      Expanded(child: Container(color: const Color(0xFF1EB53A))),
                    ],
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'UZ',
                  style: TextStyle(
                    fontSize: height * 0.24,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E5AA8),
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
