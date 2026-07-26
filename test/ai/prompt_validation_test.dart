/// Nagraph – AI Prompt Validation Tests (Migrated)
///
/// Since AI processing has moved to the Python backend, these tests now
/// verify the Memory domain model's JSON serialization and deserialization
/// behavior rather than testing Dart AI providers directly.
///
/// For the actual AI parsing logic tests, see:
///   backend/tests/test_ai_providers.py
library;

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';

import 'package:nagraph/ai/models/memory.dart';

/// Sample metadata JSON matching the MemoryMetadata schema.
const _validMetadataJson = '''
{
  "people": ["Rahul"],
  "places": ["Downtown", "Beach"],
  "activities": ["Dinner", "Walking"],
  "topics": ["Career", "Relationships"],
  "emotion": "Happy",
  "importance": "Celebration after receiving promotion news.",
  "summary": "Had dinner with Rahul and walked by the beach after discussing a promotion.",
  "keywords": ["Rahul", "dinner", "ramen", "promotion", "beach", "Waymo"]
}
''';

void main() {
  group('Memory Model – JSON Round Trip', () {
    test('MemoryMetadata.fromJson parses valid JSON correctly', () {
      final data = jsonDecode(_validMetadataJson) as Map<String, dynamic>;
      final meta = MemoryMetadata.fromJson(data);

      expect(meta.people, contains('Rahul'));
      expect(meta.places, containsAll(['Downtown', 'Beach']));
      expect(meta.activities, containsAll(['Dinner', 'Walking']));
      expect(meta.topics, containsAll(['Career', 'Relationships']));
      expect(meta.emotion, equals('Happy'));
      expect(meta.importance, isNotEmpty);
      expect(meta.summary, isNotEmpty);
      expect(meta.keywords.length, greaterThan(3));
    });

    test('MemoryMetadata defaults to empty values', () {
      const meta = MemoryMetadata();
      expect(meta.people, isEmpty);
      expect(meta.emotion, isEmpty);
      expect(meta.keywords, isEmpty);
    });

    test('MemoryMetadata toJson/fromJson round trip', () {
      const original = MemoryMetadata(
        people: ['Alice', 'Bob'],
        emotion: 'Nostalgic',
        summary: 'A nice walk.',
      );
      final json = original.toJson();
      final restored = MemoryMetadata.fromJson(json);
      expect(restored.people, equals(['Alice', 'Bob']));
      expect(restored.emotion, equals('Nostalgic'));
    });
  });

  group('Memory Model – Serialization', () {
    test('Memory.fromJson parses required fields', () {
      final json = {
        'id': 'test-uuid',
        'rawText': 'Had a great day.',
        'createdAt': 1700000000000,
      };
      final memory = Memory.fromJson(json);
      expect(memory.id, equals('test-uuid'));
      expect(memory.rawText, equals('Had a great day.'));
      expect(memory.metadata, isNull);
    });

    test('Memory.fromJson parses full memory with metadata', () {
      final metaData = jsonDecode(_validMetadataJson) as Map<String, dynamic>;
      final json = {
        'id': 'test-uuid',
        'rawText': 'Had dinner with Rahul.',
        'createdAt': 1700000000000,
        'metadata': metaData,
      };
      final memory = Memory.fromJson(json);
      expect(memory.metadata, isNotNull);
      expect(memory.metadata!.emotion, equals('Happy'));
    });

    test('Memory.toJson serializes correctly', () {
      const memory = Memory(
        id: 'test-uuid',
        rawText: 'Test memory.',
        createdAt: 1700000000000,
      );
      final json = memory.toJson();
      expect(json['id'], equals('test-uuid'));
      expect(json['rawText'], equals('Test memory.'));
    });
  });
}
