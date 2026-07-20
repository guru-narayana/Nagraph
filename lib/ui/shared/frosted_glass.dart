/// Nagraph – Frosted Glass Widget
///
/// Reusable frosted-glass container using BackdropFilter.
/// Used throughout the UI for cards, bottom sheets, and overlays
/// to create a premium depth effect on dark backgrounds.
library;

import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme.dart';

class FrostedGlass extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;
  final Color? color;
  final Border? border;
  final EdgeInsetsGeometry? padding;

  const FrostedGlass({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.blur = 12,
    this.color,
    this.border,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color ?? NagraphTheme.surfaceGlass,
            borderRadius: BorderRadius.circular(borderRadius),
            border: border ??
                Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 0.5,
                ),
          ),
          child: child,
        ),
      ),
    );
  }
}
