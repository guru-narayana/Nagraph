# AI Models (`lib/ai/models/`)

This directory contains the domain models used for memory representation, built using the `freezed` and `json_serializable` packages for immutability and type-safety.

## Files

- [`memory.dart`](file:///home/guru/Projects/Nagraph/lib/ai/models/memory.dart): The core definition file.
  - **`Memory` Class**: Represents a single memory entry. It contains the UUID, the `rawText` typed by the user, creation/update timestamps, an optional `photoPath`, and an optional `MemoryMetadata` object (which is null while processing is in flight).
  - **`MemoryMetadata` Class**: Represents the structured data extracted by the AI. It includes lists for `people`, `places`, `activities`, `topics`, and `keywords`, along with string fields for `emotion`, `importance`, and `summary`.

- `memory.freezed.dart` / `memory.g.dart`: Auto-generated files containing the boilerplate code for immutability, `copyWith` methods, and JSON serialization logic.
