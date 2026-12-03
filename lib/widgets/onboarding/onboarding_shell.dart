import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../aligo_logo.dart';

/// The frame every onboarding screen (role select, profile form) sits in.
///
/// Top bar: back button, ALIGO wordmark, and — when [steps] is given — a
/// labeled step tracker (full labels on wide screens, a compact "3/3" pill
/// plus segmented bar on phones). Below it, the screen's [child] in a
/// readable-width column with an optional pinned [bottomAction].
///
/// On wide screens an optional [aside] gets its own panel on the left (a
/// faint map-grid backdrop with a soft amber glow) — the profile form puts
/// its live "how partners see you" card there.
class OnboardingShell extends StatelessWidget {
  final Widget child;
  final Widget? aside;
  final Widget? bottomAction;

  /// Funnel step names; null hides the tracker (e.g. editing a profile).
  final List<String>? steps;

  /// Zero-based index of the step this screen belongs to.
  final int currentStep;

  final double maxContentWidth;

  const OnboardingShell({
    super.key,
    required this.child,
    this.aside,
    this.bottomAction,
    this.steps,
    this.currentStep = 0,
    this.maxContentWidth = 640,
  });

  static const double asideBreakpoint = 1040;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double width = MediaQuery.sizeOf(context).width;
    final bool showAside = aside != null && width >= asideBreakpoint;
    final bool isWide = width >= AppBreakpoints.web;

    final Widget main = Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              vertical: isWide ? AppSpacing.xxl : AppSpacing.lg,
            ),
            child: _Centered(maxWidth: maxContentWidth, child: child),
          ),
        ),
        if (bottomAction != null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              border: Border(
                top: BorderSide(color: scheme.outline.withValues(alpha: 0.6)),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: _Centered(
                maxWidth: maxContentWidth,
                child: bottomAction!,
              ),
            ),
          ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(steps: steps, currentStep: currentStep),
            Divider(height: 1, color: scheme.outline.withValues(alpha: 0.6)),
            Expanded(
              child: showAside
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 5, child: _AsidePanel(child: aside!)),
                        Expanded(flex: 6, child: main),
                      ],
                    )
                  : main,
            ),
          ],
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  final double maxWidth;
  final Widget child;

  const _Centered({required this.maxWidth, required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth + AppSpacing.lg * 2),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: child,
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final List<String>? steps;
  final int currentStep;

  const _TopBar({required this.steps, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool canPop = Navigator.of(context).canPop();
    final double width = MediaQuery.sizeOf(context).width;
    final bool fullTracker = width >= 900;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: SizedBox(
        height: 68,
        child: Row(
          children: [
            if (canPop) ...[
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.arrow_back, size: 20),
                style: IconButton.styleFrom(
                  side: BorderSide(color: scheme.outline),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
            ],
            const AligoLogo(size: 96),
            const Spacer(),
            if (steps != null)
              fullTracker
                  ? _StepTracker(steps: steps!, current: currentStep)
                  : _CompactSteps(total: steps!.length, current: currentStep),
          ],
        ),
      ),
    );
  }
}

/// "✓ Basic info —— ✓ Verify email —— (3) Complete profile"
class _StepTracker extends StatelessWidget {
  final List<String> steps;
  final int current;

  const _StepTracker({required this.steps, required this.current});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < steps.length; i++) ...[
          if (i > 0)
            Container(
              width: 32,
              height: 1.5,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              color: i <= current ? scheme.secondary : scheme.outline,
            ),
          _StepDot(index: i, done: i < current, active: i == current),
          const SizedBox(width: AppSpacing.sm),
          Text(
            steps[i],
            style: textTheme.labelMedium?.copyWith(
              color: i == current
                  ? scheme.onSurface
                  : scheme.onSurfaceVariant,
              fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  final int index;
  final bool done;
  final bool active;

  const _StepDot({
    required this.index,
    required this.done,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done
            ? scheme.secondary.withValues(alpha: 0.16)
            : (active ? scheme.secondary : Colors.transparent),
        border: done || active
            ? null
            : Border.all(color: scheme.outline, width: 1.5),
      ),
      child: done
          ? Icon(Icons.check_rounded, size: 15, color: scheme.secondary)
          : Text(
              '${index + 1}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: active ? AppColors.slate : scheme.onSurfaceVariant,
                letterSpacing: 0,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

class _CompactSteps extends StatelessWidget {
  final int total;
  final int current;

  const _CompactSteps({required this.total, required this.current});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: i == current ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i <= current ? scheme.secondary : scheme.outline,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          ),
        ],
        const SizedBox(width: AppSpacing.sm),
        Text(
          '${current + 1}/$total',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Left panel on wide screens: a faint street-grid texture, an amber glow
/// behind the content, theme-aware so light sessions get a light panel.
class _AsidePanel extends StatelessWidget {
  final Widget child;

  const _AsidePanel({required this.child});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0C1425) : const Color(0xFFEEF2F7),
        border: Border(
          right: BorderSide(color: scheme.outline.withValues(alpha: 0.6)),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _MapGridPainter(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.045)
                  : AppColors.slate.withValues(alpha: 0.06),
            ),
          ),
          Center(
            child: Container(
              width: 520,
              height: 520,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.amber.withValues(alpha: isDark ? 0.14 : 0.18),
                    AppColors.amber.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// An irregular street-grid: a few long "avenues" at a slight angle over
/// a regular block grid, so it reads as a city map rather than graph paper.
class _MapGridPainter extends CustomPainter {
  final Color color;

  _MapGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint thin = Paint()
      ..color = color
      ..strokeWidth = 1;
    final Paint thick = Paint()
      ..color = color
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    const double block = 44;
    for (double x = 0; x < size.width; x += block) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), thin);
    }
    for (double y = 0; y < size.height; y += block) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), thin);
    }
    canvas.drawLine(
      Offset(-20, size.height * 0.78),
      Offset(size.width + 20, size.height * 0.52),
      thick,
    );
    canvas.drawLine(
      Offset(size.width * 0.28, -20),
      Offset(size.width * 0.42, size.height + 20),
      thick,
    );
    canvas.drawLine(
      Offset(-20, size.height * 0.18),
      Offset(size.width + 20, size.height * 0.30),
      thick..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter old) => old.color != color;
}
