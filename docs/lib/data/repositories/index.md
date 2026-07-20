# Repositories (`lib/data/repositories/`)

This directory implements the Repository pattern, providing a clean abstraction for CRUD operations.

## Files

- [`memory_repository.dart`](file:///home/guru/Projects/Nagraph/lib/data/repositories/memory_repository.dart): Defines the `MemoryRepository` abstract interface. Includes methods for `saveMemory`, `saveMetadata`, `savePhoto`, `getAllMemories`, `getMemory`, `searchMemories`, `deleteMemory`, and `deleteAll`.
- [`drift_memory_repository.dart`](file:///home/guru/Projects/Nagraph/lib/data/repositories/drift_memory_repository.dart): The concrete implementation of `MemoryRepository` using Drift.
  - Translates app-level domain models (`model.Memory`, `model.MemoryMetadata`) to and from Drift's generated data classes.
  - Implements the `searchMemories` method by performing a SQL `LIKE` query across the raw text and all metadata fields.
  - Employs `insertOnConflictUpdate` to seamlessly handle both creations and updates.
