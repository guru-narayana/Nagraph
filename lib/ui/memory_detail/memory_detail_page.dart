/// Nagraph – Memory Detail Page
///
/// Immersive full-screen view of a single memory.
/// Opening a memory should feel like "stepping back into that moment."
///
/// Displays:
///   - Hero photo (full-width, with parallax fade)
///   - Original raw text
///   - AI summary
///   - Metadata chips: people, places, activities, topics, emotion
///   - Importance line
library;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:go_router/go_router.dart';
import '../../core/providers.dart';
import '../theme.dart';
import '../app_router.dart';
import '../shared/frosted_glass.dart';

class MemoryDetailPage extends ConsumerWidget {
  final String memoryId;
  const MemoryDetailPage({super.key, required this.memoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memoryAsync = ref.watch(singleMemoryProvider(memoryId));

    return Scaffold(
      backgroundColor: NagraphTheme.background,
      body: memoryAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
              strokeWidth: 2, color: NagraphTheme.accent),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (memory) {
          if (memory == null) {
            return const Center(child: Text('Memory not found'));
          }

          final hasPhoto = memory.photoPath != null;
          final meta = memory.metadata;
          final date = DateFormat('EEEE, MMMM d · h:mm a')
              .format(DateTime.fromMillisecondsSinceEpoch(memory.createdAt));

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Hero photo app bar
              SliverAppBar(
                expandedHeight: hasPhoto ? 300 : 120,
                pinned: true,
                stretch: true,
                backgroundColor: NagraphTheme.background,
                leading: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 18),
                  ),
                ),
                actions: [
                  Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.bug_report_rounded, color: Colors.white, size: 18),
                      onPressed: () {
                        context.push(AppRoutes.memoryDebugPath(memoryId));
                      },
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [
                    StretchMode.zoomBackground,
                    StretchMode.blurBackground,
                  ],
                  background: hasPhoto
                      ? Image.file(File(memory.photoPath!), fit: BoxFit.cover)
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                NagraphTheme.emotionColor(meta?.emotion)
                                    .withValues(alpha: 0.3),
                                NagraphTheme.background,
                              ],
                            ),
                          ),
                        ),
                ),
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Date
                    Text(date, style: Theme.of(context).textTheme.bodyMedium)
                        .animate()
                        .fadeIn(duration: 400.ms),

                    const SizedBox(height: 16),

                    // AI Summary (if available)
                    if (meta?.summary.isNotEmpty == true) ...[
                      FrostedGlass(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.auto_awesome_rounded,
                                color: NagraphTheme.accent, size: 16),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                meta!.summary,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                  color: NagraphTheme.textPrimary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 100.ms, duration: 500.ms)
                          .slideY(begin: 0.1),
                      const SizedBox(height: 20),
                    ],

                    // Original text
                    Text(
                      memory.rawText,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ).animate().fadeIn(delay: 200.ms, duration: 500.ms),

                    if (meta != null) ...[
                      const SizedBox(height: 28),
                      const Divider(color: NagraphTheme.divider),
                      const SizedBox(height: 20),

                      // Emotion
                      if (meta.emotion.isNotEmpty)
                        _MetaSection(
                          icon: Icons.mood_rounded,
                          label: 'Feeling',
                          children: [meta.emotion],
                          emotionColored: true,
                          emotion: meta.emotion,
                        ),

                      // Importance
                      if (meta.importance.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _MetaRow(
                          icon: Icons.star_border_rounded,
                          label: 'Why it matters',
                          value: meta.importance,
                        ),
                      ],

                      // People
                      if (meta.people.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _MetaSection(
                          icon: Icons.people_outline_rounded,
                          label: 'People',
                          children: meta.people,
                        ),
                      ],

                      // Places
                      if (meta.places.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _MetaSection(
                          icon: Icons.place_outlined,
                          label: 'Places',
                          children: meta.places,
                        ),
                      ],

                      // Activities
                      if (meta.activities.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _MetaSection(
                          icon: Icons.directions_run_rounded,
                          label: 'Activities',
                          children: meta.activities,
                        ),
                      ],

                      // Topics
                      if (meta.topics.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _MetaSection(
                          icon: Icons.label_outline_rounded,
                          label: 'Topics',
                          children: meta.topics,
                        ),
                      ],
                    ] else ...[
                      const SizedBox(height: 28),
                      FrostedGlass(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: NagraphTheme.accent),
                            ),
                            const SizedBox(width: 12),
                            Text('AI is processing this memory…',
                                style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MetaSection extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<String> children;
  final bool emotionColored;
  final String? emotion;

  const _MetaSection({
    required this.icon,
    required this.label,
    required this.children,
    this.emotionColored = false,
    this.emotion,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: NagraphTheme.textSecondary),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(
              letterSpacing: 0.5,
              fontWeight: FontWeight.w600,
            )),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6, runSpacing: 6,
          children: children.map((c) {
            final color = emotionColored
                ? NagraphTheme.emotionColor(emotion)
                : NagraphTheme.accent;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.25), width: 0.5),
              ),
              child: Text(c, style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: color,
              )),
            );
          }).toList(),
        ),
      ],
    ).animate().fadeIn(delay: 300.ms, duration: 400.ms);
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetaRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: NagraphTheme.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(
                letterSpacing: 0.5, fontWeight: FontWeight.w600,
              )),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: NagraphTheme.textPrimary,
              )),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 350.ms, duration: 400.ms);
  }
}
