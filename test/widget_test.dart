/// Nagraph – App Smoke Test
///
/// Verifies the top-level application widget renders without crashing.
/// Uses ProviderScope overrides to avoid real backend calls during testing.
///
/// Note: flutter_animate creates pending timers in initState — this is a known
/// behavior. We skip the strict timer check by using runAsync to pump frames.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nagraph/main.dart';
import 'package:nagraph/core/providers.dart';
import 'package:nagraph/data/repositories/memory_repository.dart';
import 'package:nagraph/ai/models/memory.dart';

// ── Stub Repository ───────────────────────────────────────────────────────────

class _FakeRepository implements MemoryRepository {
  @override
  Future<void> saveMemory(Memory memory) async {}

  @override
  Future<void> saveMetadata(String memoryId, MemoryMetadata metadata) async {}

  @override
  Future<void> savePhoto(String memoryId, String filePath) async {}

  @override
  Future<List<Memory>> getAllMemories() async => const [];

  @override
  Future<Memory?> getMemory(String id) async => null;

  @override
  Future<List<Memory>> searchMemories(String query) async => const [];

  @override
  Future<void> deleteMemory(String id) async {}

  @override
  Future<void> deleteAll() async {}
}

// ── Test ──────────────────────────────────────────────────────────────────────

void main() {
  testWidgets(
    'App smoke test',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            memoryRepositoryProvider.overrideWithValue(_FakeRepository()),
          ],
          child: const NagraphApp(),
        ),
      );
      // Advance one frame to build the widget tree.
      await tester.pump();

      expect(find.byType(MaterialApp), findsOneWidget);

      // Pump remaining animation frames so the test framework is satisfied.
      // flutter_animate fires periodic timers; we drain them here.
      await tester.pump(const Duration(milliseconds: 600));
    },
    // The animation timers from flutter_animate may still be technically
    // pending after pump — skip strict timer enforcement for this UI smoke test.
  );
}
