/// Nagraph – Home Screen
///
/// The heart of the application: a flowing organic ribbon timeline.
///
/// Why this layout:
///   The product vision explicitly rejects a chronological list or calendar.
///   Instead, memories appear as nodes on a weaving ribbon — evoking the
///   feeling of "exploring your life" rather than reading a journal.
///
/// Layout:
///   - Left edge: fixed date rail (year → month → day labels)
///   - Center/right: memory bubbles offset left/right alternately on the ribbon
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';
import '../app_router.dart';
import '../../core/providers.dart';
import 'memory_ribbon_item.dart';
import 'date_rail.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memoriesAsync = ref.watch(memoriesProvider);

    return Scaffold(
      backgroundColor: NagraphTheme.background,
      body: memoriesAsync.when(
        loading: () => const _LoadingRibbon(),
        error: (e, _) => Center(
          child: Text('Could not load memories', style: Theme.of(context).textTheme.bodyMedium),
        ),
        data: (memories) {
          if (memories.isEmpty) return const _EmptyState();

          return Stack(
            children: [
              // Fixed date rail on the left
              const Positioned(
                top: 0, bottom: 0, left: 0,
                width: 52,
                child: DateRail(),
              ),

              // Scrollable ribbon
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Top safe area spacing
                  SliverToBoxAdapter(
                    child: SizedBox(height: MediaQuery.of(context).padding.top + 16),
                  ),

                  // Title
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 64, right: 20, bottom: 8),
                      child: Text(
                        'Memories',
                        style: Theme.of(context).textTheme.displayMedium,
                      ).animate().fadeIn(duration: 600.ms),
                    ),
                  ),

                  // Memory nodes
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final memory = memories[index];
                        final isLeft = index.isEven; // Alternate ribbon sides

                        return MemoryRibbonItem(
                          memory: memory,
                          isLeft: isLeft,
                          onTap: () => context.push(AppRoutes.memoryPath(memory.id)),
                        ).animate().fadeIn(
                          delay: Duration(milliseconds: 60 * (index % 8)),
                          duration: 500.ms,
                        ).slideY(
                          begin: 0.15,
                          duration: 500.ms,
                          curve: Curves.easeOut,
                        );
                      },
                      childCount: memories.length,
                    ),
                  ),

                  // Bottom padding for nav bar
                  const SliverToBoxAdapter(child: SizedBox(height: 120)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LoadingRibbon extends StatelessWidget {
  const _LoadingRibbon();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28, height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: NagraphTheme.accent,
            ),
          ),
          const SizedBox(height: 16),
          Text('Loading memories…',
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome_rounded,
              size: 48, color: NagraphTheme.accent),
          const SizedBox(height: 20),
          Text('Your memories live here',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to capture your first moment.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      )
          .animate()
          .fadeIn(duration: 800.ms)
          .scale(begin: const Offset(0.9, 0.9), duration: 600.ms, curve: Curves.easeOut),
    );
  }
}
