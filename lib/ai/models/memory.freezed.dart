// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'memory.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Memory _$MemoryFromJson(Map<String, dynamic> json) {
  return _Memory.fromJson(json);
}

/// @nodoc
mixin _$Memory {
  /// Unique identifier (UUID v4).
  String get id => throw _privateConstructorUsedError;

  /// The raw free-form text the user typed.
  String get rawText => throw _privateConstructorUsedError;

  /// When the memory was created (Unix milliseconds UTC).
  int get createdAt => throw _privateConstructorUsedError;

  /// When the memory was last updated (null if never edited).
  int? get updatedAt => throw _privateConstructorUsedError;

  /// AI-extracted metadata. Null while processing is in flight.
  MemoryMetadata? get metadata => throw _privateConstructorUsedError;

  /// Local file path to the attached photo. Null if no photo.
  String? get photoPath => throw _privateConstructorUsedError;

  /// Serializes this Memory to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Memory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MemoryCopyWith<Memory> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MemoryCopyWith<$Res> {
  factory $MemoryCopyWith(Memory value, $Res Function(Memory) then) =
      _$MemoryCopyWithImpl<$Res, Memory>;
  @useResult
  $Res call(
      {String id,
      String rawText,
      int createdAt,
      int? updatedAt,
      MemoryMetadata? metadata,
      String? photoPath});

  $MemoryMetadataCopyWith<$Res>? get metadata;
}

/// @nodoc
class _$MemoryCopyWithImpl<$Res, $Val extends Memory>
    implements $MemoryCopyWith<$Res> {
  _$MemoryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Memory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? rawText = null,
    Object? createdAt = null,
    Object? updatedAt = freezed,
    Object? metadata = freezed,
    Object? photoPath = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      rawText: null == rawText
          ? _value.rawText
          : rawText // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as int,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as int?,
      metadata: freezed == metadata
          ? _value.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as MemoryMetadata?,
      photoPath: freezed == photoPath
          ? _value.photoPath
          : photoPath // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of Memory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MemoryMetadataCopyWith<$Res>? get metadata {
    if (_value.metadata == null) {
      return null;
    }

    return $MemoryMetadataCopyWith<$Res>(_value.metadata!, (value) {
      return _then(_value.copyWith(metadata: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$MemoryImplCopyWith<$Res> implements $MemoryCopyWith<$Res> {
  factory _$$MemoryImplCopyWith(
          _$MemoryImpl value, $Res Function(_$MemoryImpl) then) =
      __$$MemoryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String rawText,
      int createdAt,
      int? updatedAt,
      MemoryMetadata? metadata,
      String? photoPath});

  @override
  $MemoryMetadataCopyWith<$Res>? get metadata;
}

/// @nodoc
class __$$MemoryImplCopyWithImpl<$Res>
    extends _$MemoryCopyWithImpl<$Res, _$MemoryImpl>
    implements _$$MemoryImplCopyWith<$Res> {
  __$$MemoryImplCopyWithImpl(
      _$MemoryImpl _value, $Res Function(_$MemoryImpl) _then)
      : super(_value, _then);

  /// Create a copy of Memory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? rawText = null,
    Object? createdAt = null,
    Object? updatedAt = freezed,
    Object? metadata = freezed,
    Object? photoPath = freezed,
  }) {
    return _then(_$MemoryImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      rawText: null == rawText
          ? _value.rawText
          : rawText // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as int,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as int?,
      metadata: freezed == metadata
          ? _value.metadata
          : metadata // ignore: cast_nullable_to_non_nullable
              as MemoryMetadata?,
      photoPath: freezed == photoPath
          ? _value.photoPath
          : photoPath // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$MemoryImpl implements _Memory {
  const _$MemoryImpl(
      {required this.id,
      required this.rawText,
      required this.createdAt,
      this.updatedAt,
      this.metadata,
      this.photoPath});

  factory _$MemoryImpl.fromJson(Map<String, dynamic> json) =>
      _$$MemoryImplFromJson(json);

  /// Unique identifier (UUID v4).
  @override
  final String id;

  /// The raw free-form text the user typed.
  @override
  final String rawText;

  /// When the memory was created (Unix milliseconds UTC).
  @override
  final int createdAt;

  /// When the memory was last updated (null if never edited).
  @override
  final int? updatedAt;

  /// AI-extracted metadata. Null while processing is in flight.
  @override
  final MemoryMetadata? metadata;

  /// Local file path to the attached photo. Null if no photo.
  @override
  final String? photoPath;

  @override
  String toString() {
    return 'Memory(id: $id, rawText: $rawText, createdAt: $createdAt, updatedAt: $updatedAt, metadata: $metadata, photoPath: $photoPath)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MemoryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.rawText, rawText) || other.rawText == rawText) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.metadata, metadata) ||
                other.metadata == metadata) &&
            (identical(other.photoPath, photoPath) ||
                other.photoPath == photoPath));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, rawText, createdAt, updatedAt, metadata, photoPath);

  /// Create a copy of Memory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MemoryImplCopyWith<_$MemoryImpl> get copyWith =>
      __$$MemoryImplCopyWithImpl<_$MemoryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MemoryImplToJson(
      this,
    );
  }
}

