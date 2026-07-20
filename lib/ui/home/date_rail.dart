/// Nagraph – Date Rail
///
/// A thin vertical timeline rail fixed to the left edge of the screen.
/// Shows year, month, and day labels as the user scrolls through memories.
///
/// Why a date rail instead of a calendar:
///   The spec explicitly avoids a calendar view. The rail provides temporal
///   context without making the interface feel like a journal. It reads
///   like a scale — time is a dimension, not the primary organizing structure.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../theme.dart';

class DateRail extends ConsumerWidget {
  const DateRail({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memoriesAsync = ref.watch(memoriesProvider);

    return memoriesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (memories) {
        if (memories.isEmpty) return const SizedBox.shrink();

        // Collect unique date labels
        final labels = <_DateLabel>[];
        String? lastYear, lastMonth;

        for (final memory in memories) {
          final dt = DateTime.fromMillisecondsSinceEpoch(memory.createdAt);
          final year = dt.year.toString();
          final month = DateFormat('MMM').format(dt);
          final day = DateFormat('d').format(dt);

          if (year != lastYear) {
            labels.add(_DateLabel(year, isYear: true));
            lastYear = year;
            lastMonth = null;
          }
          if (month != lastMonth) {
            labels.add(_DateLabel(month, isMonth: true));
            lastMonth = month;
          }
          labels.add(_DateLabel(day));
        }

        return Container(
          width: 52,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 72,
            bottom: 100,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: labels.map((l) => _RailLabel(label: l)).toList(),
          ),
        );
      },
    );
  }
}

class _DateLabel {
  final String text;
  final bool isYear;
  final bool isMonth;
  const _DateLabel(this.text, {this.isYear = false, this.isMonth = false});
}

class _RailLabel extends StatelessWidget {
  final _DateLabel label;
  const _RailLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    if (label.isYear) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          label.text,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: NagraphTheme.accent,
            letterSpacing: 0.5,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (label.isMonth) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          label.text.toUpperCase(),
          style: const TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w600,
            color: NagraphTheme.textSecondary,
            letterSpacing: 0.8,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    // Day label + tick line
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            label.text,
            style: const TextStyle(
              fontSize: 9,
              color: NagraphTheme.textMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(width: 4),
          Container(width: 8, height: 0.5, color: NagraphTheme.divider),
        ],
      ),
    );
  }
}
