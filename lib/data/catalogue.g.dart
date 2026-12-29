// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalogue.dart';

// ignore_for_file: type=lint
class $PuzzlesTable extends Puzzles
    with TableInfo<$PuzzlesTable, PuzzleRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PuzzlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PuzzleTopic, String> topic =
      GeneratedColumn<String>(
        'topic',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PuzzleTopic>($PuzzlesTable.$convertertopic);
  static const VerificationMeta _setupFenMeta = const VerificationMeta(
    'setupFen',
  );
  @override
  late final GeneratedColumn<String> setupFen = GeneratedColumn<String>(
    'setup_fen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movesMeta = const VerificationMeta('moves');
  @override
  late final GeneratedColumn<String> moves = GeneratedColumn<String>(
    'moves',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _themesMeta = const VerificationMeta('themes');
  @override
  late final GeneratedColumn<String> themes = GeneratedColumn<String>(
    'themes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    topic,
    setupFen,
    moves,
    rating,
    themes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'puzzles';
  @override
  VerificationContext validateIntegrity(
    Insertable<PuzzleRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('setup_fen')) {
      context.handle(
        _setupFenMeta,
        setupFen.isAcceptableOrUnknown(data['setup_fen']!, _setupFenMeta),
      );
    } else if (isInserting) {
      context.missing(_setupFenMeta);
    }
    if (data.containsKey('moves')) {
      context.handle(
        _movesMeta,
        moves.isAcceptableOrUnknown(data['moves']!, _movesMeta),
      );
    } else if (isInserting) {
      context.missing(_movesMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('themes')) {
      context.handle(
        _themesMeta,
        themes.isAcceptableOrUnknown(data['themes']!, _themesMeta),
      );
    } else if (isInserting) {
      context.missing(_themesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PuzzleRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PuzzleRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      topic: $PuzzlesTable.$convertertopic.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}topic'],
        )!,
      ),
      setupFen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setup_fen'],
      )!,
      moves: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moves'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      themes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}themes'],
      )!,
    );
  }

  @override
  $PuzzlesTable createAlias(String alias) {
    return $PuzzlesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PuzzleTopic, String, String> $convertertopic =
      const EnumNameConverter<PuzzleTopic>(PuzzleTopic.values);
}

class PuzzleRecord extends DataClass implements Insertable<PuzzleRecord> {
  final String id;
  final PuzzleTopic topic;
  final String setupFen;

  /// Space-separated, as in the Lichess database.
  final String moves;
  final int rating;
  final String themes;
  const PuzzleRecord({
    required this.id,
    required this.topic,
    required this.setupFen,
    required this.moves,
    required this.rating,
    required this.themes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['topic'] = Variable<String>(
        $PuzzlesTable.$convertertopic.toSql(topic),
      );
    }
    map['setup_fen'] = Variable<String>(setupFen);
    map['moves'] = Variable<String>(moves);
    map['rating'] = Variable<int>(rating);
    map['themes'] = Variable<String>(themes);
    return map;
  }

  PuzzlesCompanion toCompanion(bool nullToAbsent) {
    return PuzzlesCompanion(
      id: Value(id),
      topic: Value(topic),
      setupFen: Value(setupFen),
      moves: Value(moves),
      rating: Value(rating),
      themes: Value(themes),
    );
  }

  factory PuzzleRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PuzzleRecord(
      id: serializer.fromJson<String>(json['id']),
      topic: $PuzzlesTable.$convertertopic.fromJson(
        serializer.fromJson<String>(json['topic']),
      ),
      setupFen: serializer.fromJson<String>(json['setupFen']),
      moves: serializer.fromJson<String>(json['moves']),
      rating: serializer.fromJson<int>(json['rating']),
      themes: serializer.fromJson<String>(json['themes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'topic': serializer.toJson<String>(
        $PuzzlesTable.$convertertopic.toJson(topic),
      ),
      'setupFen': serializer.toJson<String>(setupFen),
      'moves': serializer.toJson<String>(moves),
      'rating': serializer.toJson<int>(rating),
      'themes': serializer.toJson<String>(themes),
    };
  }

