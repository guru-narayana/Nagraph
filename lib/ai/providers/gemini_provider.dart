/// Nagraph – Google Gemini Provider
///
/// Concrete [AIProvider] implementation for Google Gemini 1.5 Flash.
/// Sends the memory text with [kMemorySystemPrompt] and parses the
/// strict JSON response into [MemoryMetadata].
///
/// Privacy: raw user text is sent to Google only for AI processing.
/// It is never logged locally. The API key is retrieved from
/// [KeyVault] (flutter_secure_storage) at call time – never hard-coded.
///
/// GDPR note: memories are retained indefinitely on-device unless the
/// user explicitly deletes them. API requests to Gemini are transient.
library;

import 'dart:convert';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;

import '../ai_provider.dart';
import '../models/memory.dart';
import '../system_prompts.dart';

class GeminiProvider extends AIProvider {
  final String apiKey;

  // Flash is fast and cost-effective.
  static const String _model = 'gemini-2.0-flash';

  const GeminiProvider({required this.apiKey});

  @override
  AIProviderType get type => AIProviderType.gemini;

  String get _endpoint =>
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$apiKey';

  @override
  Future<MemoryMetadata> processMemory(String rawText) async {
    final body = jsonEncode({
      'system_instruction': {
        'parts': [{'text': kMemorySystemPrompt}]
      },
      'contents': [
        {
          'role': 'user',
          'parts': [{'text': rawText}],
        }
      ],
      'generationConfig': {
        'responseMimeType': 'application/json', // Enforce JSON output
        'temperature': 0.2,
        'maxOutputTokens': 512,
      },
    });

    http.Response response;
    try {
      response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 30));
    } on Exception catch (e) {
      throw AIProviderException(
        'Network request failed',
        providerName: 'Gemini',
        cause: e,
      );
    }

    if (response.statusCode != 200) {
      if (response.statusCode == 404) {
        try {
          final listResponse = await http
              .get(Uri.parse('https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey'))
              .timeout(const Duration(seconds: 10));
          if (listResponse.statusCode == 200) {
            final listData = jsonDecode(listResponse.body) as Map<String, dynamic>;
            final models = (listData['models'] as List?)
                ?.map((m) => m['name'])
                .toList();
            throw AIProviderException(
              'Model $_model not found. Available models:\n${models?.join('\n')}\n\nOriginal error: ${response.body}',
              providerName: 'Gemini',
            );
          }
        } catch (_) {
          // Ignore list fetching errors and fallback to original error
        }
      }

      throw AIProviderException(
        'API returned status ${response.statusCode}: ${response.body}',
        providerName: 'Gemini',
      );
    }

    Map<String, dynamic> envelope;
    try {
      envelope = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException catch (e) {
      throw AIProviderException(
        'Failed to decode API response envelope',
        providerName: 'Gemini',
        cause: e,
      );
    }

    // Gemini response path: candidates[0].content.parts[0].text
    final content = (envelope['candidates'] as List?)
        ?.firstOrNull?['content']?['parts']
        ?.firstOrNull?['text'] as String?;

    if (content == null || content.isEmpty) {
      throw AIProviderException(
        'Empty content in Gemini response',
        providerName: 'Gemini',
      );
    }

    return _parseMetadata(content);
  }

  /// Exposed for unit testing only. Do not call from production code.
  @visibleForTesting
  MemoryMetadata parseMetadataForTest(String jsonString) =>
      _parseMetadata(jsonString);

  MemoryMetadata _parseMetadata(String jsonString) {
    final cleaned = jsonString
        .replaceAll(RegExp(r'^```json\s*', multiLine: true), '')
        .replaceAll(RegExp(r'^```\s*', multiLine: true), '')
        .trim();

    Map<String, dynamic> data;
    try {
      data = jsonDecode(cleaned) as Map<String, dynamic>;
    } on FormatException catch (e) {
      throw AIProviderException(
        'Malformed JSON in Gemini response: $cleaned',
        providerName: 'Gemini',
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
