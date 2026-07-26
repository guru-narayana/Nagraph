/// Nagraph – App Router
///
/// GoRouter configuration for all app routes.
/// Named routes prevent string typos across the codebase.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'home/home_screen.dart';
import 'memory_detail/memory_detail_page.dart';
import 'memory_detail/memory_debug_page.dart';
import 'library/library_screen.dart';
import 'account/account_screen.dart';
import 'settings/provider_settings_page.dart';
import 'capture/capture_modal.dart';
import 'shell/app_shell.dart';

/// Named route constants – use these instead of raw strings.
class AppRoutes {
  static const home     = '/';
  static const capture  = '/capture';
  static const memory   = '/memory/:id';
  static const memoryDebug = 'debug';
  static const library  = '/library';
  static const account  = '/account';
  static const settings = '/account/settings';

  static String memoryPath(String id) => '/memory/$id';
  static String memoryDebugPath(String id) => '/memory/$id/debug';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.home,
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: AppRoutes.library,
          name: 'library',
          builder: (context, state) => const LibraryScreen(),
        ),
        GoRoute(
          path: AppRoutes.account,
          name: 'account',
          builder: (context, state) => const AccountScreen(),
          routes: [
            GoRoute(
              path: 'settings',
              name: 'settings',
              builder: (context, state) => const ProviderSettingsPage(),
            ),
          ],
        ),
      ],
    ),
    // Full-screen routes (no bottom nav shell)
    GoRoute(
      path: AppRoutes.capture,
      name: 'capture',
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const CaptureModal(),
        transitionsBuilder: (ctx, anim, _, child) => SlideTransition(
          position: Tween(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.memory,
      name: 'memory',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id']!;
        return CustomTransitionPage(
          child: MemoryDetailPage(memoryId: id),
          transitionsBuilder: (ctx, anim, _, child) => FadeTransition(
            opacity: anim,
            child: child,
          ),
        );
      },
      routes: [
        GoRoute(
          path: AppRoutes.memoryDebug,
          name: 'memoryDebug',
          pageBuilder: (context, state) {
            final id = state.pathParameters['id']!;
            return CustomTransitionPage(
              child: MemoryDebugPage(memoryId: id),
              transitionsBuilder: (ctx, anim, _, child) => FadeTransition(
                opacity: anim,
                child: child,
              ),
            );
          },
        ),
      ],
    ),
  ],
);
