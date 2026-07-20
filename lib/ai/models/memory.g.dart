// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MemoryImpl _$$MemoryImplFromJson(Map<String, dynamic> json) => _$MemoryImpl(
      id: json['id'] as String,
      rawText: json['rawText'] as String,
      createdAt: (json['createdAt'] as num).toInt(),
      updatedAt: (json['updatedAt'] as num?)?.toInt(),
      metadata: json['metadata'] == null
          ? null
          : MemoryMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
      photoPath: json['photoPath'] as String?,
    );

Map<String, dynamic> _$$MemoryImplToJson(_$MemoryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'rawText': instance.rawText,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'metadata': instance.metadata,
      'photoPath': instance.photoPath,
    };

_$MemoryMetadataImpl _$$MemoryMetadataImplFromJson(Map<String, dynamic> json) =>
    _$MemoryMetadataImpl(
      people: (json['people'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      places: (json['places'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      activities: (json['activities'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      topics: (json['topics'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      emotion: json['emotion'] as String? ?? '',
      importance: json['importance'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      keywords: (json['keywords'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$MemoryMetadataImplToJson(
        _$MemoryMetadataImpl instance) =>
    <String, dynamic>{
      'people': instance.people,
      'places': instance.places,
      'activities': instance.activities,
      'topics': instance.topics,
      'emotion': instance.emotion,
      'importance': instance.importance,
      'summary': instance.summary,
      'keywords': instance.keywords,
    };
