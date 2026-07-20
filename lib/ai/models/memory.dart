/// Nagraph – Memory Model
///
/// Immutable data model representing a single memory and its AI-generated
/// metadata. Uses Freezed for type-safe, copyable value objects.
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'memory.freezed.dart';
part 'memory.g.dart';

/// A single memory entry with original content and AI-generated metadata.
@freezed
class Memory with _$Memory {
  const factory Memory({
    /// Unique identifier (UUID v4).
    required String id,

    /// The raw free-form text the user typed.
    required String rawText,

    /// When the memory was created (Unix milliseconds UTC).
    required int createdAt,

    /// When the memory was last updated (null if never edited).
    int? updatedAt,

    /// AI-extracted metadata. Null while processing is in flight.
    MemoryMetadata? metadata,

    /// Local file path to the attached photo. Null if no photo.
    String? photoPath,
  }) = _Memory;

  factory Memory.fromJson(Map<String, dynamic> json) => _$MemoryFromJson(json);
}

/// AI-generated structured metadata extracted from the raw memory text.
///
/// All fields are inferred automatically – the user never fills these in.
/// The JSON schema here must match the system prompts in [system_prompts.dart].
@freezed
class MemoryMetadata with _$MemoryMetadata {
  const factory MemoryMetadata({
    /// People mentioned or implied (e.g., ["Rahul", "Mom"]).
    @Default([]) List<String> people,

    /// Places mentioned or implied (e.g., ["San Diego", "Little Italy"]).
    @Default([]) List<String> places,

    /// Activities (e.g., ["Dinner", "Hiking"]).
    @Default([]) List<String> activities,

    /// Life topics (e.g., ["Career", "Family"]).
    @Default([]) List<String> topics,

    /// Primary emotional tone (e.g., "Happy", "Nostalgic").
    @Default('') String emotion,

    /// One sentence explaining why this memory matters.
    @Default('') String importance,

    /// Concise 1-2 sentence AI summary.
    @Default('') String summary,

    /// Auto-generated search keywords.
    @Default([]) List<String> keywords,
  }) = _MemoryMetadata;

  factory MemoryMetadata.fromJson(Map<String, dynamic> json) =>
      _$MemoryMetadataFromJson(json);
}
