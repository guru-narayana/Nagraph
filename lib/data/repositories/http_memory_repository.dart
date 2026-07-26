/// Nagraph – HTTP Memory Repository
///
/// Concrete implementation of [MemoryRepository] backed by the Python
/// FastAPI backend over HTTP. Replaces [DriftMemoryRepository] in the
/// new client-server architecture.
///
/// All methods mirror the [MemoryRepository] interface exactly.
/// The UI and AI layers depend ONLY on the interface — never on HTTP directly.
///
/// Backend URL: defaults to http://127.0.0.1:8000.
/// Override via the [backendUrl] constructor parameter for Android emulators
/// (use http://10.0.2.2:8000) or remote hosts.
///
/// Privacy: raw user text is sent to the Python backend over localhost only.
/// No data is transmitted beyond the local network by this class.
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../ai/models/memory.dart';
import 'memory_repository.dart';

class HttpMemoryRepository implements MemoryRepository {
  final String backendUrl;
  final http.Client _client;

  HttpMemoryRepository({
    this.backendUrl = 'http://127.0.0.1:8000',
    http.Client? client,
  }) : _client = client ?? http.Client();

  // ── Helpers ───────────────────────────────────────────────────────────────

  Uri _uri(String path, {Map<String, String>? queryParameters}) =>
      Uri.parse('$backendUrl$path').replace(queryParameters: queryParameters);

  Map<String, String> get _headers => {'Content-Type': 'application/json'};

  /// Throw a descriptive exception if the response is not a success status.
  void _checkResponse(http.Response response, String operation) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Nagraph backend error during $operation: '
        'HTTP ${response.statusCode} – ${response.body}',
      );
    }
  }

  /// Convert snake_case backend response fields to the camelCase expected
  /// by the freezed Memory.fromJson() generated code.
  Memory _decodeMemory(Map<String, dynamic> json) {
    final normalized = <String, dynamic>{
      'id': json['id'],
      'rawText': json['raw_text'],
      'createdAt': json['created_at'],
      'updatedAt': json['updated_at'],
      'photoPath': json['photo_path'],
      'metadata': json['metadata'],
    };
    return Memory.fromJson(normalized);
  }

  List<Memory> _decodeMemories(String body) {
    final list = jsonDecode(body) as List<dynamic>;
    return list.map((e) => _decodeMemory(e as Map<String, dynamic>)).toList();
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  @override
  Future<void> saveMemory(Memory memory) async {
    final body = jsonEncode({
      'id': memory.id,
      'raw_text': memory.rawText,
      'created_at': memory.createdAt,
      if (memory.updatedAt != null) 'updated_at': memory.updatedAt,
      if (memory.photoPath != null) 'photo_path': memory.photoPath,
    });

    final response = await _client.post(
      _uri('/memories'),
      headers: _headers,
      body: body,
    );
    _checkResponse(response, 'saveMemory');
  }

  @override
  Future<void> saveMetadata(String memoryId, MemoryMetadata metadata) async {
    final body = jsonEncode({
      'metadata': {
        'people': metadata.people,
        'places': metadata.places,
        'activities': metadata.activities,
        'topics': metadata.topics,
        'emotion': metadata.emotion,
        'importance': metadata.importance,
        'summary': metadata.summary,
        'keywords': metadata.keywords,
      },
    });

    final response = await _client.put(
      _uri('/memories/$memoryId/metadata'),
      headers: _headers,
      body: body,
    );
    _checkResponse(response, 'saveMetadata');
  }

  @override
  Future<void> savePhoto(String memoryId, String filePath) async {
    final body = jsonEncode({'file_path': filePath});
    final response = await _client.post(
      _uri('/memories/$memoryId/photo'),
      headers: _headers,
      body: body,
    );
    _checkResponse(response, 'savePhoto');
  }

  // ── Read ──────────────────────────────────────────────────────────────────

  @override
  Future<List<Memory>> getAllMemories() async {
    final response = await _client.get(_uri('/memories'));
    _checkResponse(response, 'getAllMemories');
    return _decodeMemories(response.body);
  }

  @override
  Future<Memory?> getMemory(String id) async {
    final response = await _client.get(_uri('/memories/$id'));
    if (response.statusCode == 404) return null;
    _checkResponse(response, 'getMemory');
    return _decodeMemory(jsonDecode(response.body) as Map<String, dynamic>);
  }

  // ── Search ────────────────────────────────────────────────────────────────

  @override
  Future<List<Memory>> searchMemories(String query) async {
    final response = await _client.get(
      _uri('/memories/search', queryParameters: {'q': query}),
    );
    _checkResponse(response, 'searchMemories');
    return _decodeMemories(response.body);
  }

  // ── Delete ────────────────────────────────────────────────────────────────

  @override
  Future<void> deleteMemory(String id) async {
    final response = await _client.delete(_uri('/memories/$id'));
    _checkResponse(response, 'deleteMemory');
  }

  @override
  Future<void> deleteAll() async {
    final response = await _client.delete(_uri('/memories'));
    _checkResponse(response, 'deleteAll');
  }
}
