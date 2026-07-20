/// Nagraph – OpenAI Provider
///
/// Concrete [AIProvider] implementation for OpenAI GPT-4o.
/// Sends the memory text with [kMemorySystemPrompt] and parses the
/// strict JSON response into [MemoryMetadata].
///
/// Privacy: raw user text is sent to OpenAI only for processing.
/// It is never logged locally. The API key is retrieved from
/// [KeyVault] (flutter_secure_storage) at call time – never hard-coded.
///
/// GDPR note: memories are retained indefinitely on-device unless the
/// user explicitly deletes them. API requests to OpenAI are transient.
library;

import 'dart:convert';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;

import '../ai_provider.dart';
import '../models/memory.dart';
import '../system_prompts.dart';

class OpenAIProvider extends AIProvider {
  final String apiKey;

  // GPT-4o mini is fast and cheap; upgrade to gpt-4o for richer extractions.
  static const String _model = 'gpt-4o-mini';
  static const String _endpoint = 'https://api.openai.com/v1/chat/completions';

  const OpenAIProvider({required this.apiKey});

  @override
  AIProviderType get type => AIProviderType.openai;

  @override
  Future<MemoryMetadata> processMemory(String rawText) async {
    // Build the request body enforcing JSON output via response_format.
    final body = jsonEncode({
      'model': _model,
      'response_format': {'type': 'json_object'},
      'messages': [
        {'role': 'system', 'content': kMemorySystemPrompt},
        {'role': 'user', 'content': rawText},
      ],
      'temperature': 0.2, // Low temperature = consistent, predictable JSON
      'max_tokens': 512,
    });

    http.Response response;
    try {
      response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 30));
    } on Exception catch (e) {
      throw AIProviderException(
        'Network request failed',
        providerName: 'OpenAI',
        cause: e,
      );
    }

    if (response.statusCode != 200) {
      throw AIProviderException(
        'API returned status ${response.statusCode}: ${response.body}',
        providerName: 'OpenAI',
      );
    }

    // Parse the outer OpenAI response envelope.
    Map<String, dynamic> envelope;
    try {
      envelope = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException catch (e) {
      throw AIProviderException(
        'Failed to decode API response envelope',
        providerName: 'OpenAI',
        cause: e,
      );
    }

    final content = (envelope['choices'] as List?)
        ?.firstOrNull?['message']?['content'] as String?;

    if (content == null || content.isEmpty) {
      throw AIProviderException(
        'Empty content in API response',
        providerName: 'OpenAI',
      );
    }

    return _parseMetadata(content);
  }

  /// Exposed for unit testing only. Do not call from production code.
  @visibleForTesting
  MemoryMetadata parseMetadataForTest(String jsonString) =>
      _parseMetadata(jsonString);

  MemoryMetadata _parseMetadata(String jsonString) {
    // Strip any accidental markdown fences the model may have added.
    final cleaned = jsonString
        .replaceAll(RegExp(r'^```json\s*', multiLine: true), '')
        .replaceAll(RegExp(r'^```\s*', multiLine: true), '')
        .trim();

    Map<String, dynamic> data;
    try {
      data = jsonDecode(cleaned) as Map<String, dynamic>;
    } on FormatException catch (e) {
      throw AIProviderException(
        'Malformed JSON in model response: $cleaned',
        providerName: 'OpenAI',
        cause: e,
      );
    }

    return MemoryMetadata(
      people:     _toStringList(data['people']),
      places:     _toStringList(data['places']),
      activities: _toStringList(data['activities']),
      topics:     _toStringList(data['topics']),
      emotion:    (data['emotion'] as String?) ?? '',
      importance: (data['importance'] as String?) ?? '',
      summary:    (data['summary'] as String?) ?? '',
      keywords:   _toStringList(data['keywords']),
    );
  }

  List<String> _toStringList(dynamic value) {
    if (value is List) return value.map((e) => e.toString()).toList();
    return [];
  }
}
