/// Nagraph – AI Processing Service
///
/// Background service that sends a captured memory to the configured
/// AI provider and persists the extracted metadata.
///
/// Why fire-and-forget:
///   The product vision requires processing to happen "invisibly in the
///   background." The user should never wait for AI — they capture and move on.
///   The memory detail page shows a processing indicator until metadata arrives.
///
/// Privacy note: raw user text is sent to the provider's API endpoint only
/// during this call. No raw input is ever written to local logs.
library;

import '../ai/ai_provider_factory.dart';
import '../data/repositories/memory_repository.dart';
import '../ai/models/memory.dart';

class AIProcessingService {
  final AIProviderFactory _factory;
  final MemoryRepository _repository;

  const AIProcessingService({
    required AIProviderFactory factory,
    required MemoryRepository repository,
  }) : _factory = factory, _repository = repository;

  /// Process a [memory] in the background.
  ///
  /// Builds the active provider, extracts metadata, and saves it.
  /// Errors are caught and silently dropped — the UI shows a retry
  /// option in a future version (roadmap).
  Future<void> process(Memory memory) async {
    try {
      final provider = await _factory.build();
      final metadata = await provider.processMemory(memory.rawText);
      await _repository.saveMetadata(memory.id, metadata);
    } catch (e) {
      // Do not re-throw: processing failures must not crash the app.
      // The memory detail page will show "AI is processing…" until metadata
      // appears on next refresh.
      // TODO(future): queue failed processing for retry.
    }
  }
}
