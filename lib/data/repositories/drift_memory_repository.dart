/// Nagraph – Drift Memory Repository Implementation
///
/// Concrete implementation of [MemoryRepository] backed by Drift + SQLCipher.
///
/// Note: Drift generates a data class named `Memory` for the [Memories] table,
/// and `MemoryMeta` for [MemoryMetas], `Photo` for [Photos].
/// We alias the app-level domain model as `model` to avoid name collision.
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

// Import Drift-generated types (Memory, MemoryMeta, Photo are generated here).
import '../database/app_database.dart';
import '../database/tables/tables.dart';

// The app-level domain model — aliased to avoid collision with Drift's Memory.
import '../../ai/models/memory.dart' as model;
import 'memory_repository.dart';

class DriftMemoryRepository implements MemoryRepository {
  final AppDatabase _db;

  const DriftMemoryRepository(this._db);

  // ── Write ─────────────────────────────────────────────────────────────

  @override
  Future<void> saveMemory(model.Memory memory) async {
    await _db.into(_db.memories).insertOnConflictUpdate(
      MemoriesCompanion.insert(
        id: memory.id,
        rawText: memory.rawText,
        createdAt: memory.createdAt,
        updatedAt: Value(memory.updatedAt),
      ),
    );
  }

  @override
  Future<void> saveMetadata(String memoryId, model.MemoryMetadata meta) async {
    await _db.into(_db.memoryMetas).insertOnConflictUpdate(
      MemoryMetasCompanion.insert(
        memoryId: memoryId,
        people:     Value(jsonEncode(meta.people)),
        places:     Value(jsonEncode(meta.places)),
        activities: Value(jsonEncode(meta.activities)),
        topics:     Value(jsonEncode(meta.topics)),
        emotion:    Value(meta.emotion),
        importance: Value(meta.importance),
        summary:    Value(meta.summary),
        keywords:   Value(jsonEncode(meta.keywords)),
      ),
    );
  }

  @override
  Future<void> savePhoto(String memoryId, String filePath) async {
    await (_db.delete(_db.photos)
      ..where((t) => t.memoryId.equals(memoryId)))
        .go();

    await _db.into(_db.photos).insert(
      PhotosCompanion.insert(
        id: const Uuid().v4(),
        memoryId: memoryId,
        filePath: filePath,
      ),
    );
  }

  // ── Read ──────────────────────────────────────────────────────────────

  @override
  Future<List<model.Memory>> getAllMemories() async {
    // `Memory` here is Drift's generated data class.
    final rows = await (_db.select(_db.memories)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();

    return Future.wait(rows.map(_rowToMemory));
  }

  @override
  Future<model.Memory?> getMemory(String id) async {
    final row = await (_db.select(_db.memories)
      ..where((t) => t.id.equals(id)))
        .getSingleOrNull();

    if (row == null) return null;
    return _rowToMemory(row);
  }

  // ── Search ────────────────────────────────────────────────────────────

  @override
  Future<List<model.Memory>> searchMemories(String query) async {
    final q = '%${query.toLowerCase()}%';

    final rows = await (_db.select(_db.memories).join([
      leftOuterJoin(_db.memoryMetas,
          _db.memoryMetas.memoryId.equalsExp(_db.memories.id)),
    ])
      ..where(
        _db.memories.rawText.lower().like(q) |
        _db.memoryMetas.people.lower().like(q) |
        _db.memoryMetas.places.lower().like(q) |
        _db.memoryMetas.activities.lower().like(q) |
        _db.memoryMetas.topics.lower().like(q) |
        _db.memoryMetas.keywords.lower().like(q) |
        _db.memoryMetas.summary.lower().like(q),
      )
      ..orderBy([OrderingTerm.desc(_db.memories.createdAt)]))
        .get();

    return Future.wait(
      // `Memory` in readTable is Drift's generated data class.
      rows.map((row) => _rowToMemory(row.readTable(_db.memories))),
    );
  }

  // ── Delete ────────────────────────────────────────────────────────────

  @override
  Future<void> deleteMemory(String id) async {
    await (_db.delete(_db.memories)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<void> deleteAll() async {
    await _db.delete(_db.photos).go();
    await _db.delete(_db.memoryMetas).go();
    await _db.delete(_db.memories).go();
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  /// Convert Drift's generated [Memory] row → app-level [model.Memory].
  Future<model.Memory> _rowToMemory(Memory row) async {
    // `MemoryMeta` and `Photo` are Drift-generated data classes.
    final MemoryMeta? metaRow = await (_db.select(_db.memoryMetas)
      ..where((t) => t.memoryId.equals(row.id)))
        .getSingleOrNull();

    final Photo? photoRow = await (_db.select(_db.photos)
      ..where((t) => t.memoryId.equals(row.id)))
        .getSingleOrNull();

    return model.Memory(
      id: row.id,
      rawText: row.rawText,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      photoPath: photoRow?.filePath,
      metadata: metaRow == null ? null : _rowToMetadata(metaRow),
    );
  }

  model.MemoryMetadata _rowToMetadata(MemoryMeta row) =>
      model.MemoryMetadata(
        people:     _decodeList(row.people),
        places:     _decodeList(row.places),
        activities: _decodeList(row.activities),
        topics:     _decodeList(row.topics),
        emotion:    row.emotion ?? '',
        importance: row.importance ?? '',
        summary:    row.summary ?? '',
        keywords:   _decodeList(row.keywords),
      );

  List<String> _decodeList(String? json) {
    if (json == null) return [];
    try {
      final decoded = jsonDecode(json);
      if (decoded is List) return decoded.map((e) => e.toString()).toList();
    } catch (_) {}
    return [];
  }
}
