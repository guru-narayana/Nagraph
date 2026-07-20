/// Nagraph – App Shell
///
/// The persistent scaffold wrapping the three main tabs (Memories, Library,
/// Account). The bottom nav is frosted-glass on a pure-black background,
/// keeping the interface minimal and unobtrusive.
///
/// The AnimatedFAB is centered in the bottom bar and always visible —
/// this is the primary capture call-to-action as specified in the product vision.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme.dart';
import '../shared/animated_fab.dart';
import '../app_router.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  int _locationToIndex(BuildContext context) {
    final loc = GoRouterState.of(context).uri.path;
    if (loc.startsWith('/library')) return 1;
    if (loc.startsWith('/account')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _locationToIndex(context);

    return Scaffold(
      backgroundColor: NagraphTheme.background,
      body: child,
      extendBody: true, // Let content flow under the nav bar
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: AnimatedFAB(
        onPressed: () => context.push(AppRoutes.capture),
      ).animate().fadeIn(duration: 600.ms).scale(
            begin: const Offset(0.6, 0.6),
            duration: 500.ms,
            curve: Curves.elasticOut,
          ),
      bottomNavigationBar: _NagraphBottomBar(currentIndex: currentIndex),
    );
  }
}

class _NagraphBottomBar extends StatelessWidget {
  final int currentIndex;
  const _NagraphBottomBar({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80 + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.85),
        border: const Border(
          top: BorderSide(color: NagraphTheme.border, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.grain_rounded,
            label: 'Memories',
            selected: currentIndex == 0,
            onTap: () => context.go(AppRoutes.home),
          ),
          // Centre gap for FAB
          const SizedBox(width: 60),
          _NavItem(
            icon: Icons.photo_library_outlined,
            label: 'Library',
            selected: currentIndex == 1,
            onTap: () => context.go(AppRoutes.library),
          ),
          _NavItem(
            icon: Icons.person_outline_rounded,
            label: 'Account',
            selected: currentIndex == 2,
            onTap: () => context.go(AppRoutes.account),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                icon,
                key: ValueKey(selected),
                color: selected ? NagraphTheme.accent : NagraphTheme.textMuted,
                size: 22,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? NagraphTheme.accent : NagraphTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