abstract class _Memory implements Memory {
  const factory _Memory(
      {required final String id,
      required final String rawText,
      required final int createdAt,
      final int? updatedAt,
      final MemoryMetadata? metadata,
      final String? photoPath}) = _$MemoryImpl;

  factory _Memory.fromJson(Map<String, dynamic> json) = _$MemoryImpl.fromJson;

  /// Unique identifier (UUID v4).
  @override
  String get id;

  /// The raw free-form text the user typed.
  @override
  String get rawText;

  /// When the memory was created (Unix milliseconds UTC).
  @override
  int get createdAt;

  /// When the memory was last updated (null if never edited).
  @override
  int? get updatedAt;

  /// AI-extracted metadata. Null while processing is in flight.
  @override
  MemoryMetadata? get metadata;

  /// Local file path to the attached photo. Null if no photo.
  @override
  String? get photoPath;

  /// Create a copy of Memory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MemoryImplCopyWith<_$MemoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

MemoryMetadata _$MemoryMetadataFromJson(Map<String, dynamic> json) {
  return _MemoryMetadata.fromJson(json);
}

/// @nodoc
mixin _$MemoryMetadata {
  /// People mentioned or implied (e.g., ["Rahul", "Mom"]).
  List<String> get people => throw _privateConstructorUsedError;

  /// Places mentioned or implied (e.g., ["San Diego", "Little Italy"]).
  List<String> get places => throw _privateConstructorUsedError;

  /// Activities (e.g., ["Dinner", "Hiking"]).
  List<String> get activities => throw _privateConstructorUsedError;

  /// Life topics (e.g., ["Career", "Family"]).
  List<String> get topics => throw _privateConstructorUsedError;

  /// Primary emotional tone (e.g., "Happy", "Nostalgic").
  String get emotion => throw _privateConstructorUsedError;

  /// One sentence explaining why this memory matters.
  String get importance => throw _privateConstructorUsedError;

  /// Concise 1-2 sentence AI summary.
  String get summary => throw _privateConstructorUsedError;

  /// Auto-generated search keywords.
  List<String> get keywords => throw _privateConstructorUsedError;

  /// Serializes this MemoryMetadata to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MemoryMetadata
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MemoryMetadataCopyWith<MemoryMetadata> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MemoryMetadataCopyWith<$Res> {
  factory $MemoryMetadataCopyWith(
          MemoryMetadata value, $Res Function(MemoryMetadata) then) =
      _$MemoryMetadataCopyWithImpl<$Res, MemoryMetadata>;
  @useResult
  $Res call(
      {List<String> people,
      List<String> places,
      List<String> activities,
      List<String> topics,
      String emotion,
      String importance,
      String summary,
      List<String> keywords});
}

/// @nodoc
class _$MemoryMetadataCopyWithImpl<$Res, $Val extends MemoryMetadata>
    implements $MemoryMetadataCopyWith<$Res> {
  _$MemoryMetadataCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MemoryMetadata
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? people = null,
    Object? places = null,
    Object? activities = null,
    Object? topics = null,
    Object? emotion = null,
    Object? importance = null,
    Object? summary = null,
    Object? keywords = null,
  }) {
    return _then(_value.copyWith(
      people: null == people
          ? _value.people
          : people // ignore: cast_nullable_to_non_nullable
              as List<String>,
      places: null == places
          ? _value.places
          : places // ignore: cast_nullable_to_non_nullable
              as List<String>,
      activities: null == activities
          ? _value.activities
          : activities // ignore: cast_nullable_to_non_nullable
              as List<String>,
      topics: null == topics
          ? _value.topics
          : topics // ignore: cast_nullable_to_non_nullable
              as List<String>,
      emotion: null == emotion
          ? _value.emotion
          : emotion // ignore: cast_nullable_to_non_nullable
              as String,
      importance: null == importance
          ? _value.importance
          : importance // ignore: cast_nullable_to_non_nullable
              as String,
      summary: null == summary
          ? _value.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as String,
      keywords: null == keywords
          ? _value.keywords
          : keywords // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MemoryMetadataImplCopyWith<$Res>
    implements $MemoryMetadataCopyWith<$Res> {
  factory _$$MemoryMetadataImplCopyWith(_$MemoryMetadataImpl value,
          $Res Function(_$MemoryMetadataImpl) then) =
      __$$MemoryMetadataImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<String> people,
      List<String> places,
      List<String> activities,
      List<String> topics,
      String emotion,
      String importance,
      String summary,
      List<String> keywords});
}

/// @nodoc
class __$$MemoryMetadataImplCopyWithImpl<$Res>
    extends _$MemoryMetadataCopyWithImpl<$Res, _$MemoryMetadataImpl>
    implements _$$MemoryMetadataImplCopyWith<$Res> {
  __$$MemoryMetadataImplCopyWithImpl(
      _$MemoryMetadataImpl _value, $Res Function(_$MemoryMetadataImpl) _then)
      : super(_value, _then);

  /// Create a copy of MemoryMetadata
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? people = null,
    Object? places = null,
    Object? activities = null,
    Object? topics = null,
    Object? emotion = null,
    Object? importance = null,
    Object? summary = null,
    Object? keywords = null,
  }) {
    return _then(_$MemoryMetadataImpl(
      people: null == people
          ? _value._people
          : people // ignore: cast_nullable_to_non_nullable
              as List<String>,
      places: null == places
          ? _value._places
          : places // ignore: cast_nullable_to_non_nullable
              as List<String>,
      activities: null == activities
          ? _value._activities
          : activities // ignore: cast_nullable_to_non_nullable
              as List<String>,
      topics: null == topics
          ? _value._topics
          : topics // ignore: cast_nullable_to_non_nullable
              as List<String>,
      emotion: null == emotion
          ? _value.emotion
          : emotion // ignore: cast_nullable_to_non_nullable
              as String,
      importance: null == importance
          ? _value.importance
          : importance // ignore: cast_nullable_to_non_nullable
              as String,
      summary: null == summary
          ? _value.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as String,
      keywords: null == keywords
          ? _value._keywords
          : keywords // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$MemoryMetadataImpl implements _MemoryMetadata {
  const _$MemoryMetadataImpl(
      {final List<String> people = const [],
      final List<String> places = const [],
      final List<String> activities = const [],
      final List<String> topics = const [],
      this.emotion = '',
      this.importance = '',
      this.summary = '',
      final List<String> keywords = const []})
      : _people = people,
        _places = places,
        _activities = activities,
        _topics = topics,
        _keywords = keywords;

  factory _$MemoryMetadataImpl.fromJson(Map<String, dynamic> json) =>
      _$$MemoryMetadataImplFromJson(json);

  /// People mentioned or implied (e.g., ["Rahul", "Mom"]).
  final List<String> _people;

  /// People mentioned or implied (e.g., ["Rahul", "Mom"]).
  @override
  @JsonKey()
  List<String> get people {
    if (_people is EqualUnmodifiableListView) return _people;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_people);
  }

  /// Places mentioned or implied (e.g., ["San Diego", "Little Italy"]).
  final List<String> _places;

  /// Places mentioned or implied (e.g., ["San Diego", "Little Italy"]).
  @override
  @JsonKey()
  List<String> get places {
    if (_places is EqualUnmodifiableListView) return _places;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_places);
  }

  /// Activities (e.g., ["Dinner", "Hiking"]).
  final List<String> _activities;

  /// Activities (e.g., ["Dinner", "Hiking"]).
  @override
  @JsonKey()
  List<String> get activities {
    if (_activities is EqualUnmodifiableListView) return _activities;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_activities);
  }

