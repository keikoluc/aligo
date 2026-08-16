import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../aligo_logo.dart';

/// The visual column shown next to the form on desktop/web widths (see
/// [AuthFormScaffold]) — small ALIGO branding up top, a subtle dot-grid
/// backdrop, and a [child] slot for screen-specific content (a route-map
/// visual on Login, a step tracker on Register). Never shown on phone
/// widths — narrow screens keep today's single column, unchanged.
///
/// Uses the *active* theme's own background/text colors (not a hardcoded
/// dark navy) so it never clashes with the rest of the app — a light-mode
/// session gets a light panel, a dark-mode session gets a dark one, same
/// as every other screen. A thin border on the shared edge keeps the two
/// columns visually separated now that they can share a background color.
class AuthSidePanel extends StatelessWidget {
  final Widget child;
  final String? tagline;

  const AuthSidePanel({super.key, required this.child, this.tagline});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(right: BorderSide(color: scheme.outline)),
      ),
      child: CustomPaint(
        painter: _DotGridPainter(dotColor: scheme.outline),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AligoLogo(size: 140),
            const Spacer(),
            Center(child: child),
            const Spacer(),
            if (tagline != null)
              Text(
                tagline!,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A faint, evenly-spaced dot grid — the "subtle technology backdrop"
/// texture behind the panel's map/step-tracker content. Static (painted
/// once), no animation, per the brief's "subtle micro-interactions only."
class _DotGridPainter extends CustomPainter {
  final Color dotColor;

  _DotGridPainter({required this.dotColor});

  static const double _spacing = 28;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint dot = Paint()..color = dotColor.withValues(alpha: 0.7);
    for (double y = 0; y < size.height; y += _spacing) {
      for (double x = 0; x < size.width; x += _spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor;
}
