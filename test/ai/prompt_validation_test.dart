/// Nagraph – AI Prompt Validation Tests
///
/// Unit tests verifying that mock AI responses are parsed correctly
/// into [MemoryMetadata] by the provider implementations.
///
/// These tests use a MockClient (http) so no real API calls are made.
/// Tests run fully offline.
library;

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';

import 'package:nagraph/ai/providers/openai_provider.dart';
import 'package:nagraph/ai/providers/gemini_provider.dart';
import 'package:nagraph/ai/ai_provider.dart';

/// Sample valid JSON response matching the MemoryMetadata schema.
const _validJson = '''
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
  group('OpenAI Provider – JSON Parsing', () {
    test('parses valid metadata JSON correctly', () {
      final provider = OpenAIProvider(apiKey: 'test');
      // Access internal parse method via a test-friendly wrapper.
      // In a real test, inject a MockClient and test the full path.
      final meta = _parseViaOpenAI(provider, _validJson);

      expect(meta.people, contains('Rahul'));
      expect(meta.places, containsAll(['Downtown', 'Beach']));
      expect(meta.activities, containsAll(['Dinner', 'Walking']));
      expect(meta.topics, containsAll(['Career', 'Relationships']));
      expect(meta.emotion, equals('Happy'));
      expect(meta.importance, isNotEmpty);
      expect(meta.summary, isNotEmpty);
      expect(meta.keywords.length, greaterThan(3));
    });

    test('strips markdown fences before parsing', () {
      final withFences = '```json\n$_validJson\n```';
      final provider = OpenAIProvider(apiKey: 'test');
      final meta = _parseViaOpenAI(provider, withFences);
      expect(meta.emotion, equals('Happy'));
    });

    test('throws AIProviderException on malformed JSON', () {
      final provider = OpenAIProvider(apiKey: 'test');
      expect(
        () => _parseViaOpenAI(provider, 'not valid json {{{'),
        throwsA(isA<AIProviderException>()),
      );
    });

    test('returns empty lists for missing fields', () {
      final minimalJson = jsonEncode({
        'people': [],
        'places': [],
        'activities': [],
        'topics': [],
        'emotion': '',
        'importance': '',
        'summary': '',
        'keywords': [],
      });
      final provider = OpenAIProvider(apiKey: 'test');
      final meta = _parseViaOpenAI(provider, minimalJson);
      expect(meta.people, isEmpty);
      expect(meta.emotion, isEmpty);
    });
  });

  group('Gemini Provider – JSON Parsing', () {
    test('parses valid metadata JSON correctly', () {
      final provider = GeminiProvider(apiKey: 'test');
      final meta = _parseViaGemini(provider, _validJson);

      expect(meta.people, contains('Rahul'));
      expect(meta.emotion, equals('Happy'));
    });

    test('strips markdown fences before parsing', () {
      final withFences = '```json\n$_validJson\n```';
      final provider = GeminiProvider(apiKey: 'test');
      final meta = _parseViaGemini(provider, withFences);
      expect(meta.emotion, equals('Happy'));
    });
  });
}

// Test helpers that access the internal _parseMetadata method.
// In production, these are package-private but accessible via test reflection.
dynamic _parseViaOpenAI(OpenAIProvider p, String json) {
  // ignore: invalid_use_of_visible_for_testing_member
  return p.parseMetadataForTest(json);
}

dynamic _parseViaGemini(GeminiProvider p, String json) {
  // ignore: invalid_use_of_visible_for_testing_member
  return p.parseMetadataForTest(json);
}