  /// Life topics (e.g., ["Career", "Family"]).
  final List<String> _topics;

  /// Life topics (e.g., ["Career", "Family"]).
  @override
  @JsonKey()
  List<String> get topics {
    if (_topics is EqualUnmodifiableListView) return _topics;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_topics);
  }

  /// Primary emotional tone (e.g., "Happy", "Nostalgic").
  @override
  @JsonKey()
  final String emotion;

  /// One sentence explaining why this memory matters.
  @override
  @JsonKey()
  final String importance;

  /// Concise 1-2 sentence AI summary.
  @override
  @JsonKey()
  final String summary;

  /// Auto-generated search keywords.
  final List<String> _keywords;

  /// Auto-generated search keywords.
  @override
  @JsonKey()
  List<String> get keywords {
    if (_keywords is EqualUnmodifiableListView) return _keywords;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_keywords);
  }

  @override
  String toString() {
    return 'MemoryMetadata(people: $people, places: $places, activities: $activities, topics: $topics, emotion: $emotion, importance: $importance, summary: $summary, keywords: $keywords)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MemoryMetadataImpl &&
            const DeepCollectionEquality().equals(other._people, _people) &&
            const DeepCollectionEquality().equals(other._places, _places) &&
            const DeepCollectionEquality()
                .equals(other._activities, _activities) &&
            const DeepCollectionEquality().equals(other._topics, _topics) &&
            (identical(other.emotion, emotion) || other.emotion == emotion) &&
            (identical(other.importance, importance) ||
                other.importance == importance) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            const DeepCollectionEquality().equals(other._keywords, _keywords));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_people),
      const DeepCollectionEquality().hash(_places),
      const DeepCollectionEquality().hash(_activities),
      const DeepCollectionEquality().hash(_topics),
      emotion,
      importance,
      summary,
      const DeepCollectionEquality().hash(_keywords));

  /// Create a copy of MemoryMetadata
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MemoryMetadataImplCopyWith<_$MemoryMetadataImpl> get copyWith =>
      __$$MemoryMetadataImplCopyWithImpl<_$MemoryMetadataImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MemoryMetadataImplToJson(
      this,
    );
  }
}

