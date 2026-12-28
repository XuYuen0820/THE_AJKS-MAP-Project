// Path: lib/core/widgets/responsive_layout.dart
import 'package:flutter/material.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget portrait;
  final Widget? landscape;
  final double tabletBreakpoint;

  const ResponsiveLayout({
    super.key,
    required this.portrait,
    this.landscape,
    this.tabletBreakpoint = 600,
  });

  /// Helper to check if current context should use landscape split mode.
  static bool isLandscapeTablet(
    BuildContext context, {
    double breakpoint = 600,
  }) {
    final media = MediaQuery.of(context);
    return media.orientation == Orientation.landscape &&
        media.size.width >= breakpoint;
  }

  @override
  Widget build(BuildContext context) {
    // Default is portrait
    if (landscape != null &&
        isLandscapeTablet(context, breakpoint: tabletBreakpoint)) {
      return landscape!;
    }
    return portrait;
  }
}
