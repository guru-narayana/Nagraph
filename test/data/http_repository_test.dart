/// Nagraph – HTTP Repository Tests (Flutter)
///
/// Unit tests verifying that [HttpMemoryRepository] correctly
/// serializes/deserializes requests and responses to/from the Python backend.
///
/// Uses a mock HTTP client so no real backend is required.
/// Tests run fully offline.
library;

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:nagraph/ai/models/memory.dart';
import 'package:nagraph/data/repositories/http_memory_repository.dart';

// ── Mock responses ────────────────────────────────────────────────────────────

final _sampleMemoryJson = {
  'id': 'test-uuid-1',
  'raw_text': 'Had dinner with Rahul.',
  'created_at': 1700000000000,
  'updated_at': null,
  'photo_path': null,
  'metadata': {
    'people': ['Rahul'],
    'places': ['Beach'],
    'activities': ['Dinner'],
    'topics': ['Relationships'],
    'emotion': 'Happy',
    'importance': 'Celebrated a promotion.',
    'summary': 'Great evening with Rahul.',
    'keywords': ['Rahul', 'dinner', 'beach'],
  },
};

final _sampleMemoryJsonNoMeta = {
  'id': 'test-uuid-2',
  'raw_text': 'Went hiking alone.',
  'created_at': 1700000001000,
  'updated_at': null,
  'photo_path': null,
  'metadata': null,
};

// ── Helpers ───────────────────────────────────────────────────────────────────

HttpMemoryRepository _repoWith(MockClient mockClient) =>
    HttpMemoryRepository(
      backendUrl: 'http://127.0.0.1:8000',
      client: mockClient,
    );

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  group('HttpMemoryRepository – getAllMemories', () {
    test('returns empty list from backend', () async {
      final client = MockClient((_) async =>
          http.Response('[]', 200));
      final repo = _repoWith(client);
      final memories = await repo.getAllMemories();
      expect(memories, isEmpty);
    });

    test('deserializes memories correctly', () async {
      final client = MockClient((_) async => http.Response(
          jsonEncode([_sampleMemoryJson, _sampleMemoryJsonNoMeta]), 200));
      final repo = _repoWith(client);
      final memories = await repo.getAllMemories();

      expect(memories.length, equals(2));

      // First memory — has metadata
      expect(memories[0].id, equals('test-uuid-1'));
      expect(memories[0].rawText, equals('Had dinner with Rahul.'));
      expect(memories[0].metadata, isNotNull);
      expect(memories[0].metadata!.emotion, equals('Happy'));
      expect(memories[0].metadata!.people, contains('Rahul'));

      // Second memory — no metadata yet (processing in background)
      expect(memories[1].id, equals('test-uuid-2'));
      expect(memories[1].metadata, isNull);
    });

    test('throws on non-200 response', () async {
      final client = MockClient((_) async =>
          http.Response('Internal Server Error', 500));
      final repo = _repoWith(client);
      expect(() => repo.getAllMemories(), throwsException);
    });
  });

  group('HttpMemoryRepository – getMemory', () {
    test('returns memory by ID', () async {
      final client = MockClient((_) async =>
          http.Response(jsonEncode(_sampleMemoryJson), 200));
      final repo = _repoWith(client);
      final memory = await repo.getMemory('test-uuid-1');
      expect(memory, isNotNull);
      expect(memory!.id, equals('test-uuid-1'));
    });

    test('returns null on 404', () async {
      final client = MockClient((_) async =>
          http.Response('{"detail": "Not found"}', 404));
      final repo = _repoWith(client);
      final memory = await repo.getMemory('nonexistent');
      expect(memory, isNull);
    });
  });

  group('HttpMemoryRepository – saveMemory', () {
    test('sends correct POST request', () async {
      http.Request? capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response(jsonEncode(_sampleMemoryJsonNoMeta), 201);
      });

      final repo = _repoWith(client);
      const memory = Memory(
        id: 'test-uuid-2',
        rawText: 'Went hiking alone.',
        createdAt: 1700000001000,
      );
      await repo.saveMemory(memory);

      expect(capturedRequest, isNotNull);
      expect(capturedRequest!.method, equals('POST'));
      expect(capturedRequest!.url.path, equals('/memories'));

      final body = jsonDecode(capturedRequest!.body) as Map<String, dynamic>;
      expect(body['id'], equals('test-uuid-2'));
      expect(body['raw_text'], equals('Went hiking alone.'));
      expect(body['created_at'], equals(1700000001000));
    });
  });

  group('HttpMemoryRepository – searchMemories', () {
    test('sends search query as URL parameter', () async {
      http.Request? capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response(jsonEncode([_sampleMemoryJson]), 200);
      });

      final repo = _repoWith(client);
      await repo.searchMemories('rahul');

      expect(capturedRequest!.url.queryParameters['q'], equals('rahul'));
    });

    test('returns matching memories', () async {
      final client = MockClient((_) async =>
          http.Response(jsonEncode([_sampleMemoryJson]), 200));
      final repo = _repoWith(client);
      final results = await repo.searchMemories('dinner');
      expect(results.length, equals(1));
      expect(results[0].rawText, contains('dinner'));
    });
  });

  group('HttpMemoryRepository – deleteMemory', () {
    test('sends DELETE request with correct ID', () async {
      http.Request? capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response('', 204);
      });

      final repo = _repoWith(client);
      await repo.deleteMemory('test-uuid-1');

      expect(capturedRequest!.method, equals('DELETE'));
      expect(capturedRequest!.url.path, contains('test-uuid-1'));
    });
  });
}
