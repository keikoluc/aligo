import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// A titled group of form fields: a small icon, title and one-line hint,
/// then [child]. Deliberately not boxed in a card: sections are separated
/// by whitespace and a hairline rule, so the form reads as one calm sheet
/// rather than a stack of identical tiles.
class FormSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;
  final bool showRule;

  const FormSection({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
    this.showRule = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showRule) ...[
          Divider(height: 1, color: scheme.outline.withValues(alpha: 0.7)),
          const SizedBox(height: AppSpacing.xl),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                icon,
                size: 20,
                color: isDark ? AppColors.amber : AppColors.amberDark,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleMedium),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        child,
      ],
    );
  }
}

/// Lays [children] out two per row on wide screens and one per row on
/// phones, with consistent gaps — the field grid inside a section card.
class ResponsiveFieldGrid extends StatelessWidget {
  final List<Widget> children;
  final double breakpoint;

  const ResponsiveFieldGrid({
    super.key,
    required this.children,
    this.breakpoint = 520,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool twoUp = constraints.maxWidth >= breakpoint;
        if (!twoUp) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md + 4),
                children[i],
              ],
            ],
          );
        }
        final List<Widget> rows = [];
        for (int i = 0; i < children.length; i += 2) {
          if (i > 0) rows.add(const SizedBox(height: AppSpacing.md + 4));
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: children[i]),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: i + 1 < children.length
                      ? children[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
