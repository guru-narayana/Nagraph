// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MemoriesTable extends Memories with TableInfo<$MemoriesTable, Memory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rawTextMeta =
      const VerificationMeta('rawText');
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
      'raw_text', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [id, rawText, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memories';
  @override
  VerificationContext validateIntegrity(Insertable<Memory> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('raw_text')) {
      context.handle(_rawTextMeta,
          rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta));
    } else if (isInserting) {
      context.missing(_rawTextMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Memory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Memory(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      rawText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}raw_text'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $MemoriesTable createAlias(String alias) {
    return $MemoriesTable(attachedDatabase, alias);
  }
}

class Memory extends DataClass implements Insertable<Memory> {
  /// UUID v4 primary key – avoids auto-increment integer leaking memory count.
  final String id;

  /// The user's original free-form text. Never modified by the app.
  final String rawText;

  /// Unix milliseconds UTC – when the memory was captured.
  final int createdAt;

  /// Unix milliseconds UTC – null until the user edits the memory.
  final int? updatedAt;
  const Memory(
      {required this.id,
      required this.rawText,
      required this.createdAt,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['raw_text'] = Variable<String>(rawText);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<int>(updatedAt);
    }
    return map;
  }

  MemoriesCompanion toCompanion(bool nullToAbsent) {
    return MemoriesCompanion(
      id: Value(id),
      rawText: Value(rawText),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory Memory.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Memory(
      id: serializer.fromJson<String>(json['id']),
      rawText: serializer.fromJson<String>(json['rawText']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'rawText': serializer.toJson<String>(rawText),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int?>(updatedAt),
    };
  }

  Memory copyWith(
          {String? id,
          String? rawText,
          int? createdAt,
          Value<int?> updatedAt = const Value.absent()}) =>
      Memory(
        id: id ?? this.id,
        rawText: rawText ?? this.rawText,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  Memory copyWithCompanion(MemoriesCompanion data) {
    return Memory(
      id: data.id.present ? data.id.value : this.id,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Memory(')
          ..write('id: $id, ')
          ..write('rawText: $rawText, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, rawText, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Memory &&
          other.id == this.id &&
          other.rawText == this.rawText &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MemoriesCompanion extends UpdateCompanion<Memory> {
  final Value<String> id;
  final Value<String> rawText;
  final Value<int> createdAt;
  final Value<int?> updatedAt;
  final Value<int> rowid;
  const MemoriesCompanion({
    this.id = const Value.absent(),
    this.rawText = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemoriesCompanion.insert({
    required String id,
    required String rawText,
    required int createdAt,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        rawText = Value(rawText),
        createdAt = Value(createdAt);
  static Insertable<Memory> custom({
    Expression<String>? id,
    Expression<String>? rawText,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rawText != null) 'raw_text': rawText,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemoriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? rawText,
      Value<int>? createdAt,
      Value<int?>? updatedAt,
      Value<int>? rowid}) {
    return MemoriesCompanion(
      id: id ?? this.id,
      rawText: rawText ?? this.rawText,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemoriesCompanion(')
          ..write('id: $id, ')
          ..write('rawText: $rawText, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemoryMetasTable extends MemoryMetas
    with TableInfo<$MemoryMetasTable, MemoryMeta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemoryMetasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _memoryIdMeta =
      const VerificationMeta('memoryId');
  @override
  late final GeneratedColumn<String> memoryId = GeneratedColumn<String>(
      'memory_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES memories (id)'));
  static const VerificationMeta _peopleMeta = const VerificationMeta('people');
  @override
  late final GeneratedColumn<String> people = GeneratedColumn<String>(
      'people', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _placesMeta = const VerificationMeta('places');
  @override
  late final GeneratedColumn<String> places = GeneratedColumn<String>(
      'places', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _activitiesMeta =
      const VerificationMeta('activities');
  @override
  late final GeneratedColumn<String> activities = GeneratedColumn<String>(
      'activities', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _topicsMeta = const VerificationMeta('topics');
  @override
  late final GeneratedColumn<String> topics = GeneratedColumn<String>(
      'topics', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emotionMeta =
      const VerificationMeta('emotion');
  @override
  late final GeneratedColumn<String> emotion = GeneratedColumn<String>(
      'emotion', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _importanceMeta =
      const VerificationMeta('importance');
  @override
  late final GeneratedColumn<String> importance = GeneratedColumn<String>(
      'importance', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _summaryMeta =
      const VerificationMeta('summary');
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
      'summary', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _keywordsMeta =
      const VerificationMeta('keywords');
  @override
  late final GeneratedColumn<String> keywords = GeneratedColumn<String>(
      'keywords', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        memoryId,
        people,
        places,
        activities,
        topics,
        emotion,
        importance,
        summary,
        keywords
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memory_metas';
  @override
  VerificationContext validateIntegrity(Insertable<MemoryMeta> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('memory_id')) {
      context.handle(_memoryIdMeta,
          memoryId.isAcceptableOrUnknown(data['memory_id']!, _memoryIdMeta));
    } else if (isInserting) {
      context.missing(_memoryIdMeta);
    }
    if (data.containsKey('people')) {
      context.handle(_peopleMeta,
          people.isAcceptableOrUnknown(data['people']!, _peopleMeta));
    }
    if (data.containsKey('places')) {
      context.handle(_placesMeta,
          places.isAcceptableOrUnknown(data['places']!, _placesMeta));
    }
    if (data.containsKey('activities')) {
      context.handle(
          _activitiesMeta,
          activities.isAcceptableOrUnknown(
              data['activities']!, _activitiesMeta));
    }
    if (data.containsKey('topics')) {
      context.handle(_topicsMeta,
          topics.isAcceptableOrUnknown(data['topics']!, _topicsMeta));
    }
    if (data.containsKey('emotion')) {
      context.handle(_emotionMeta,
          emotion.isAcceptableOrUnknown(data['emotion']!, _emotionMeta));
    }
    if (data.containsKey('importance')) {
      context.handle(
          _importanceMeta,
          importance.isAcceptableOrUnknown(
              data['importance']!, _importanceMeta));
    }
    if (data.containsKey('summary')) {
      context.handle(_summaryMeta,
          summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta));
    }
    if (data.containsKey('keywords')) {
      context.handle(_keywordsMeta,
          keywords.isAcceptableOrUnknown(data['keywords']!, _keywordsMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {memoryId};
  @override
  MemoryMeta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemoryMeta(
      memoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}memory_id'])!,
      people: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}people']),
      places: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}places']),
      activities: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}activities']),
      topics: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}topics']),
      emotion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}emotion']),
      importance: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}importance']),
      summary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}summary']),
      keywords: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}keywords']),
    );
  }

  @override
  $MemoryMetasTable createAlias(String alias) {
    return $MemoryMetasTable(attachedDatabase, alias);
  }
}

class MemoryMeta extends DataClass implements Insertable<MemoryMeta> {
  /// Foreign key → memories.id. Cascade deletes keep DB consistent.
  final String memoryId;

  /// JSON array: ["Rahul", "Mom"]
  final String? people;

  /// JSON array: ["San Diego", "Beach"]
  final String? places;

  /// JSON array: ["Dinner", "Walking"]
  final String? activities;

  /// JSON array: ["Career", "Relationships"]
  final String? topics;

  /// Single string: "Happy"
  final String? emotion;

  /// One sentence why this memory matters.
  final String? importance;

  /// AI-generated 1-2 sentence summary.
  final String? summary;

  /// JSON array of search keywords.
  final String? keywords;
  const MemoryMeta(
      {required this.memoryId,
      this.people,
      this.places,
      this.activities,
      this.topics,
      this.emotion,
      this.importance,
      this.summary,
      this.keywords});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['memory_id'] = Variable<String>(memoryId);
    if (!nullToAbsent || people != null) {
      map['people'] = Variable<String>(people);
    }
    if (!nullToAbsent || places != null) {
      map['places'] = Variable<String>(places);
    }
    if (!nullToAbsent || activities != null) {
      map['activities'] = Variable<String>(activities);
    }
    if (!nullToAbsent || topics != null) {
      map['topics'] = Variable<String>(topics);
    }
    if (!nullToAbsent || emotion != null) {
      map['emotion'] = Variable<String>(emotion);
    }
    if (!nullToAbsent || importance != null) {
      map['importance'] = Variable<String>(importance);
    }
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    if (!nullToAbsent || keywords != null) {
      map['keywords'] = Variable<String>(keywords);
    }
    return map;
  }

  MemoryMetasCompanion toCompanion(bool nullToAbsent) {
    return MemoryMetasCompanion(
      memoryId: Value(memoryId),
      people:
          people == null && nullToAbsent ? const Value.absent() : Value(people),
      places:
          places == null && nullToAbsent ? const Value.absent() : Value(places),
      activities: activities == null && nullToAbsent
          ? const Value.absent()
          : Value(activities),
      topics:
          topics == null && nullToAbsent ? const Value.absent() : Value(topics),
      emotion: emotion == null && nullToAbsent
          ? const Value.absent()
          : Value(emotion),
      importance: importance == null && nullToAbsent
          ? const Value.absent()
          : Value(importance),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
      keywords: keywords == null && nullToAbsent
          ? const Value.absent()
          : Value(keywords),
    );
  }

  factory MemoryMeta.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemoryMeta(
      memoryId: serializer.fromJson<String>(json['memoryId']),
      people: serializer.fromJson<String?>(json['people']),
      places: serializer.fromJson<String?>(json['places']),
      activities: serializer.fromJson<String?>(json['activities']),
      topics: serializer.fromJson<String?>(json['topics']),
      emotion: serializer.fromJson<String?>(json['emotion']),
      importance: serializer.fromJson<String?>(json['importance']),
      summary: serializer.fromJson<String?>(json['summary']),
      keywords: serializer.fromJson<String?>(json['keywords']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'memoryId': serializer.toJson<String>(memoryId),
      'people': serializer.toJson<String?>(people),
      'places': serializer.toJson<String?>(places),
      'activities': serializer.toJson<String?>(activities),
      'topics': serializer.toJson<String?>(topics),
      'emotion': serializer.toJson<String?>(emotion),
      'importance': serializer.toJson<String?>(importance),
      'summary': serializer.toJson<String?>(summary),
      'keywords': serializer.toJson<String?>(keywords),
    };
  }

  MemoryMeta copyWith(
          {String? memoryId,
          Value<String?> people = const Value.absent(),
          Value<String?> places = const Value.absent(),
          Value<String?> activities = const Value.absent(),
          Value<String?> topics = const Value.absent(),
          Value<String?> emotion = const Value.absent(),
          Value<String?> importance = const Value.absent(),
          Value<String?> summary = const Value.absent(),
          Value<String?> keywords = const Value.absent()}) =>
      MemoryMeta(
        memoryId: memoryId ?? this.memoryId,
        people: people.present ? people.value : this.people,
        places: places.present ? places.value : this.places,
        activities: activities.present ? activities.value : this.activities,
        topics: topics.present ? topics.value : this.topics,
        emotion: emotion.present ? emotion.value : this.emotion,
        importance: importance.present ? importance.value : this.importance,
        summary: summary.present ? summary.value : this.summary,
        keywords: keywords.present ? keywords.value : this.keywords,
      );
  MemoryMeta copyWithCompanion(MemoryMetasCompanion data) {
    return MemoryMeta(
      memoryId: data.memoryId.present ? data.memoryId.value : this.memoryId,
      people: data.people.present ? data.people.value : this.people,
      places: data.places.present ? data.places.value : this.places,
      activities:
          data.activities.present ? data.activities.value : this.activities,
      topics: data.topics.present ? data.topics.value : this.topics,
      emotion: data.emotion.present ? data.emotion.value : this.emotion,
      importance:
          data.importance.present ? data.importance.value : this.importance,
      summary: data.summary.present ? data.summary.value : this.summary,
      keywords: data.keywords.present ? data.keywords.value : this.keywords,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemoryMeta(')
          ..write('memoryId: $memoryId, ')
          ..write('people: $people, ')
          ..write('places: $places, ')
          ..write('activities: $activities, ')
          ..write('topics: $topics, ')
          ..write('emotion: $emotion, ')
          ..write('importance: $importance, ')
          ..write('summary: $summary, ')
          ..write('keywords: $keywords')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(memoryId, people, places, activities, topics,
      emotion, importance, summary, keywords);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemoryMeta &&
          other.memoryId == this.memoryId &&
          other.people == this.people &&
          other.places == this.places &&
          other.activities == this.activities &&
          other.topics == this.topics &&
          other.emotion == this.emotion &&
          other.importance == this.importance &&
          other.summary == this.summary &&
          other.keywords == this.keywords);
}

class MemoryMetasCompanion extends UpdateCompanion<MemoryMeta> {
  final Value<String> memoryId;
  final Value<String?> people;
  final Value<String?> places;
  final Value<String?> activities;
  final Value<String?> topics;
  final Value<String?> emotion;
  final Value<String?> importance;
  final Value<String?> summary;
  final Value<String?> keywords;
  final Value<int> rowid;
  const MemoryMetasCompanion({
    this.memoryId = const Value.absent(),
    this.people = const Value.absent(),
    this.places = const Value.absent(),
    this.activities = const Value.absent(),
    this.topics = const Value.absent(),
    this.emotion = const Value.absent(),
    this.importance = const Value.absent(),
    this.summary = const Value.absent(),
    this.keywords = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemoryMetasCompanion.insert({
    required String memoryId,
    this.people = const Value.absent(),
    this.places = const Value.absent(),
    this.activities = const Value.absent(),
    this.topics = const Value.absent(),
    this.emotion = const Value.absent(),
    this.importance = const Value.absent(),
    this.summary = const Value.absent(),
    this.keywords = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : memoryId = Value(memoryId);
  static Insertable<MemoryMeta> custom({
    Expression<String>? memoryId,
    Expression<String>? people,
    Expression<String>? places,
    Expression<String>? activities,
    Expression<String>? topics,
    Expression<String>? emotion,
    Expression<String>? importance,
    Expression<String>? summary,
    Expression<String>? keywords,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (memoryId != null) 'memory_id': memoryId,
      if (people != null) 'people': people,
      if (places != null) 'places': places,
      if (activities != null) 'activities': activities,
      if (topics != null) 'topics': topics,
      if (emotion != null) 'emotion': emotion,
      if (importance != null) 'importance': importance,
      if (summary != null) 'summary': summary,
      if (keywords != null) 'keywords': keywords,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemoryMetasCompanion copyWith(
      {Value<String>? memoryId,
      Value<String?>? people,
      Value<String?>? places,
      Value<String?>? activities,
      Value<String?>? topics,
      Value<String?>? emotion,
      Value<String?>? importance,
      Value<String?>? summary,
      Value<String?>? keywords,
      Value<int>? rowid}) {
    return MemoryMetasCompanion(
      memoryId: memoryId ?? this.memoryId,
      people: people ?? this.people,
      places: places ?? this.places,
      activities: activities ?? this.activities,
      topics: topics ?? this.topics,
      emotion: emotion ?? this.emotion,
      importance: importance ?? this.importance,
      summary: summary ?? this.summary,
      keywords: keywords ?? this.keywords,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (memoryId.present) {
      map['memory_id'] = Variable<String>(memoryId.value);
    }
    if (people.present) {
      map['people'] = Variable<String>(people.value);
    }
    if (places.present) {
      map['places'] = Variable<String>(places.value);
    }
    if (activities.present) {
      map['activities'] = Variable<String>(activities.value);
    }
    if (topics.present) {
      map['topics'] = Variable<String>(topics.value);
    }
    if (emotion.present) {
      map['emotion'] = Variable<String>(emotion.value);
    }
    if (importance.present) {
      map['importance'] = Variable<String>(importance.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (keywords.present) {
      map['keywords'] = Variable<String>(keywords.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemoryMetasCompanion(')
          ..write('memoryId: $memoryId, ')
          ..write('people: $people, ')
          ..write('places: $places, ')
          ..write('activities: $activities, ')
          ..write('topics: $topics, ')
          ..write('emotion: $emotion, ')
          ..write('importance: $importance, ')
          ..write('summary: $summary, ')
          ..write('keywords: $keywords, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhotosTable extends Photos with TableInfo<$PhotosTable, Photo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _memoryIdMeta =
      const VerificationMeta('memoryId');
  @override
  late final GeneratedColumn<String> memoryId = GeneratedColumn<String>(
      'memory_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES memories (id)'));
  static const VerificationMeta _filePathMeta =
      const VerificationMeta('filePath');
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
      'file_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, memoryId, filePath];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photos';
  @override
  VerificationContext validateIntegrity(Insertable<Photo> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('memory_id')) {
      context.handle(_memoryIdMeta,
          memoryId.isAcceptableOrUnknown(data['memory_id']!, _memoryIdMeta));
    } else if (isInserting) {
      context.missing(_memoryIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(_filePathMeta,
          filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta));
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Photo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Photo(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      memoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}memory_id'])!,
      filePath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_path'])!,
    );
  }

  @override
  $PhotosTable createAlias(String alias) {
    return $PhotosTable(attachedDatabase, alias);
  }
}

class Photo extends DataClass implements Insertable<Photo> {
  /// UUID v4 primary key.
  final String id;

  /// Foreign key → memories.id. Cascade delete removes photo record with memory.
  final String memoryId;

  /// Absolute path to the photo file on the local filesystem.
  final String filePath;
  const Photo(
      {required this.id, required this.memoryId, required this.filePath});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['memory_id'] = Variable<String>(memoryId);
    map['file_path'] = Variable<String>(filePath);
    return map;
  }

  PhotosCompanion toCompanion(bool nullToAbsent) {
    return PhotosCompanion(
      id: Value(id),
      memoryId: Value(memoryId),
      filePath: Value(filePath),
    );
  }

  factory Photo.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Photo(
      id: serializer.fromJson<String>(json['id']),
      memoryId: serializer.fromJson<String>(json['memoryId']),
      filePath: serializer.fromJson<String>(json['filePath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'memoryId': serializer.toJson<String>(memoryId),
      'filePath': serializer.toJson<String>(filePath),
    };
  }

  Photo copyWith({String? id, String? memoryId, String? filePath}) => Photo(
        id: id ?? this.id,
        memoryId: memoryId ?? this.memoryId,
        filePath: filePath ?? this.filePath,
      );
  Photo copyWithCompanion(PhotosCompanion data) {
    return Photo(
      id: data.id.present ? data.id.value : this.id,
      memoryId: data.memoryId.present ? data.memoryId.value : this.memoryId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Photo(')
          ..write('id: $id, ')
          ..write('memoryId: $memoryId, ')
          ..write('filePath: $filePath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, memoryId, filePath);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Photo &&
          other.id == this.id &&
          other.memoryId == this.memoryId &&
          other.filePath == this.filePath);
}

class PhotosCompanion extends UpdateCompanion<Photo> {
  final Value<String> id;
  final Value<String> memoryId;
  final Value<String> filePath;
  final Value<int> rowid;
  const PhotosCompanion({
    this.id = const Value.absent(),
    this.memoryId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhotosCompanion.insert({
    required String id,
    required String memoryId,
    required String filePath,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        memoryId = Value(memoryId),
        filePath = Value(filePath);
  static Insertable<Photo> custom({
    Expression<String>? id,
    Expression<String>? memoryId,
    Expression<String>? filePath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memoryId != null) 'memory_id': memoryId,
      if (filePath != null) 'file_path': filePath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhotosCompanion copyWith(
      {Value<String>? id,
      Value<String>? memoryId,
      Value<String>? filePath,
      Value<int>? rowid}) {
    return PhotosCompanion(
      id: id ?? this.id,
      memoryId: memoryId ?? this.memoryId,
      filePath: filePath ?? this.filePath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (memoryId.present) {
      map['memory_id'] = Variable<String>(memoryId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotosCompanion(')
          ..write('id: $id, ')
          ..write('memoryId: $memoryId, ')
          ..write('filePath: $filePath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MemoriesTable memories = $MemoriesTable(this);
  late final $MemoryMetasTable memoryMetas = $MemoryMetasTable(this);
  late final $PhotosTable photos = $PhotosTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [memories, memoryMetas, photos];
}

typedef $$MemoriesTableCreateCompanionBuilder = MemoriesCompanion Function({
  required String id,
  required String rawText,
  required int createdAt,
  Value<int?> updatedAt,
  Value<int> rowid,
});
typedef $$MemoriesTableUpdateCompanionBuilder = MemoriesCompanion Function({
  Value<String> id,
  Value<String> rawText,
  Value<int> createdAt,
  Value<int?> updatedAt,
  Value<int> rowid,
});

final class $$MemoriesTableReferences
    extends BaseReferences<_$AppDatabase, $MemoriesTable, Memory> {
  $$MemoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MemoryMetasTable, List<MemoryMeta>>
      _memoryMetasRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.memoryMetas,
          aliasName:
              $_aliasNameGenerator(db.memories.id, db.memoryMetas.memoryId));

  $$MemoryMetasTableProcessedTableManager get memoryMetasRefs {
    final manager = $$MemoryMetasTableTableManager($_db, $_db.memoryMetas)
        .filter((f) => f.memoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_memoryMetasRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PhotosTable, List<Photo>> _photosRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.photos,
          aliasName: $_aliasNameGenerator(db.memories.id, db.photos.memoryId));

  $$PhotosTableProcessedTableManager get photosRefs {
    final manager = $$PhotosTableTableManager($_db, $_db.photos)
        .filter((f) => f.memoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_photosRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MemoriesTableFilterComposer
    extends Composer<_$AppDatabase, $MemoriesTable> {
  $$MemoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rawText => $composableBuilder(
      column: $table.rawText, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> memoryMetasRefs(
      Expression<bool> Function($$MemoryMetasTableFilterComposer f) f) {
    final $$MemoryMetasTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.memoryMetas,
        getReferencedColumn: (t) => t.memoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemoryMetasTableFilterComposer(
              $db: $db,
              $table: $db.memoryMetas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> photosRefs(
      Expression<bool> Function($$PhotosTableFilterComposer f) f) {
    final $$PhotosTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.photos,
        getReferencedColumn: (t) => t.memoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PhotosTableFilterComposer(
              $db: $db,
              $table: $db.photos,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MemoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MemoriesTable> {
  $$MemoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rawText => $composableBuilder(
      column: $table.rawText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$MemoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemoriesTable> {
  $$MemoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> memoryMetasRefs<T extends Object>(
      Expression<T> Function($$MemoryMetasTableAnnotationComposer a) f) {
    final $$MemoryMetasTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.memoryMetas,
        getReferencedColumn: (t) => t.memoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemoryMetasTableAnnotationComposer(
              $db: $db,
              $table: $db.memoryMetas,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> photosRefs<T extends Object>(
      Expression<T> Function($$PhotosTableAnnotationComposer a) f) {
    final $$PhotosTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.photos,
        getReferencedColumn: (t) => t.memoryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PhotosTableAnnotationComposer(
              $db: $db,
              $table: $db.photos,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MemoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MemoriesTable,
    Memory,
    $$MemoriesTableFilterComposer,
    $$MemoriesTableOrderingComposer,
    $$MemoriesTableAnnotationComposer,
    $$MemoriesTableCreateCompanionBuilder,
    $$MemoriesTableUpdateCompanionBuilder,
    (Memory, $$MemoriesTableReferences),
    Memory,
    PrefetchHooks Function({bool memoryMetasRefs, bool photosRefs})> {
  $$MemoriesTableTableManager(_$AppDatabase db, $MemoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> rawText = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MemoriesCompanion(
            id: id,
            rawText: rawText,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String rawText,
            required int createdAt,
            Value<int?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MemoriesCompanion.insert(
            id: id,
            rawText: rawText,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$MemoriesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {memoryMetasRefs = false, photosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (memoryMetasRefs) db.memoryMetas,
                if (photosRefs) db.photos
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (memoryMetasRefs)
                    await $_getPrefetchedData<Memory, $MemoriesTable,
                            MemoryMeta>(
                        currentTable: table,
                        referencedTable:
                            $$MemoriesTableReferences._memoryMetasRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MemoriesTableReferences(db, table, p0)
                                .memoryMetasRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.memoryId == item.id),
                        typedResults: items),
                  if (photosRefs)
                    await $_getPrefetchedData<Memory, $MemoriesTable, Photo>(
                        currentTable: table,
                        referencedTable:
                            $$MemoriesTableReferences._photosRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MemoriesTableReferences(db, table, p0).photosRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.memoryId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$MemoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MemoriesTable,
    Memory,
    $$MemoriesTableFilterComposer,
    $$MemoriesTableOrderingComposer,
    $$MemoriesTableAnnotationComposer,
    $$MemoriesTableCreateCompanionBuilder,
    $$MemoriesTableUpdateCompanionBuilder,
    (Memory, $$MemoriesTableReferences),
    Memory,
    PrefetchHooks Function({bool memoryMetasRefs, bool photosRefs})>;
typedef $$MemoryMetasTableCreateCompanionBuilder = MemoryMetasCompanion
    Function({
  required String memoryId,
  Value<String?> people,
  Value<String?> places,
  Value<String?> activities,
  Value<String?> topics,
  Value<String?> emotion,
  Value<String?> importance,
  Value<String?> summary,
  Value<String?> keywords,
  Value<int> rowid,
});
typedef $$MemoryMetasTableUpdateCompanionBuilder = MemoryMetasCompanion
    Function({
  Value<String> memoryId,
  Value<String?> people,
  Value<String?> places,
  Value<String?> activities,
  Value<String?> topics,
  Value<String?> emotion,
  Value<String?> importance,
  Value<String?> summary,
  Value<String?> keywords,
  Value<int> rowid,
});

final class $$MemoryMetasTableReferences
    extends BaseReferences<_$AppDatabase, $MemoryMetasTable, MemoryMeta> {
  $$MemoryMetasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MemoriesTable _memoryIdTable(_$AppDatabase db) =>
      db.memories.createAlias(
          $_aliasNameGenerator(db.memoryMetas.memoryId, db.memories.id));

  $$MemoriesTableProcessedTableManager get memoryId {
    final $_column = $_itemColumn<String>('memory_id')!;

    final manager = $$MemoriesTableTableManager($_db, $_db.memories)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MemoryMetasTableFilterComposer
    extends Composer<_$AppDatabase, $MemoryMetasTable> {
  $$MemoryMetasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get people => $composableBuilder(
      column: $table.people, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get places => $composableBuilder(
      column: $table.places, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get activities => $composableBuilder(
      column: $table.activities, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get topics => $composableBuilder(
      column: $table.topics, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get emotion => $composableBuilder(
      column: $table.emotion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get importance => $composableBuilder(
      column: $table.importance, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get keywords => $composableBuilder(
      column: $table.keywords, builder: (column) => ColumnFilters(column));

  $$MemoriesTableFilterComposer get memoryId {
    final $$MemoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memoryId,
        referencedTable: $db.memories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemoriesTableFilterComposer(
              $db: $db,
              $table: $db.memories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MemoryMetasTableOrderingComposer
    extends Composer<_$AppDatabase, $MemoryMetasTable> {
  $$MemoryMetasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get people => $composableBuilder(
      column: $table.people, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get places => $composableBuilder(
      column: $table.places, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get activities => $composableBuilder(
      column: $table.activities, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get topics => $composableBuilder(
      column: $table.topics, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get emotion => $composableBuilder(
      column: $table.emotion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get importance => $composableBuilder(
      column: $table.importance, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get keywords => $composableBuilder(
      column: $table.keywords, builder: (column) => ColumnOrderings(column));

  $$MemoriesTableOrderingComposer get memoryId {
    final $$MemoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memoryId,
        referencedTable: $db.memories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemoriesTableOrderingComposer(
              $db: $db,
              $table: $db.memories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MemoryMetasTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemoryMetasTable> {
  $$MemoryMetasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get people =>
      $composableBuilder(column: $table.people, builder: (column) => column);

  GeneratedColumn<String> get places =>
      $composableBuilder(column: $table.places, builder: (column) => column);

  GeneratedColumn<String> get activities => $composableBuilder(
      column: $table.activities, builder: (column) => column);

  GeneratedColumn<String> get topics =>
      $composableBuilder(column: $table.topics, builder: (column) => column);

  GeneratedColumn<String> get emotion =>
      $composableBuilder(column: $table.emotion, builder: (column) => column);

  GeneratedColumn<String> get importance => $composableBuilder(
      column: $table.importance, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get keywords =>
      $composableBuilder(column: $table.keywords, builder: (column) => column);

  $$MemoriesTableAnnotationComposer get memoryId {
    final $$MemoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memoryId,
        referencedTable: $db.memories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.memories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MemoryMetasTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MemoryMetasTable,
    MemoryMeta,
    $$MemoryMetasTableFilterComposer,
    $$MemoryMetasTableOrderingComposer,
    $$MemoryMetasTableAnnotationComposer,
    $$MemoryMetasTableCreateCompanionBuilder,
    $$MemoryMetasTableUpdateCompanionBuilder,
    (MemoryMeta, $$MemoryMetasTableReferences),
    MemoryMeta,
    PrefetchHooks Function({bool memoryId})> {
  $$MemoryMetasTableTableManager(_$AppDatabase db, $MemoryMetasTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemoryMetasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemoryMetasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemoryMetasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> memoryId = const Value.absent(),
            Value<String?> people = const Value.absent(),
            Value<String?> places = const Value.absent(),
            Value<String?> activities = const Value.absent(),
            Value<String?> topics = const Value.absent(),
            Value<String?> emotion = const Value.absent(),
            Value<String?> importance = const Value.absent(),
            Value<String?> summary = const Value.absent(),
            Value<String?> keywords = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MemoryMetasCompanion(
            memoryId: memoryId,
            people: people,
            places: places,
            activities: activities,
            topics: topics,
            emotion: emotion,
            importance: importance,
            summary: summary,
            keywords: keywords,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String memoryId,
            Value<String?> people = const Value.absent(),
            Value<String?> places = const Value.absent(),
            Value<String?> activities = const Value.absent(),
            Value<String?> topics = const Value.absent(),
            Value<String?> emotion = const Value.absent(),
            Value<String?> importance = const Value.absent(),
            Value<String?> summary = const Value.absent(),
            Value<String?> keywords = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MemoryMetasCompanion.insert(
            memoryId: memoryId,
            people: people,
            places: places,
            activities: activities,
            topics: topics,
            emotion: emotion,
            importance: importance,
            summary: summary,
            keywords: keywords,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MemoryMetasTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({memoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (memoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.memoryId,
                    referencedTable:
                        $$MemoryMetasTableReferences._memoryIdTable(db),
                    referencedColumn:
                        $$MemoryMetasTableReferences._memoryIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$MemoryMetasTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MemoryMetasTable,
    MemoryMeta,
    $$MemoryMetasTableFilterComposer,
    $$MemoryMetasTableOrderingComposer,
    $$MemoryMetasTableAnnotationComposer,
    $$MemoryMetasTableCreateCompanionBuilder,
    $$MemoryMetasTableUpdateCompanionBuilder,
    (MemoryMeta, $$MemoryMetasTableReferences),
    MemoryMeta,
    PrefetchHooks Function({bool memoryId})>;
typedef $$PhotosTableCreateCompanionBuilder = PhotosCompanion Function({
  required String id,
  required String memoryId,
  required String filePath,
  Value<int> rowid,
});
typedef $$PhotosTableUpdateCompanionBuilder = PhotosCompanion Function({
  Value<String> id,
  Value<String> memoryId,
  Value<String> filePath,
  Value<int> rowid,
});

final class $$PhotosTableReferences
    extends BaseReferences<_$AppDatabase, $PhotosTable, Photo> {
  $$PhotosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MemoriesTable _memoryIdTable(_$AppDatabase db) => db.memories
      .createAlias($_aliasNameGenerator(db.photos.memoryId, db.memories.id));

  $$MemoriesTableProcessedTableManager get memoryId {
    final $_column = $_itemColumn<String>('memory_id')!;

    final manager = $$MemoriesTableTableManager($_db, $_db.memories)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PhotosTableFilterComposer
    extends Composer<_$AppDatabase, $PhotosTable> {
  $$PhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnFilters(column));

  $$MemoriesTableFilterComposer get memoryId {
    final $$MemoriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memoryId,
        referencedTable: $db.memories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemoriesTableFilterComposer(
              $db: $db,
              $table: $db.memories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $PhotosTable> {
  $$PhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnOrderings(column));

  $$MemoriesTableOrderingComposer get memoryId {
    final $$MemoriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memoryId,
        referencedTable: $db.memories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemoriesTableOrderingComposer(
              $db: $db,
              $table: $db.memories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PhotosTable> {
  $$PhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  $$MemoriesTableAnnotationComposer get memoryId {
    final $$MemoriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memoryId,
        referencedTable: $db.memories,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemoriesTableAnnotationComposer(
              $db: $db,
              $table: $db.memories,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PhotosTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PhotosTable,
    Photo,
    $$PhotosTableFilterComposer,
    $$PhotosTableOrderingComposer,
    $$PhotosTableAnnotationComposer,
    $$PhotosTableCreateCompanionBuilder,
    $$PhotosTableUpdateCompanionBuilder,
    (Photo, $$PhotosTableReferences),
    Photo,
    PrefetchHooks Function({bool memoryId})> {
  $$PhotosTableTableManager(_$AppDatabase db, $PhotosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> memoryId = const Value.absent(),
            Value<String> filePath = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PhotosCompanion(
            id: id,
            memoryId: memoryId,
            filePath: filePath,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String memoryId,
            required String filePath,
            Value<int> rowid = const Value.absent(),
          }) =>
              PhotosCompanion.insert(
            id: id,
            memoryId: memoryId,
            filePath: filePath,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$PhotosTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({memoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (memoryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.memoryId,
                    referencedTable: $$PhotosTableReferences._memoryIdTable(db),
                    referencedColumn:
                        $$PhotosTableReferences._memoryIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PhotosTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PhotosTable,
    Photo,
    $$PhotosTableFilterComposer,
    $$PhotosTableOrderingComposer,
    $$PhotosTableAnnotationComposer,
    $$PhotosTableCreateCompanionBuilder,
    $$PhotosTableUpdateCompanionBuilder,
    (Photo, $$PhotosTableReferences),
    Photo,
    PrefetchHooks Function({bool memoryId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MemoriesTableTableManager get memories =>
      $$MemoriesTableTableManager(_db, _db.memories);
  $$MemoryMetasTableTableManager get memoryMetas =>
      $$MemoryMetasTableTableManager(_db, _db.memoryMetas);
  $$PhotosTableTableManager get photos =>
      $$PhotosTableTableManager(_db, _db.photos);
}
