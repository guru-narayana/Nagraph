/// Nagraph – Drift Database Tables
///
/// Three tables model the full memory schema:
///   1. [Memories]      – the raw user-written memory text.
///   2. [MemoryMetas]   – AI-extracted structured metadata (1-to-1 with memories).
///   3. [Photos]        – local photo paths (1 photo per memory max in MVP).
///
/// Why these tables exist:
///   - Separating metadata into its own table allows future schema migration
///     (e.g., adding embedding vectors) without touching the core memories table.
///   - The photos table is separate so multiple-photo support (roadmap V2)
///     can be added without breaking the memories schema.
///
/// Data-retention policy:
///   Memories are retained indefinitely unless the user explicitly deletes them.
///   Cascade deletes ensure metadata and photos are cleaned up automatically.
library;

import 'package:drift/drift.dart';

/// Core memory entries.
class Memories extends Table {
  /// UUID v4 primary key – avoids auto-increment integer leaking memory count.
  TextColumn get id => text()();

  /// The user's original free-form text. Never modified by the app.
  TextColumn get rawText => text().named('raw_text')();

  /// Unix milliseconds UTC – when the memory was captured.
  IntColumn get createdAt => integer().named('created_at')();

  /// Unix milliseconds UTC – null until the user edits the memory.
  IntColumn get updatedAt => integer().named('updated_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// AI-generated structured metadata (1-to-1 with [Memories]).
///
/// Stored as JSON strings for lists to keep the schema flat and simple.
/// Drift's [TypeConverter] is used for typed access in Dart.
class MemoryMetas extends Table {
  /// Foreign key → memories.id. Cascade deletes keep DB consistent.
  TextColumn get memoryId => text().named('memory_id').references(Memories, #id)();

  /// JSON array: ["Rahul", "Mom"]
  TextColumn get people => text().nullable()();

  /// JSON array: ["San Diego", "Beach"]
  TextColumn get places => text().nullable()();

  /// JSON array: ["Dinner", "Walking"]
  TextColumn get activities => text().nullable()();

  /// JSON array: ["Career", "Relationships"]
  TextColumn get topics => text().nullable()();

  /// Single string: "Happy"
  TextColumn get emotion => text().nullable()();

  /// One sentence why this memory matters.
  TextColumn get importance => text().nullable()();

  /// AI-generated 1-2 sentence summary.
  TextColumn get summary => text().nullable()();

  /// JSON array of search keywords.
  TextColumn get keywords => text().nullable()();

  @override
  Set<Column> get primaryKey => {memoryId};
}

/// Photos attached to memories (one per memory in MVP).
class Photos extends Table {
  /// UUID v4 primary key.
  TextColumn get id => text()();

  /// Foreign key → memories.id. Cascade delete removes photo record with memory.
  TextColumn get memoryId => text().named('memory_id').references(Memories, #id)();

  /// Absolute path to the photo file on the local filesystem.
  TextColumn get filePath => text().named('file_path')();

  @override
  Set<Column> get primaryKey => {id};
}
