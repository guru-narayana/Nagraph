/// Nagraph – Library Screen
///
/// A photo grid where every photo is permanently linked to its memory.
/// Opening a photo routes directly to the full memory detail page.
///
/// Why not a standard photo gallery:
///   In Nagraph, photos are not standalone objects. They are proof of a moment.
///   Every photo belongs to exactly one memory — so viewing a photo always
///   surfaces its full context.
library;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../theme.dart';
import '../app_router.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memoriesAsync = ref.watch(memoriesProvider);

    return Scaffold(
      backgroundColor: NagraphTheme.background,
      body: memoriesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
              strokeWidth: 2, color: NagraphTheme.accent),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (memories) {
          final withPhotos =
              memories.where((m) => m.photoPath != null).toList();

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 16,
                  left: 20, right: 20, bottom: 8,
                ),
                sliver: SliverToBoxAdapter(
                  child: Text('Library',
                      style: Theme.of(context).textTheme.displayMedium)
                      .animate()
                      .fadeIn(duration: 600.ms),
                ),
              ),

              if (withPhotos.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.photo_library_outlined,
                            size: 48, color: NagraphTheme.textMuted),
                        const SizedBox(height: 16),
                        Text('No photos yet',
                            style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 8),
                        Text(
                          'Add a photo when capturing a memory.',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ).animate().fadeIn(duration: 600.ms),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final memory = withPhotos[index];
                        return GestureDetector(
                          onTap: () =>
                              context.push(AppRoutes.memoryPath(memory.id)),
                          child: Hero(
                            tag: 'photo_${memory.id}',
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: NagraphTheme.surface,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.file(
                                File(memory.photoPath!),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        )
                            .animate()
                            .fadeIn(
                              delay: Duration(
                                  milliseconds: 40 * (index % 12)),
                              duration: 400.ms,
                            )
                            .scale(
                              begin: const Offset(0.85, 0.85),
                              duration: 400.ms,
                              curve: Curves.easeOut,
                            );
                      },
                      childCount: withPhotos.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
