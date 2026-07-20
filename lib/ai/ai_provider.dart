/// Nagraph – Abstract AI Provider Interface
///
/// Defines the contract every LLM provider must fulfil.
/// Adding a new provider in the future requires only:
///   1. Creating a new class that implements [AIProvider].
///   2. Registering it in [AIProviderFactory].
/// No other code needs to change.
library;

import '../ai/models/memory.dart';

/// Available LLM provider types.
///
/// Extend this enum to support additional providers in the future.
enum AIProviderType {
  /// Google Gemini (default for new installs).
  gemini,

  /// OpenAI GPT-4o.
  openai,
}

/// Extension for human-readable display names.
extension AIProviderTypeX on AIProviderType {
  String get displayName {
    switch (this) {
      case AIProviderType.gemini:  return 'Google Gemini';
      case AIProviderType.openai:  return 'OpenAI (ChatGPT)';
    }
  }

  String get storageKey {
    switch (this) {
      case AIProviderType.gemini:  return 'gemini';
      case AIProviderType.openai:  return 'openai';
    }
  }

  static AIProviderType fromStorageKey(String key) {
    switch (key) {
      case 'openai': return AIProviderType.openai;
      default:       return AIProviderType.gemini;
    }
  }
}

/// Abstract contract for an AI memory-processing provider.
abstract class AIProvider {
  const AIProvider();

  /// Process a raw memory text and return structured [MemoryMetadata].
  ///
  /// Throws [AIProviderException] on network errors, malformed JSON,
  /// or provider-specific API failures.
  Future<MemoryMetadata> processMemory(String rawText);

  /// The type identifier for this provider.
  AIProviderType get type;
}

/// Typed exception for AI provider failures.
class AIProviderException implements Exception {
  final String message;
  final String? providerName;
  final Object? cause;

  const AIProviderException(this.message, {this.providerName, this.cause});

  @override
  String toString() =>
      'AIProviderException[$providerName]: $message'
      '${cause != null ? ' (caused by: $cause)' : ''}';
}
