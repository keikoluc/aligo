import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The responsive shell every auth screen (Login, Register, Forgot
/// password, code entry, new password, email verification) is wrapped
/// in. Below [AppBreakpoints.web] it's today's unchanged mobile layout —
/// a scrollable, full-width form. At or above it, a two-column desktop
/// layout appears: a dark [sidePanel] on the left, the form constrained
/// to [formMaxWidth] and centered on the right — so the form no longer
/// stretches edge-to-edge on a wide window.
///
/// Purely a shell swap: screens hand in their existing `Form`/field/
/// button tree unchanged as [formContent] — no controller, validator,
/// API, or navigation logic lives here.
class AuthFormScaffold extends StatelessWidget {
  final Widget formContent;
  final Widget? sidePanel;
  final double formMaxWidth;
  final bool showBackButton;
  final String? title;

  const AuthFormScaffold({
    super.key,
    required this.formContent,
    this.sidePanel,
    this.formMaxWidth = 460,
    this.showBackButton = false,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: (showBackButton || title != null)
          ? AppBar(title: title != null ? Text(title!) : null)
          : null,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isWide =
                constraints.maxWidth >= AppBreakpoints.web && sidePanel != null;
            final Widget form = SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(child: formContent),
              ),
            );

            if (!isWide) return form;

            return Row(
              children: [
                Expanded(child: sidePanel!),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: formMaxWidth),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xl,
                        ),
                        child: formContent,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
