/// Nagraph – Animated FAB
///
/// The primary call-to-action: a floating "+" button that pulses gently
/// to invite memory capture. Uses flutter_animate for the subtle glow ring.
///
/// Why a FAB instead of a nav item:
///   The capture action should feel effortless and always accessible.
///   A large, centered FAB matches the product principle of "capture in < 30s".
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme.dart';

class AnimatedFAB extends StatelessWidget {
  final VoidCallback onPressed;

  const AnimatedFAB({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            colors: [Color(0xFFFFD080), NagraphTheme.accent],
          ),
          boxShadow: [
            BoxShadow(
              color: NagraphTheme.accent.withValues(alpha: 0.45),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.black, size: 30),
      )
          .animate(onPlay: (c) => c.repeat())
          .shimmer(
            duration: 2800.ms,
            color: Colors.white.withValues(alpha: 0.15),
          )
          .then()
          .scale(
            begin: const Offset(1, 1),
            end: const Offset(1.04, 1.04),
            duration: 1400.ms,
            curve: Curves.easeInOut,
          )
          .then()
          .scale(
            begin: const Offset(1.04, 1.04),
            end: const Offset(1, 1),
            duration: 1400.ms,
            curve: Curves.easeInOut,
          ),
    );
  }
}
