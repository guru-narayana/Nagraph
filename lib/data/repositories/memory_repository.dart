/// Nagraph – Memory Repository
///
/// Abstract interface for all memory CRUD operations.
/// The UI and AI layers depend ONLY on this interface, not on Drift.
/// This makes the data layer fully testable via mock implementations.
///
/// Data-retention policy: memories are retained indefinitely on-device
/// unless the user calls [deleteMemory] explicitly.
library;

import '../../ai/models/memory.dart';

abstract class MemoryRepository {
  // ── Write ─────────────────────────────────────────────────────────────

  /// Persist a new memory (without metadata – AI processing is async).
  Future<void> saveMemory(Memory memory);

  /// Update the AI-extracted metadata for an existing memory.
  /// Called after background AI processing completes.
  Future<void> saveMetadata(String memoryId, MemoryMetadata metadata);

  /// Attach a photo path to a memory.
  Future<void> savePhoto(String memoryId, String filePath);

  // ── Read ──────────────────────────────────────────────────────────────

  /// Fetch all memories, newest first.
  Future<List<Memory>> getAllMemories();

  /// Fetch a single memory by ID.
  Future<Memory?> getMemory(String id);

  // ── Search ────────────────────────────────────────────────────────────

  /// Full-text + metadata search across all memories.
  ///
  /// Searches raw text, people, places, activities, topics, keywords.
  Future<List<Memory>> searchMemories(String query);

  // ── Delete ────────────────────────────────────────────────────────────

  /// Permanently delete a memory and all associated metadata + photos.
  Future<void> deleteMemory(String id);

  /// Delete all data. Called during account wipe.
  Future<void> deleteAll();
}