abstract class _MemoryMetadata implements MemoryMetadata {
  const factory _MemoryMetadata(
      {final List<String> people,
      final List<String> places,
      final List<String> activities,
      final List<String> topics,
      final String emotion,
      final String importance,
      final String summary,
      final List<String> keywords}) = _$MemoryMetadataImpl;

  factory _MemoryMetadata.fromJson(Map<String, dynamic> json) =
      _$MemoryMetadataImpl.fromJson;

  /// People mentioned or implied (e.g., ["Rahul", "Mom"]).
  @override
  List<String> get people;

  /// Places mentioned or implied (e.g., ["San Diego", "Little Italy"]).
  @override
  List<String> get places;

  /// Activities (e.g., ["Dinner", "Hiking"]).
  @override
  List<String> get activities;

  /// Life topics (e.g., ["Career", "Family"]).
  @override
  List<String> get topics;

  /// Primary emotional tone (e.g., "Happy", "Nostalgic").
  @override
  String get emotion;

  /// One sentence explaining why this memory matters.
  @override
  String get importance;

  /// Concise 1-2 sentence AI summary.
  @override
  String get summary;

  /// Auto-generated search keywords.
  @override
  List<String> get keywords;

  /// Create a copy of MemoryMetadata
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MemoryMetadataImplCopyWith<_$MemoryMetadataImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
