import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../aligo_logo.dart';

/// The dark navy visual column shown next to the form on desktop/web
/// widths (see [AuthFormScaffold]) — small ALIGO branding up top, a
/// subtle dot-grid backdrop, and a [child] slot for screen-specific
/// content (a route-map visual on Login, a step tracker on Register).
/// Never shown on phone widths — narrow screens keep today's single
/// column, unchanged.
class AuthSidePanel extends StatelessWidget {
  final Widget child;
  final String? tagline;

  const AuthSidePanel({super.key, required this.child, this.tagline});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      color: AppColors.slate,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: CustomPaint(
        painter: _DotGridPainter(),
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
                  color: AppColors.slateAsh,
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
  static const double _spacing = 28;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint dot = Paint()
      ..color = AppColors.slateLighter.withValues(alpha: 0.5);
    for (double y = 0; y < size.height; y += _spacing) {
      for (double x = 0; x < size.width; x += _spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