  PuzzleRecord copyWith({
    String? id,
    PuzzleTopic? topic,
    String? setupFen,
    String? moves,
    int? rating,
    String? themes,
  }) => PuzzleRecord(
    id: id ?? this.id,
    topic: topic ?? this.topic,
    setupFen: setupFen ?? this.setupFen,
    moves: moves ?? this.moves,
    rating: rating ?? this.rating,
    themes: themes ?? this.themes,
  );
  PuzzleRecord copyWithCompanion(PuzzlesCompanion data) {
    return PuzzleRecord(
      id: data.id.present ? data.id.value : this.id,
      topic: data.topic.present ? data.topic.value : this.topic,
      setupFen: data.setupFen.present ? data.setupFen.value : this.setupFen,
      moves: data.moves.present ? data.moves.value : this.moves,
      rating: data.rating.present ? data.rating.value : this.rating,
      themes: data.themes.present ? data.themes.value : this.themes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PuzzleRecord(')
          ..write('id: $id, ')
          ..write('topic: $topic, ')
          ..write('setupFen: $setupFen, ')
          ..write('moves: $moves, ')
          ..write('rating: $rating, ')
          ..write('themes: $themes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, topic, setupFen, moves, rating, themes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PuzzleRecord &&
          other.id == this.id &&
          other.topic == this.topic &&
          other.setupFen == this.setupFen &&
          other.moves == this.moves &&
          other.rating == this.rating &&
          other.themes == this.themes);
}

class PuzzlesCompanion extends UpdateCompanion<PuzzleRecord> {
  final Value<String> id;
  final Value<PuzzleTopic> topic;
  final Value<String> setupFen;
  final Value<String> moves;
  final Value<int> rating;
  final Value<String> themes;
  final Value<int> rowid;
  const PuzzlesCompanion({
    this.id = const Value.absent(),
    this.topic = const Value.absent(),
    this.setupFen = const Value.absent(),
    this.moves = const Value.absent(),
    this.rating = const Value.absent(),
    this.themes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PuzzlesCompanion.insert({
    required String id,
    required PuzzleTopic topic,
    required String setupFen,
    required String moves,
    required int rating,
    required String themes,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       topic = Value(topic),
       setupFen = Value(setupFen),
       moves = Value(moves),
       rating = Value(rating),
       themes = Value(themes);
  static Insertable<PuzzleRecord> custom({
    Expression<String>? id,
    Expression<String>? topic,
    Expression<String>? setupFen,
    Expression<String>? moves,
    Expression<int>? rating,
    Expression<String>? themes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (topic != null) 'topic': topic,
      if (setupFen != null) 'setup_fen': setupFen,
      if (moves != null) 'moves': moves,
      if (rating != null) 'rating': rating,
      if (themes != null) 'themes': themes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PuzzlesCompanion copyWith({
    Value<String>? id,
    Value<PuzzleTopic>? topic,
    Value<String>? setupFen,
    Value<String>? moves,
    Value<int>? rating,
    Value<String>? themes,
    Value<int>? rowid,
  }) {
    return PuzzlesCompanion(
      id: id ?? this.id,
      topic: topic ?? this.topic,
      setupFen: setupFen ?? this.setupFen,
      moves: moves ?? this.moves,
      rating: rating ?? this.rating,
      themes: themes ?? this.themes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(
        $PuzzlesTable.$convertertopic.toSql(topic.value),
      );
    }
    if (setupFen.present) {
      map['setup_fen'] = Variable<String>(setupFen.value);
    }
    if (moves.present) {
      map['moves'] = Variable<String>(moves.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (themes.present) {
      map['themes'] = Variable<String>(themes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PuzzlesCompanion(')
          ..write('id: $id, ')
          ..write('topic: $topic, ')
          ..write('setupFen: $setupFen, ')
          ..write('moves: $moves, ')
          ..write('rating: $rating, ')
          ..write('themes: $themes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrainerLessonsTable extends TrainerLessons
    with TableInfo<$TrainerLessonsTable, TrainerRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainerLessonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TrainerStage, String> stage =
      GeneratedColumn<String>(
        'stage',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TrainerStage>($TrainerLessonsTable.$converterstage);
  @override
  late final GeneratedColumnWithTypeConverter<TrainerType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TrainerType>($TrainerLessonsTable.$convertertype);
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<int> difficulty = GeneratedColumn<int>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, stage, type, difficulty, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trainer_lessons';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrainerRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrainerRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrainerRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      stage: $TrainerLessonsTable.$converterstage.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}stage'],
        )!,
      ),
      type: $TrainerLessonsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difficulty'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $TrainerLessonsTable createAlias(String alias) {
    return $TrainerLessonsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TrainerStage, String, String> $converterstage =
      const EnumNameConverter<TrainerStage>(TrainerStage.values);
  static JsonTypeConverter2<TrainerType, String, String> $convertertype =
      const EnumNameConverter<TrainerType>(TrainerType.values);
}

class TrainerRecord extends DataClass implements Insertable<TrainerRecord> {
  final String id;
  final TrainerStage stage;
  final TrainerType type;
  final int difficulty;

  /// The rest of the lesson as JSON; see [TrainerLesson.fromJson].
  final String content;
  const TrainerRecord({
    required this.id,
    required this.stage,
    required this.type,
    required this.difficulty,
    required this.content,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['stage'] = Variable<String>(
        $TrainerLessonsTable.$converterstage.toSql(stage),
      );
    }
    {
      map['type'] = Variable<String>(
        $TrainerLessonsTable.$convertertype.toSql(type),
      );
    }
    map['difficulty'] = Variable<int>(difficulty);
    map['content'] = Variable<String>(content);
    return map;
  }

  TrainerLessonsCompanion toCompanion(bool nullToAbsent) {
    return TrainerLessonsCompanion(
      id: Value(id),
      stage: Value(stage),
      type: Value(type),
      difficulty: Value(difficulty),
      content: Value(content),
    );
  }

  factory TrainerRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrainerRecord(
      id: serializer.fromJson<String>(json['id']),
      stage: $TrainerLessonsTable.$converterstage.fromJson(
        serializer.fromJson<String>(json['stage']),
      ),
      type: $TrainerLessonsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      difficulty: serializer.fromJson<int>(json['difficulty']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'stage': serializer.toJson<String>(
        $TrainerLessonsTable.$converterstage.toJson(stage),
      ),
      'type': serializer.toJson<String>(
        $TrainerLessonsTable.$convertertype.toJson(type),
      ),
      'difficulty': serializer.toJson<int>(difficulty),
      'content': serializer.toJson<String>(content),
    };
  }

  TrainerRecord copyWith({
    String? id,
    TrainerStage? stage,
    TrainerType? type,
    int? difficulty,
    String? content,
  }) => TrainerRecord(
    id: id ?? this.id,
    stage: stage ?? this.stage,
    type: type ?? this.type,
    difficulty: difficulty ?? this.difficulty,
    content: content ?? this.content,
  );
  TrainerRecord copyWithCompanion(TrainerLessonsCompanion data) {
    return TrainerRecord(
      id: data.id.present ? data.id.value : this.id,
      stage: data.stage.present ? data.stage.value : this.stage,
      type: data.type.present ? data.type.value : this.type,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrainerRecord(')
          ..write('id: $id, ')
          ..write('stage: $stage, ')
          ..write('type: $type, ')
          ..write('difficulty: $difficulty, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, stage, type, difficulty, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrainerRecord &&
          other.id == this.id &&
          other.stage == this.stage &&
          other.type == this.type &&
          other.difficulty == this.difficulty &&
          other.content == this.content);
}

class TrainerLessonsCompanion extends UpdateCompanion<TrainerRecord> {
  final Value<String> id;
  final Value<TrainerStage> stage;
  final Value<TrainerType> type;
  final Value<int> difficulty;
  final Value<String> content;
  final Value<int> rowid;
  const TrainerLessonsCompanion({
    this.id = const Value.absent(),
    this.stage = const Value.absent(),
    this.type = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.content = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrainerLessonsCompanion.insert({
    required String id,
    required TrainerStage stage,
    required TrainerType type,
    required int difficulty,
    required String content,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       stage = Value(stage),
       type = Value(type),
       difficulty = Value(difficulty),
       content = Value(content);
  static Insertable<TrainerRecord> custom({
    Expression<String>? id,
    Expression<String>? stage,
    Expression<String>? type,
    Expression<int>? difficulty,
    Expression<String>? content,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (stage != null) 'stage': stage,
      if (type != null) 'type': type,
      if (difficulty != null) 'difficulty': difficulty,
      if (content != null) 'content': content,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrainerLessonsCompanion copyWith({
    Value<String>? id,
    Value<TrainerStage>? stage,
    Value<TrainerType>? type,
    Value<int>? difficulty,
    Value<String>? content,
    Value<int>? rowid,
  }) {
    return TrainerLessonsCompanion(
      id: id ?? this.id,
      stage: stage ?? this.stage,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      content: content ?? this.content,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(
        $TrainerLessonsTable.$converterstage.toSql(stage.value),
      );
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $TrainerLessonsTable.$convertertype.toSql(type.value),
      );
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<int>(difficulty.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrainerLessonsCompanion(')
          ..write('id: $id, ')
          ..write('stage: $stage, ')
          ..write('type: $type, ')
          ..write('difficulty: $difficulty, ')
          ..write('content: $content, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Catalogue extends GeneratedDatabase {
  _$Catalogue(QueryExecutor e) : super(e);
  $CatalogueManager get managers => $CatalogueManager(this);
  late final $PuzzlesTable puzzles = $PuzzlesTable(this);
  late final $TrainerLessonsTable trainerLessons = $TrainerLessonsTable(this);
  late final Index puzzlesByTopic = Index(
    'puzzles_by_topic',
    'CREATE INDEX puzzles_by_topic ON puzzles (topic, rating)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    puzzles,
    trainerLessons,
    puzzlesByTopic,
  ];
}

typedef $$PuzzlesTableCreateCompanionBuilder = PuzzlesCompanion Function({
  required String id,
  required PuzzleTopic topic,
  required String setupFen,
  required String moves,
  required int rating,
  required String themes,
  Value<int> rowid,
});
typedef $$PuzzlesTableUpdateCompanionBuilder = PuzzlesCompanion Function({
  Value<String> id,
  Value<PuzzleTopic> topic,
  Value<String> setupFen,
  Value<String> moves,
  Value<int> rating,
  Value<String> themes,
  Value<int> rowid,
});

class $$PuzzlesTableFilterComposer
    extends Composer<_$Catalogue, $PuzzlesTable> {
  $$PuzzlesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PuzzleTopic, PuzzleTopic, String> get topic =>
      $composableBuilder(
        column: $table.topic,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get setupFen => $composableBuilder(
    column: $table.setupFen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themes => $composableBuilder(
    column: $table.themes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PuzzlesTableOrderingComposer
    extends Composer<_$Catalogue, $PuzzlesTable> {
  $$PuzzlesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setupFen => $composableBuilder(
    column: $table.setupFen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themes => $composableBuilder(
    column: $table.themes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PuzzlesTableAnnotationComposer
    extends Composer<_$Catalogue, $PuzzlesTable> {
  $$PuzzlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PuzzleTopic, String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<String> get setupFen =>
      $composableBuilder(column: $table.setupFen, builder: (column) => column);

  GeneratedColumn<String> get moves =>
      $composableBuilder(column: $table.moves, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get themes =>
      $composableBuilder(column: $table.themes, builder: (column) => column);
}

class $$PuzzlesTableTableManager
    extends
        RootTableManager<
          _$Catalogue,
          $PuzzlesTable,
          PuzzleRecord,
          $$PuzzlesTableFilterComposer,
          $$PuzzlesTableOrderingComposer,
          $$PuzzlesTableAnnotationComposer,
          $$PuzzlesTableCreateCompanionBuilder,
          $$PuzzlesTableUpdateCompanionBuilder,
          (
            PuzzleRecord,
            BaseReferences<_$Catalogue, $PuzzlesTable, PuzzleRecord>,
          ),
          PuzzleRecord,
          PrefetchHooks Function()
        > {
  $$PuzzlesTableTableManager(_$Catalogue db, $PuzzlesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PuzzlesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PuzzlesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PuzzlesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<PuzzleTopic> topic = const Value.absent(),
                Value<String> setupFen = const Value.absent(),
                Value<String> moves = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<String> themes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PuzzlesCompanion(
                id: id,
                topic: topic,
                setupFen: setupFen,
                moves: moves,
                rating: rating,
                themes: themes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required PuzzleTopic topic,
                required String setupFen,
                required String moves,
                required int rating,
                required String themes,
                Value<int> rowid = const Value.absent(),
              }) => PuzzlesCompanion.insert(
                id: id,
                topic: topic,
                setupFen: setupFen,
                moves: moves,
                rating: rating,
                themes: themes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PuzzlesTable, PuzzleRecord>(table),
                  BaseReferences<_$Catalogue, $PuzzlesTable, PuzzleRecord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PuzzlesTableProcessedTableManager =
    ProcessedTableManager<
      _$Catalogue,
      $PuzzlesTable,
      PuzzleRecord,
      $$PuzzlesTableFilterComposer,
      $$PuzzlesTableOrderingComposer,
      $$PuzzlesTableAnnotationComposer,
      $$PuzzlesTableCreateCompanionBuilder,
      $$PuzzlesTableUpdateCompanionBuilder,
      (PuzzleRecord, BaseReferences<_$Catalogue, $PuzzlesTable, PuzzleRecord>),
      PuzzleRecord,
      PrefetchHooks Function()
    >;
typedef $$TrainerLessonsTableCreateCompanionBuilder =
    TrainerLessonsCompanion Function({
      required String id,
      required TrainerStage stage,
      required TrainerType type,
      required int difficulty,
      required String content,
      Value<int> rowid,
    });
typedef $$TrainerLessonsTableUpdateCompanionBuilder =
    TrainerLessonsCompanion Function({
      Value<String> id,
      Value<TrainerStage> stage,
      Value<TrainerType> type,
      Value<int> difficulty,
      Value<String> content,
      Value<int> rowid,
    });

class $$TrainerLessonsTableFilterComposer
    extends Composer<_$Catalogue, $TrainerLessonsTable> {
  $$TrainerLessonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TrainerStage, TrainerStage, String>
  get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<TrainerType, TrainerType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrainerLessonsTableOrderingComposer
    extends Composer<_$Catalogue, $TrainerLessonsTable> {
  $$TrainerLessonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrainerLessonsTableAnnotationComposer
    extends Composer<_$Catalogue, $TrainerLessonsTable> {
  $$TrainerLessonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TrainerStage, String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TrainerType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);
}

class $$TrainerLessonsTableTableManager
    extends
        RootTableManager<
          _$Catalogue,
          $TrainerLessonsTable,
          TrainerRecord,
          $$TrainerLessonsTableFilterComposer,
          $$TrainerLessonsTableOrderingComposer,
          $$TrainerLessonsTableAnnotationComposer,
          $$TrainerLessonsTableCreateCompanionBuilder,
          $$TrainerLessonsTableUpdateCompanionBuilder,
          (
            TrainerRecord,
            BaseReferences<_$Catalogue, $TrainerLessonsTable, TrainerRecord>,
          ),
          TrainerRecord,
          PrefetchHooks Function()
        > {
  $$TrainerLessonsTableTableManager(_$Catalogue db, $TrainerLessonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrainerLessonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrainerLessonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrainerLessonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<TrainerStage> stage = const Value.absent(),
                Value<TrainerType> type = const Value.absent(),
                Value<int> difficulty = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrainerLessonsCompanion(
                id: id,
                stage: stage,
                type: type,
                difficulty: difficulty,
                content: content,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required TrainerStage stage,
                required TrainerType type,
                required int difficulty,
                required String content,
                Value<int> rowid = const Value.absent(),
              }) => TrainerLessonsCompanion.insert(
                id: id,
                stage: stage,
                type: type,
                difficulty: difficulty,
                content: content,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrainerLessonsTable, TrainerRecord>(table),
                  BaseReferences<
                    _$Catalogue,
                    $TrainerLessonsTable,
                    TrainerRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrainerLessonsTableProcessedTableManager =
    ProcessedTableManager<
      _$Catalogue,
      $TrainerLessonsTable,
      TrainerRecord,
      $$TrainerLessonsTableFilterComposer,
      $$TrainerLessonsTableOrderingComposer,
      $$TrainerLessonsTableAnnotationComposer,
      $$TrainerLessonsTableCreateCompanionBuilder,
      $$TrainerLessonsTableUpdateCompanionBuilder,
      (
        TrainerRecord,
        BaseReferences<_$Catalogue, $TrainerLessonsTable, TrainerRecord>,
      ),
      TrainerRecord,
      PrefetchHooks Function()
    >;

class $CatalogueManager {
  final _$Catalogue _db;
  $CatalogueManager(this._db);
  $$PuzzlesTableTableManager get puzzles =>
      $$PuzzlesTableTableManager(_db, _db.puzzles);
  $$TrainerLessonsTableTableManager get trainerLessons =>
      $$TrainerLessonsTableTableManager(_db, _db.trainerLessons);
}
