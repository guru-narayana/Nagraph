/// Nagraph – Memory Ribbon Item
///
/// A single node on the flowing ribbon timeline.
///
/// Each item contains:
///   - A circular/rounded photo hero (or an emotion-colored placeholder)
///   - AI-generated summary title
///   - Time label
///
/// Nodes alternate left/right to create the "weaving ribbon" effect
/// described in the product spec.
library;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../ai/models/memory.dart';
import '../theme.dart';
import '../shared/frosted_glass.dart';

class MemoryRibbonItem extends StatelessWidget {
  final Memory memory;
  final bool isLeft;
  final VoidCallback onTap;

  const MemoryRibbonItem({
    super.key,
    required this.memory,
    required this.isLeft,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left indent for date rail
          const SizedBox(width: 52),

          // Ribbon connector dot
          _RibbonConnector(emotion: memory.metadata?.emotion),

          // Flexible space that shifts the card left or right
          if (!isLeft) const Spacer(),

          // Memory card
          Flexible(
            flex: 5,
            child: _MemoryCard(memory: memory, onTap: onTap),
          ),

          if (isLeft) const Spacer(),

          const SizedBox(width: 16),
        ],
      ),
    );
  }
}

class _RibbonConnector extends StatelessWidget {
  final String? emotion;
  const _RibbonConnector({this.emotion});

  @override
  Widget build(BuildContext context) {
    final color = NagraphTheme.emotionColor(emotion);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 1),
          ],
        ),
      ),
    );
  }
}

class _MemoryCard extends StatefulWidget {
  final Memory memory;
  final VoidCallback onTap;
  const _MemoryCard({required this.memory, required this.onTap});

  @override
  State<_MemoryCard> createState() => _MemoryCardState();
}

class _MemoryCardState extends State<_MemoryCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final memory = widget.memory;
    final hasPhoto = memory.photoPath != null;
    final emotionColor = NagraphTheme.emotionColor(memory.metadata?.emotion);
    final time = DateFormat('h:mm a').format(
      DateTime.fromMillisecondsSinceEpoch(memory.createdAt),
    );

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: FrostedGlass(
          borderRadius: 18,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Photo or color block
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                child: hasPhoto
                    ? Image.file(
                        File(memory.photoPath!),
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        height: 80,
                        color: emotionColor.withValues(alpha: 0.15),
                        child: Center(
                          child: Icon(
                            _emotionIcon(memory.metadata?.emotion),
                            color: emotionColor,
                            size: 32,
                          ),
                        ),
                      ),
              ),

              // Text section
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary or raw text preview
                    Text(
                      memory.metadata?.summary.isNotEmpty == true
                          ? memory.metadata!.summary
                          : memory.rawText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),

                    Row(
                      children: [
                        // Emotion chip
                        if (memory.metadata?.emotion.isNotEmpty == true) ...[
                          _EmotionChip(emotion: memory.metadata!.emotion),
                          const SizedBox(width: 6),
                        ],
                        const Spacer(),
                        Text(
                          time,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _emotionIcon(String? emotion) {
    switch (emotion?.toLowerCase()) {
      case 'happy':    return Icons.sentiment_very_satisfied_outlined;
      case 'calm':     return Icons.self_improvement_outlined;
      case 'proud':    return Icons.emoji_events_outlined;
      case 'excited':  return Icons.celebration_outlined;
      case 'nostalgic': return Icons.favorite_border_rounded;
      case 'anxious':  return Icons.psychology_alt_outlined;
      default:         return Icons.auto_awesome_outlined;
    }
  }
}

class _EmotionChip extends StatelessWidget {
  final String emotion;
  const _EmotionChip({required this.emotion});

  @override
  Widget build(BuildContext context) {
    final color = NagraphTheme.emotionColor(emotion);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Text(
        emotion,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
