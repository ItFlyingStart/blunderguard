// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AttemptsTable extends Attempts with TableInfo<$AttemptsTable, Attempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptedAtMeta = const VerificationMeta(
    'attemptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> attemptedAt = GeneratedColumn<DateTime>(
    'attempted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctFirstTryMeta = const VerificationMeta(
    'correctFirstTry',
  );
  @override
  late final GeneratedColumn<bool> correctFirstTry = GeneratedColumn<bool>(
    'correct_first_try',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("correct_first_try" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hintsUsedMeta = const VerificationMeta(
    'hintsUsed',
  );
  @override
  late final GeneratedColumn<int> hintsUsed = GeneratedColumn<int>(
    'hints_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledMeta = const VerificationMeta(
    'scheduled',
  );
  @override
  late final GeneratedColumn<bool> scheduled = GeneratedColumn<bool>(
    'scheduled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("scheduled" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    attemptedAt,
    correctFirstTry,
    hintsUsed,
    durationMs,
    scheduled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('attempted_at')) {
      context.handle(
        _attemptedAtMeta,
        attemptedAt.isAcceptableOrUnknown(
          data['attempted_at']!,
          _attemptedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attemptedAtMeta);
    }
    if (data.containsKey('correct_first_try')) {
      context.handle(
        _correctFirstTryMeta,
        correctFirstTry.isAcceptableOrUnknown(
          data['correct_first_try']!,
          _correctFirstTryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctFirstTryMeta);
    }
    if (data.containsKey('hints_used')) {
      context.handle(
        _hintsUsedMeta,
        hintsUsed.isAcceptableOrUnknown(data['hints_used']!, _hintsUsedMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('scheduled')) {
      context.handle(
        _scheduledMeta,
        scheduled.isAcceptableOrUnknown(data['scheduled']!, _scheduledMeta),
      );
    } else if (isInserting) {
      context.missing(_scheduledMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      attemptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}attempted_at'],
      )!,
      correctFirstTry: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}correct_first_try'],
      )!,
      hintsUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hints_used'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      scheduled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}scheduled'],
      )!,
    );
  }

  @override
  $AttemptsTable createAlias(String alias) {
    return $AttemptsTable(attachedDatabase, alias);
  }
}

class Attempt extends DataClass implements Insertable<Attempt> {
  final int id;
  final String cardId;
  final DateTime attemptedAt;
  final bool correctFirstTry;
  final int hintsUsed;
  final int durationMs;

  /// Whether the card was due, as opposed to extra practice.
  final bool scheduled;
  const Attempt({
    required this.id,
    required this.cardId,
    required this.attemptedAt,
    required this.correctFirstTry,
    required this.hintsUsed,
    required this.durationMs,
    required this.scheduled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_id'] = Variable<String>(cardId);
    map['attempted_at'] = Variable<DateTime>(attemptedAt);
    map['correct_first_try'] = Variable<bool>(correctFirstTry);
    map['hints_used'] = Variable<int>(hintsUsed);
    map['duration_ms'] = Variable<int>(durationMs);
    map['scheduled'] = Variable<bool>(scheduled);
    return map;
  }

  AttemptsCompanion toCompanion(bool nullToAbsent) {
    return AttemptsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      attemptedAt: Value(attemptedAt),
      correctFirstTry: Value(correctFirstTry),
      hintsUsed: Value(hintsUsed),
      durationMs: Value(durationMs),
      scheduled: Value(scheduled),
    );
  }

  factory Attempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attempt(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<String>(json['cardId']),
      attemptedAt: serializer.fromJson<DateTime>(json['attemptedAt']),
      correctFirstTry: serializer.fromJson<bool>(json['correctFirstTry']),
      hintsUsed: serializer.fromJson<int>(json['hintsUsed']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      scheduled: serializer.fromJson<bool>(json['scheduled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<String>(cardId),
      'attemptedAt': serializer.toJson<DateTime>(attemptedAt),
      'correctFirstTry': serializer.toJson<bool>(correctFirstTry),
      'hintsUsed': serializer.toJson<int>(hintsUsed),
      'durationMs': serializer.toJson<int>(durationMs),
      'scheduled': serializer.toJson<bool>(scheduled),
    };
  }

  Attempt copyWith({
    int? id,
    String? cardId,
    DateTime? attemptedAt,
    bool? correctFirstTry,
    int? hintsUsed,
    int? durationMs,
    bool? scheduled,
  }) => Attempt(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    attemptedAt: attemptedAt ?? this.attemptedAt,
    correctFirstTry: correctFirstTry ?? this.correctFirstTry,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    durationMs: durationMs ?? this.durationMs,
    scheduled: scheduled ?? this.scheduled,
  );
  Attempt copyWithCompanion(AttemptsCompanion data) {
    return Attempt(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      attemptedAt: data.attemptedAt.present
          ? data.attemptedAt.value
          : this.attemptedAt,
      correctFirstTry: data.correctFirstTry.present
          ? data.correctFirstTry.value
          : this.correctFirstTry,
      hintsUsed: data.hintsUsed.present ? data.hintsUsed.value : this.hintsUsed,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      scheduled: data.scheduled.present ? data.scheduled.value : this.scheduled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attempt(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('attemptedAt: $attemptedAt, ')
          ..write('correctFirstTry: $correctFirstTry, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('durationMs: $durationMs, ')
          ..write('scheduled: $scheduled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardId,
    attemptedAt,
    correctFirstTry,
    hintsUsed,
    durationMs,
    scheduled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attempt &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.attemptedAt == this.attemptedAt &&
          other.correctFirstTry == this.correctFirstTry &&
          other.hintsUsed == this.hintsUsed &&
          other.durationMs == this.durationMs &&
          other.scheduled == this.scheduled);
}

class AttemptsCompanion extends UpdateCompanion<Attempt> {
  final Value<int> id;
  final Value<String> cardId;
  final Value<DateTime> attemptedAt;
  final Value<bool> correctFirstTry;
  final Value<int> hintsUsed;
  final Value<int> durationMs;
  final Value<bool> scheduled;
  const AttemptsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.attemptedAt = const Value.absent(),
    this.correctFirstTry = const Value.absent(),
    this.hintsUsed = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.scheduled = const Value.absent(),
  });
  AttemptsCompanion.insert({
    this.id = const Value.absent(),
    required String cardId,
    required DateTime attemptedAt,
    required bool correctFirstTry,
    this.hintsUsed = const Value.absent(),
    required int durationMs,
    required bool scheduled,
  }) : cardId = Value(cardId),
       attemptedAt = Value(attemptedAt),
       correctFirstTry = Value(correctFirstTry),
       durationMs = Value(durationMs),
       scheduled = Value(scheduled);
  static Insertable<Attempt> custom({
    Expression<int>? id,
    Expression<String>? cardId,
    Expression<DateTime>? attemptedAt,
    Expression<bool>? correctFirstTry,
    Expression<int>? hintsUsed,
    Expression<int>? durationMs,
    Expression<bool>? scheduled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (attemptedAt != null) 'attempted_at': attemptedAt,
      if (correctFirstTry != null) 'correct_first_try': correctFirstTry,
      if (hintsUsed != null) 'hints_used': hintsUsed,
      if (durationMs != null) 'duration_ms': durationMs,
      if (scheduled != null) 'scheduled': scheduled,
    });
  }

  AttemptsCompanion copyWith({
    Value<int>? id,
    Value<String>? cardId,
    Value<DateTime>? attemptedAt,
    Value<bool>? correctFirstTry,
    Value<int>? hintsUsed,
    Value<int>? durationMs,
    Value<bool>? scheduled,
  }) {
    return AttemptsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      attemptedAt: attemptedAt ?? this.attemptedAt,
      correctFirstTry: correctFirstTry ?? this.correctFirstTry,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      durationMs: durationMs ?? this.durationMs,
      scheduled: scheduled ?? this.scheduled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (attemptedAt.present) {
      map['attempted_at'] = Variable<DateTime>(attemptedAt.value);
    }
    if (correctFirstTry.present) {
      map['correct_first_try'] = Variable<bool>(correctFirstTry.value);
    }
    if (hintsUsed.present) {
      map['hints_used'] = Variable<int>(hintsUsed.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (scheduled.present) {
      map['scheduled'] = Variable<bool>(scheduled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttemptsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('attemptedAt: $attemptedAt, ')
          ..write('correctFirstTry: $correctFirstTry, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('durationMs: $durationMs, ')
          ..write('scheduled: $scheduled')
          ..write(')'))
        .toString();
  }
}

class $ReviewsTable extends Reviews with TableInfo<$ReviewsTable, Review> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>(
        'last_reviewed_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _streakMeta = const VerificationMeta('streak');
  @override
  late final GeneratedColumn<int> streak = GeneratedColumn<int>(
    'streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cardId,
    dueAt,
    lastReviewedAt,
    intervalDays,
    streak,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<Review> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastReviewedAtMeta);
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intervalDaysMeta);
    }
    if (data.containsKey('streak')) {
      context.handle(
        _streakMeta,
        streak.isAcceptableOrUnknown(data['streak']!, _streakMeta),
      );
    } else if (isInserting) {
      context.missing(_streakMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cardId};
  @override
  Review map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Review(
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reviewed_at'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      )!,
      streak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak'],
      )!,
    );
  }

  @override
  $ReviewsTable createAlias(String alias) {
    return $ReviewsTable(attachedDatabase, alias);
  }
}

class Review extends DataClass implements Insertable<Review> {
  /// `puzzle:<id>` or `mistake:<id>`.
  final String cardId;
  final DateTime dueAt;
  final DateTime lastReviewedAt;
  final int intervalDays;
  final int streak;
  const Review({
    required this.cardId,
    required this.dueAt,
    required this.lastReviewedAt,
    required this.intervalDays,
    required this.streak,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['card_id'] = Variable<String>(cardId);
    map['due_at'] = Variable<DateTime>(dueAt);
    map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    map['interval_days'] = Variable<int>(intervalDays);
    map['streak'] = Variable<int>(streak);
    return map;
  }

  ReviewsCompanion toCompanion(bool nullToAbsent) {
    return ReviewsCompanion(
      cardId: Value(cardId),
      dueAt: Value(dueAt),
      lastReviewedAt: Value(lastReviewedAt),
      intervalDays: Value(intervalDays),
      streak: Value(streak),
    );
  }

  factory Review.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Review(
      cardId: serializer.fromJson<String>(json['cardId']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      lastReviewedAt: serializer.fromJson<DateTime>(json['lastReviewedAt']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      streak: serializer.fromJson<int>(json['streak']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cardId': serializer.toJson<String>(cardId),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'lastReviewedAt': serializer.toJson<DateTime>(lastReviewedAt),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'streak': serializer.toJson<int>(streak),
    };
  }

  Review copyWith({
    String? cardId,
    DateTime? dueAt,
    DateTime? lastReviewedAt,
    int? intervalDays,
    int? streak,
  }) => Review(
    cardId: cardId ?? this.cardId,
    dueAt: dueAt ?? this.dueAt,
    lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    intervalDays: intervalDays ?? this.intervalDays,
    streak: streak ?? this.streak,
  );
  Review copyWithCompanion(ReviewsCompanion data) {
    return Review(
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      streak: data.streak.present ? data.streak.value : this.streak,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Review(')
          ..write('cardId: $cardId, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('streak: $streak')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(cardId, dueAt, lastReviewedAt, intervalDays, streak);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Review &&
          other.cardId == this.cardId &&
          other.dueAt == this.dueAt &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.intervalDays == this.intervalDays &&
          other.streak == this.streak);
}

class ReviewsCompanion extends UpdateCompanion<Review> {
  final Value<String> cardId;
  final Value<DateTime> dueAt;
  final Value<DateTime> lastReviewedAt;
  final Value<int> intervalDays;
  final Value<int> streak;
  final Value<int> rowid;
  const ReviewsCompanion({
    this.cardId = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.streak = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewsCompanion.insert({
    required String cardId,
    required DateTime dueAt,
    required DateTime lastReviewedAt,
    required int intervalDays,
    required int streak,
    this.rowid = const Value.absent(),
  }) : cardId = Value(cardId),
       dueAt = Value(dueAt),
       lastReviewedAt = Value(lastReviewedAt),
       intervalDays = Value(intervalDays),
       streak = Value(streak);
  static Insertable<Review> custom({
    Expression<String>? cardId,
    Expression<DateTime>? dueAt,
    Expression<DateTime>? lastReviewedAt,
    Expression<int>? intervalDays,
    Expression<int>? streak,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cardId != null) 'card_id': cardId,
      if (dueAt != null) 'due_at': dueAt,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (streak != null) 'streak': streak,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewsCompanion copyWith({
    Value<String>? cardId,
    Value<DateTime>? dueAt,
    Value<DateTime>? lastReviewedAt,
    Value<int>? intervalDays,
    Value<int>? streak,
    Value<int>? rowid,
  }) {
    return ReviewsCompanion(
      cardId: cardId ?? this.cardId,
      dueAt: dueAt ?? this.dueAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      intervalDays: intervalDays ?? this.intervalDays,
      streak: streak ?? this.streak,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (streak.present) {
      map['streak'] = Variable<int>(streak.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewsCompanion(')
          ..write('cardId: $cardId, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('streak: $streak, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GamesTable extends Games with TableInfo<$GamesTable, Game> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _pgnMeta = const VerificationMeta('pgn');
  @override
  late final GeneratedColumn<String> pgn = GeneratedColumn<String>(
    'pgn',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playedAtMeta = const VerificationMeta(
    'playedAt',
  );
  @override
  late final GeneratedColumn<DateTime> playedAt = GeneratedColumn<DateTime>(
    'played_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _playedInAppMeta = const VerificationMeta(
    'playedInApp',
  );
  @override
  late final GeneratedColumn<bool> playedInApp = GeneratedColumn<bool>(
    'played_in_app',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("played_in_app" IN (0, 1))',
    ),
  );
  static const VerificationMeta _playerSideMeta = const VerificationMeta(
    'playerSide',
  );
  @override
  late final GeneratedColumn<String> playerSide = GeneratedColumn<String>(
    'player_side',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _analysedAtMeta = const VerificationMeta(
    'analysedAt',
  );
  @override
  late final GeneratedColumn<DateTime> analysedAt = GeneratedColumn<DateTime>(
    'analysed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pgn,
    addedAt,
    playedAt,
    playedInApp,
    playerSide,
    analysedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'games';
  @override
  VerificationContext validateIntegrity(
    Insertable<Game> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pgn')) {
      context.handle(
        _pgnMeta,
        pgn.isAcceptableOrUnknown(data['pgn']!, _pgnMeta),
      );
    } else if (isInserting) {
      context.missing(_pgnMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('played_at')) {
      context.handle(
        _playedAtMeta,
        playedAt.isAcceptableOrUnknown(data['played_at']!, _playedAtMeta),
      );
    }
    if (data.containsKey('played_in_app')) {
      context.handle(
        _playedInAppMeta,
        playedInApp.isAcceptableOrUnknown(
          data['played_in_app']!,
          _playedInAppMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_playedInAppMeta);
    }
    if (data.containsKey('player_side')) {
      context.handle(
        _playerSideMeta,
        playerSide.isAcceptableOrUnknown(data['player_side']!, _playerSideMeta),
      );
    }
    if (data.containsKey('analysed_at')) {
      context.handle(
        _analysedAtMeta,
        analysedAt.isAcceptableOrUnknown(data['analysed_at']!, _analysedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Game map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Game(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      pgn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pgn'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      playedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}played_at'],
      ),
      playedInApp: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}played_in_app'],
      )!,
      playerSide: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}player_side'],
      ),
      analysedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}analysed_at'],
      ),
    );
  }

  @override
  $GamesTable createAlias(String alias) {
    return $GamesTable(attachedDatabase, alias);
  }
}

class Game extends DataClass implements Insertable<Game> {
  final int id;
  final String pgn;
  final DateTime addedAt;
  final DateTime? playedAt;

  /// True for games played in the app, false for imported ones.
  final bool playedInApp;

  /// `white` or `black`. Null when the player is unknown.
  final String? playerSide;
  final DateTime? analysedAt;
  const Game({
    required this.id,
    required this.pgn,
    required this.addedAt,
    this.playedAt,
    required this.playedInApp,
    this.playerSide,
    this.analysedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pgn'] = Variable<String>(pgn);
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || playedAt != null) {
      map['played_at'] = Variable<DateTime>(playedAt);
    }
    map['played_in_app'] = Variable<bool>(playedInApp);
    if (!nullToAbsent || playerSide != null) {
      map['player_side'] = Variable<String>(playerSide);
    }
    if (!nullToAbsent || analysedAt != null) {
      map['analysed_at'] = Variable<DateTime>(analysedAt);
    }
    return map;
  }

  GamesCompanion toCompanion(bool nullToAbsent) {
    return GamesCompanion(
      id: Value(id),
      pgn: Value(pgn),
      addedAt: Value(addedAt),
      playedAt: playedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(playedAt),
      playedInApp: Value(playedInApp),
      playerSide: playerSide == null && nullToAbsent
          ? const Value.absent()
          : Value(playerSide),
      analysedAt: analysedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(analysedAt),
    );
  }

  factory Game.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Game(
      id: serializer.fromJson<int>(json['id']),
      pgn: serializer.fromJson<String>(json['pgn']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      playedAt: serializer.fromJson<DateTime?>(json['playedAt']),
      playedInApp: serializer.fromJson<bool>(json['playedInApp']),
      playerSide: serializer.fromJson<String?>(json['playerSide']),
      analysedAt: serializer.fromJson<DateTime?>(json['analysedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pgn': serializer.toJson<String>(pgn),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'playedAt': serializer.toJson<DateTime?>(playedAt),
      'playedInApp': serializer.toJson<bool>(playedInApp),
      'playerSide': serializer.toJson<String?>(playerSide),
      'analysedAt': serializer.toJson<DateTime?>(analysedAt),
    };
  }

  Game copyWith({
    int? id,
    String? pgn,
    DateTime? addedAt,
    Value<DateTime?> playedAt = const Value.absent(),
    bool? playedInApp,
    Value<String?> playerSide = const Value.absent(),
    Value<DateTime?> analysedAt = const Value.absent(),
  }) => Game(
    id: id ?? this.id,
    pgn: pgn ?? this.pgn,
    addedAt: addedAt ?? this.addedAt,
    playedAt: playedAt.present ? playedAt.value : this.playedAt,
    playedInApp: playedInApp ?? this.playedInApp,
    playerSide: playerSide.present ? playerSide.value : this.playerSide,
    analysedAt: analysedAt.present ? analysedAt.value : this.analysedAt,
  );
  Game copyWithCompanion(GamesCompanion data) {
    return Game(
      id: data.id.present ? data.id.value : this.id,
      pgn: data.pgn.present ? data.pgn.value : this.pgn,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      playedAt: data.playedAt.present ? data.playedAt.value : this.playedAt,
      playedInApp: data.playedInApp.present
          ? data.playedInApp.value
          : this.playedInApp,
      playerSide: data.playerSide.present
          ? data.playerSide.value
          : this.playerSide,
      analysedAt: data.analysedAt.present
          ? data.analysedAt.value
          : this.analysedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Game(')
          ..write('id: $id, ')
          ..write('pgn: $pgn, ')
          ..write('addedAt: $addedAt, ')
          ..write('playedAt: $playedAt, ')
          ..write('playedInApp: $playedInApp, ')
          ..write('playerSide: $playerSide, ')
          ..write('analysedAt: $analysedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    pgn,
    addedAt,
    playedAt,
    playedInApp,
    playerSide,
    analysedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Game &&
          other.id == this.id &&
          other.pgn == this.pgn &&
          other.addedAt == this.addedAt &&
          other.playedAt == this.playedAt &&
          other.playedInApp == this.playedInApp &&
          other.playerSide == this.playerSide &&
          other.analysedAt == this.analysedAt);
}

class GamesCompanion extends UpdateCompanion<Game> {
  final Value<int> id;
  final Value<String> pgn;
  final Value<DateTime> addedAt;
  final Value<DateTime?> playedAt;
  final Value<bool> playedInApp;
  final Value<String?> playerSide;
  final Value<DateTime?> analysedAt;
  const GamesCompanion({
    this.id = const Value.absent(),
    this.pgn = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.playedAt = const Value.absent(),
    this.playedInApp = const Value.absent(),
    this.playerSide = const Value.absent(),
    this.analysedAt = const Value.absent(),
  });
  GamesCompanion.insert({
    this.id = const Value.absent(),
    required String pgn,
    required DateTime addedAt,
    this.playedAt = const Value.absent(),
    required bool playedInApp,
    this.playerSide = const Value.absent(),
    this.analysedAt = const Value.absent(),
  }) : pgn = Value(pgn),
       addedAt = Value(addedAt),
       playedInApp = Value(playedInApp);
  static Insertable<Game> custom({
    Expression<int>? id,
    Expression<String>? pgn,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? playedAt,
    Expression<bool>? playedInApp,
    Expression<String>? playerSide,
    Expression<DateTime>? analysedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pgn != null) 'pgn': pgn,
      if (addedAt != null) 'added_at': addedAt,
      if (playedAt != null) 'played_at': playedAt,
      if (playedInApp != null) 'played_in_app': playedInApp,
      if (playerSide != null) 'player_side': playerSide,
      if (analysedAt != null) 'analysed_at': analysedAt,
    });
  }

  GamesCompanion copyWith({
    Value<int>? id,
    Value<String>? pgn,
    Value<DateTime>? addedAt,
    Value<DateTime?>? playedAt,
    Value<bool>? playedInApp,
    Value<String?>? playerSide,
    Value<DateTime?>? analysedAt,
  }) {
    return GamesCompanion(
      id: id ?? this.id,
      pgn: pgn ?? this.pgn,
      addedAt: addedAt ?? this.addedAt,
      playedAt: playedAt ?? this.playedAt,
      playedInApp: playedInApp ?? this.playedInApp,
      playerSide: playerSide ?? this.playerSide,
      analysedAt: analysedAt ?? this.analysedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pgn.present) {
      map['pgn'] = Variable<String>(pgn.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (playedAt.present) {
      map['played_at'] = Variable<DateTime>(playedAt.value);
    }
    if (playedInApp.present) {
      map['played_in_app'] = Variable<bool>(playedInApp.value);
    }
    if (playerSide.present) {
      map['player_side'] = Variable<String>(playerSide.value);
    }
    if (analysedAt.present) {
      map['analysed_at'] = Variable<DateTime>(analysedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GamesCompanion(')
          ..write('id: $id, ')
          ..write('pgn: $pgn, ')
          ..write('addedAt: $addedAt, ')
          ..write('playedAt: $playedAt, ')
          ..write('playedInApp: $playedInApp, ')
          ..write('playerSide: $playerSide, ')
          ..write('analysedAt: $analysedAt')
          ..write(')'))
        .toString();
  }
}

class $EvaluationsTable extends Evaluations
    with TableInfo<$EvaluationsTable, Evaluation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EvaluationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<int> gameId = GeneratedColumn<int>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES games (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _plyMeta = const VerificationMeta('ply');
  @override
  late final GeneratedColumn<int> ply = GeneratedColumn<int>(
    'ply',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _centipawnsMeta = const VerificationMeta(
    'centipawns',
  );
  @override
  late final GeneratedColumn<int> centipawns = GeneratedColumn<int>(
    'centipawns',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mateInMeta = const VerificationMeta('mateIn');
  @override
  late final GeneratedColumn<int> mateIn = GeneratedColumn<int>(
    'mate_in',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lineMeta = const VerificationMeta('line');
  @override
  late final GeneratedColumn<String> line = GeneratedColumn<String>(
    'line',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [gameId, ply, centipawns, mateIn, line];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'evaluations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Evaluation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('ply')) {
      context.handle(
        _plyMeta,
        ply.isAcceptableOrUnknown(data['ply']!, _plyMeta),
      );
    } else if (isInserting) {
      context.missing(_plyMeta);
    }
    if (data.containsKey('centipawns')) {
      context.handle(
        _centipawnsMeta,
        centipawns.isAcceptableOrUnknown(data['centipawns']!, _centipawnsMeta),
      );
    }
    if (data.containsKey('mate_in')) {
      context.handle(
        _mateInMeta,
        mateIn.isAcceptableOrUnknown(data['mate_in']!, _mateInMeta),
      );
    }
    if (data.containsKey('line')) {
      context.handle(
        _lineMeta,
        line.isAcceptableOrUnknown(data['line']!, _lineMeta),
      );
    } else if (isInserting) {
      context.missing(_lineMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gameId, ply};
  @override
  Evaluation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Evaluation(
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_id'],
      )!,
      ply: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ply'],
      )!,
      centipawns: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}centipawns'],
      ),
      mateIn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mate_in'],
      ),
      line: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}line'],
      )!,
    );
  }

  @override
  $EvaluationsTable createAlias(String alias) {
    return $EvaluationsTable(attachedDatabase, alias);
  }
}

class Evaluation extends DataClass implements Insertable<Evaluation> {
  final int gameId;
  final int ply;

  /// For the side to move, like [mateIn]. One of the two is set.
  final int? centipawns;
  final int? mateIn;

  /// Space-separated best line.
  final String line;
  const Evaluation({
    required this.gameId,
    required this.ply,
    this.centipawns,
    this.mateIn,
    required this.line,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game_id'] = Variable<int>(gameId);
    map['ply'] = Variable<int>(ply);
    if (!nullToAbsent || centipawns != null) {
      map['centipawns'] = Variable<int>(centipawns);
    }
    if (!nullToAbsent || mateIn != null) {
      map['mate_in'] = Variable<int>(mateIn);
    }
    map['line'] = Variable<String>(line);
    return map;
  }

  EvaluationsCompanion toCompanion(bool nullToAbsent) {
    return EvaluationsCompanion(
      gameId: Value(gameId),
      ply: Value(ply),
      centipawns: centipawns == null && nullToAbsent
          ? const Value.absent()
          : Value(centipawns),
      mateIn: mateIn == null && nullToAbsent
          ? const Value.absent()
          : Value(mateIn),
      line: Value(line),
    );
  }

  factory Evaluation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Evaluation(
      gameId: serializer.fromJson<int>(json['gameId']),
      ply: serializer.fromJson<int>(json['ply']),
      centipawns: serializer.fromJson<int?>(json['centipawns']),
      mateIn: serializer.fromJson<int?>(json['mateIn']),
      line: serializer.fromJson<String>(json['line']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gameId': serializer.toJson<int>(gameId),
      'ply': serializer.toJson<int>(ply),
      'centipawns': serializer.toJson<int?>(centipawns),
      'mateIn': serializer.toJson<int?>(mateIn),
      'line': serializer.toJson<String>(line),
    };
  }

  Evaluation copyWith({
    int? gameId,
    int? ply,
    Value<int?> centipawns = const Value.absent(),
    Value<int?> mateIn = const Value.absent(),
    String? line,
  }) => Evaluation(
    gameId: gameId ?? this.gameId,
    ply: ply ?? this.ply,
    centipawns: centipawns.present ? centipawns.value : this.centipawns,
    mateIn: mateIn.present ? mateIn.value : this.mateIn,
    line: line ?? this.line,
  );
  Evaluation copyWithCompanion(EvaluationsCompanion data) {
    return Evaluation(
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      ply: data.ply.present ? data.ply.value : this.ply,
      centipawns: data.centipawns.present
          ? data.centipawns.value
          : this.centipawns,
      mateIn: data.mateIn.present ? data.mateIn.value : this.mateIn,
      line: data.line.present ? data.line.value : this.line,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Evaluation(')
          ..write('gameId: $gameId, ')
          ..write('ply: $ply, ')
          ..write('centipawns: $centipawns, ')
          ..write('mateIn: $mateIn, ')
          ..write('line: $line')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(gameId, ply, centipawns, mateIn, line);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Evaluation &&
          other.gameId == this.gameId &&
          other.ply == this.ply &&
          other.centipawns == this.centipawns &&
          other.mateIn == this.mateIn &&
          other.line == this.line);
}

class EvaluationsCompanion extends UpdateCompanion<Evaluation> {
  final Value<int> gameId;
  final Value<int> ply;
  final Value<int?> centipawns;
  final Value<int?> mateIn;
  final Value<String> line;
  final Value<int> rowid;
  const EvaluationsCompanion({
    this.gameId = const Value.absent(),
    this.ply = const Value.absent(),
    this.centipawns = const Value.absent(),
    this.mateIn = const Value.absent(),
    this.line = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EvaluationsCompanion.insert({
    required int gameId,
    required int ply,
    this.centipawns = const Value.absent(),
    this.mateIn = const Value.absent(),
    required String line,
    this.rowid = const Value.absent(),
  }) : gameId = Value(gameId),
       ply = Value(ply),
       line = Value(line);
  static Insertable<Evaluation> custom({
    Expression<int>? gameId,
    Expression<int>? ply,
    Expression<int>? centipawns,
    Expression<int>? mateIn,
    Expression<String>? line,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gameId != null) 'game_id': gameId,
      if (ply != null) 'ply': ply,
      if (centipawns != null) 'centipawns': centipawns,
      if (mateIn != null) 'mate_in': mateIn,
      if (line != null) 'line': line,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EvaluationsCompanion copyWith({
    Value<int>? gameId,
    Value<int>? ply,
    Value<int?>? centipawns,
    Value<int?>? mateIn,
    Value<String>? line,
    Value<int>? rowid,
  }) {
    return EvaluationsCompanion(
      gameId: gameId ?? this.gameId,
      ply: ply ?? this.ply,
      centipawns: centipawns ?? this.centipawns,
      mateIn: mateIn ?? this.mateIn,
      line: line ?? this.line,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gameId.present) {
      map['game_id'] = Variable<int>(gameId.value);
    }
    if (ply.present) {
      map['ply'] = Variable<int>(ply.value);
    }
    if (centipawns.present) {
      map['centipawns'] = Variable<int>(centipawns.value);
    }
    if (mateIn.present) {
      map['mate_in'] = Variable<int>(mateIn.value);
    }
    if (line.present) {
      map['line'] = Variable<String>(line.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EvaluationsCompanion(')
          ..write('gameId: $gameId, ')
          ..write('ply: $ply, ')
          ..write('centipawns: $centipawns, ')
          ..write('mateIn: $mateIn, ')
          ..write('line: $line, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MistakesTable extends Mistakes with TableInfo<$MistakesTable, Mistake> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MistakesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<int> gameId = GeneratedColumn<int>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES games (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _plyMeta = const VerificationMeta('ply');
  @override
  late final GeneratedColumn<int> ply = GeneratedColumn<int>(
    'ply',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fenMeta = const VerificationMeta('fen');
  @override
  late final GeneratedColumn<String> fen = GeneratedColumn<String>(
    'fen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playedMoveMeta = const VerificationMeta(
    'playedMove',
  );
  @override
  late final GeneratedColumn<String> playedMove = GeneratedColumn<String>(
    'played_move',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestMoveMeta = const VerificationMeta(
    'bestMove',
  );
  @override
  late final GeneratedColumn<String> bestMove = GeneratedColumn<String>(
    'best_move',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acceptableMeta = const VerificationMeta(
    'acceptable',
  );
  @override
  late final GeneratedColumn<String> acceptable = GeneratedColumn<String>(
    'acceptable',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _winChanceLossMeta = const VerificationMeta(
    'winChanceLoss',
  );
  @override
  late final GeneratedColumn<double> winChanceLoss = GeneratedColumn<double>(
    'win_chance_loss',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gameId,
    ply,
    fen,
    playedMove,
    bestMove,
    acceptable,
    winChanceLoss,
    category,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mistakes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Mistake> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('ply')) {
      context.handle(
        _plyMeta,
        ply.isAcceptableOrUnknown(data['ply']!, _plyMeta),
      );
    } else if (isInserting) {
      context.missing(_plyMeta);
    }
    if (data.containsKey('fen')) {
      context.handle(
        _fenMeta,
        fen.isAcceptableOrUnknown(data['fen']!, _fenMeta),
      );
    } else if (isInserting) {
      context.missing(_fenMeta);
    }
    if (data.containsKey('played_move')) {
      context.handle(
        _playedMoveMeta,
        playedMove.isAcceptableOrUnknown(data['played_move']!, _playedMoveMeta),
      );
    } else if (isInserting) {
      context.missing(_playedMoveMeta);
    }
    if (data.containsKey('best_move')) {
      context.handle(
        _bestMoveMeta,
        bestMove.isAcceptableOrUnknown(data['best_move']!, _bestMoveMeta),
      );
    } else if (isInserting) {
      context.missing(_bestMoveMeta);
    }
    if (data.containsKey('acceptable')) {
      context.handle(
        _acceptableMeta,
        acceptable.isAcceptableOrUnknown(data['acceptable']!, _acceptableMeta),
      );
    }
    if (data.containsKey('win_chance_loss')) {
      context.handle(
        _winChanceLossMeta,
        winChanceLoss.isAcceptableOrUnknown(
          data['win_chance_loss']!,
          _winChanceLossMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_winChanceLossMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {gameId, ply},
  ];
  @override
  Mistake map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Mistake(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_id'],
      )!,
      ply: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ply'],
      )!,
      fen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fen'],
      )!,
      playedMove: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}played_move'],
      )!,
      bestMove: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}best_move'],
      )!,
      acceptable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acceptable'],
      )!,
      winChanceLoss: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}win_chance_loss'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
    );
  }

  @override
  $MistakesTable createAlias(String alias) {
    return $MistakesTable(attachedDatabase, alias);
  }
}

class Mistake extends DataClass implements Insertable<Mistake> {
  final int id;
  final int gameId;
  final int ply;

  /// The position before the mistake.
  final String fen;
  final String playedMove;
  final String bestMove;

  /// Space-separated moves that are about as good, including [bestMove].
  final String acceptable;

  /// Loss of winning chances, from 0 to 1.
  final double winChanceLoss;

  /// Null when no pattern detector could name a reason.
  final String? category;
  const Mistake({
    required this.id,
    required this.gameId,
    required this.ply,
    required this.fen,
    required this.playedMove,
    required this.bestMove,
    required this.acceptable,
    required this.winChanceLoss,
    this.category,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['game_id'] = Variable<int>(gameId);
    map['ply'] = Variable<int>(ply);
    map['fen'] = Variable<String>(fen);
    map['played_move'] = Variable<String>(playedMove);
    map['best_move'] = Variable<String>(bestMove);
    map['acceptable'] = Variable<String>(acceptable);
    map['win_chance_loss'] = Variable<double>(winChanceLoss);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    return map;
  }

  MistakesCompanion toCompanion(bool nullToAbsent) {
    return MistakesCompanion(
      id: Value(id),
      gameId: Value(gameId),
      ply: Value(ply),
      fen: Value(fen),
      playedMove: Value(playedMove),
      bestMove: Value(bestMove),
      acceptable: Value(acceptable),
      winChanceLoss: Value(winChanceLoss),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
    );
  }

  factory Mistake.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Mistake(
      id: serializer.fromJson<int>(json['id']),
      gameId: serializer.fromJson<int>(json['gameId']),
      ply: serializer.fromJson<int>(json['ply']),
      fen: serializer.fromJson<String>(json['fen']),
      playedMove: serializer.fromJson<String>(json['playedMove']),
      bestMove: serializer.fromJson<String>(json['bestMove']),
      acceptable: serializer.fromJson<String>(json['acceptable']),
      winChanceLoss: serializer.fromJson<double>(json['winChanceLoss']),
      category: serializer.fromJson<String?>(json['category']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'gameId': serializer.toJson<int>(gameId),
      'ply': serializer.toJson<int>(ply),
      'fen': serializer.toJson<String>(fen),
      'playedMove': serializer.toJson<String>(playedMove),
      'bestMove': serializer.toJson<String>(bestMove),
      'acceptable': serializer.toJson<String>(acceptable),
      'winChanceLoss': serializer.toJson<double>(winChanceLoss),
      'category': serializer.toJson<String?>(category),
    };
  }

  Mistake copyWith({
    int? id,
    int? gameId,
    int? ply,
    String? fen,
    String? playedMove,
    String? bestMove,
    String? acceptable,
    double? winChanceLoss,
    Value<String?> category = const Value.absent(),
  }) => Mistake(
    id: id ?? this.id,
    gameId: gameId ?? this.gameId,
    ply: ply ?? this.ply,
    fen: fen ?? this.fen,
    playedMove: playedMove ?? this.playedMove,
    bestMove: bestMove ?? this.bestMove,
    acceptable: acceptable ?? this.acceptable,
    winChanceLoss: winChanceLoss ?? this.winChanceLoss,
    category: category.present ? category.value : this.category,
  );
  Mistake copyWithCompanion(MistakesCompanion data) {
    return Mistake(
      id: data.id.present ? data.id.value : this.id,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      ply: data.ply.present ? data.ply.value : this.ply,
      fen: data.fen.present ? data.fen.value : this.fen,
      playedMove: data.playedMove.present
          ? data.playedMove.value
          : this.playedMove,
      bestMove: data.bestMove.present ? data.bestMove.value : this.bestMove,
      acceptable: data.acceptable.present
          ? data.acceptable.value
          : this.acceptable,
      winChanceLoss: data.winChanceLoss.present
          ? data.winChanceLoss.value
          : this.winChanceLoss,
      category: data.category.present ? data.category.value : this.category,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Mistake(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('ply: $ply, ')
          ..write('fen: $fen, ')
          ..write('playedMove: $playedMove, ')
          ..write('bestMove: $bestMove, ')
          ..write('acceptable: $acceptable, ')
          ..write('winChanceLoss: $winChanceLoss, ')
          ..write('category: $category')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    gameId,
    ply,
    fen,
    playedMove,
    bestMove,
    acceptable,
    winChanceLoss,
    category,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Mistake &&
          other.id == this.id &&
          other.gameId == this.gameId &&
          other.ply == this.ply &&
          other.fen == this.fen &&
          other.playedMove == this.playedMove &&
          other.bestMove == this.bestMove &&
          other.acceptable == this.acceptable &&
          other.winChanceLoss == this.winChanceLoss &&
          other.category == this.category);
}

class MistakesCompanion extends UpdateCompanion<Mistake> {
  final Value<int> id;
  final Value<int> gameId;
  final Value<int> ply;
  final Value<String> fen;
  final Value<String> playedMove;
  final Value<String> bestMove;
  final Value<String> acceptable;
  final Value<double> winChanceLoss;
  final Value<String?> category;
  const MistakesCompanion({
    this.id = const Value.absent(),
    this.gameId = const Value.absent(),
    this.ply = const Value.absent(),
    this.fen = const Value.absent(),
    this.playedMove = const Value.absent(),
    this.bestMove = const Value.absent(),
    this.acceptable = const Value.absent(),
    this.winChanceLoss = const Value.absent(),
    this.category = const Value.absent(),
  });
  MistakesCompanion.insert({
    this.id = const Value.absent(),
    required int gameId,
    required int ply,
    required String fen,
    required String playedMove,
    required String bestMove,
    this.acceptable = const Value.absent(),
    required double winChanceLoss,
    this.category = const Value.absent(),
  }) : gameId = Value(gameId),
       ply = Value(ply),
       fen = Value(fen),
       playedMove = Value(playedMove),
       bestMove = Value(bestMove),
       winChanceLoss = Value(winChanceLoss);
  static Insertable<Mistake> custom({
    Expression<int>? id,
    Expression<int>? gameId,
    Expression<int>? ply,
    Expression<String>? fen,
    Expression<String>? playedMove,
    Expression<String>? bestMove,
    Expression<String>? acceptable,
    Expression<double>? winChanceLoss,
    Expression<String>? category,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gameId != null) 'game_id': gameId,
      if (ply != null) 'ply': ply,
      if (fen != null) 'fen': fen,
      if (playedMove != null) 'played_move': playedMove,
      if (bestMove != null) 'best_move': bestMove,
      if (acceptable != null) 'acceptable': acceptable,
      if (winChanceLoss != null) 'win_chance_loss': winChanceLoss,
      if (category != null) 'category': category,
    });
  }

  MistakesCompanion copyWith({
    Value<int>? id,
    Value<int>? gameId,
    Value<int>? ply,
    Value<String>? fen,
    Value<String>? playedMove,
    Value<String>? bestMove,
    Value<String>? acceptable,
    Value<double>? winChanceLoss,
    Value<String?>? category,
  }) {
    return MistakesCompanion(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      ply: ply ?? this.ply,
      fen: fen ?? this.fen,
      playedMove: playedMove ?? this.playedMove,
      bestMove: bestMove ?? this.bestMove,
      acceptable: acceptable ?? this.acceptable,
      winChanceLoss: winChanceLoss ?? this.winChanceLoss,
      category: category ?? this.category,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<int>(gameId.value);
    }
    if (ply.present) {
      map['ply'] = Variable<int>(ply.value);
    }
    if (fen.present) {
      map['fen'] = Variable<String>(fen.value);
    }
    if (playedMove.present) {
      map['played_move'] = Variable<String>(playedMove.value);
    }
    if (bestMove.present) {
      map['best_move'] = Variable<String>(bestMove.value);
    }
    if (acceptable.present) {
      map['acceptable'] = Variable<String>(acceptable.value);
    }
    if (winChanceLoss.present) {
      map['win_chance_loss'] = Variable<double>(winChanceLoss.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MistakesCompanion(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('ply: $ply, ')
          ..write('fen: $fen, ')
          ..write('playedMove: $playedMove, ')
          ..write('bestMove: $bestMove, ')
          ..write('acceptable: $acceptable, ')
          ..write('winChanceLoss: $winChanceLoss, ')
          ..write('category: $category')
          ..write(')'))
        .toString();
  }
}

class $SkillsTable extends Skills with TableInfo<$SkillsTable, Skill> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SkillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _evidenceCountMeta = const VerificationMeta(
    'evidenceCount',
  );
  @override
  late final GeneratedColumn<int> evidenceCount = GeneratedColumn<int>(
    'evidence_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [tag, evidenceCount, score];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'skills';
  @override
  VerificationContext validateIntegrity(
    Insertable<Skill> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    } else if (isInserting) {
      context.missing(_tagMeta);
    }
    if (data.containsKey('evidence_count')) {
      context.handle(
        _evidenceCountMeta,
        evidenceCount.isAcceptableOrUnknown(
          data['evidence_count']!,
          _evidenceCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_evidenceCountMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tag};
  @override
  Skill map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Skill(
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      )!,
      evidenceCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}evidence_count'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      )!,
    );
  }

  @override
  $SkillsTable createAlias(String alias) {
    return $SkillsTable(attachedDatabase, alias);
  }
}

class Skill extends DataClass implements Insertable<Skill> {
  final String tag;
  final int evidenceCount;
  final double score;
  const Skill({
    required this.tag,
    required this.evidenceCount,
    required this.score,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tag'] = Variable<String>(tag);
    map['evidence_count'] = Variable<int>(evidenceCount);
    map['score'] = Variable<double>(score);
    return map;
  }

  SkillsCompanion toCompanion(bool nullToAbsent) {
    return SkillsCompanion(
      tag: Value(tag),
      evidenceCount: Value(evidenceCount),
      score: Value(score),
    );
  }

  factory Skill.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Skill(
      tag: serializer.fromJson<String>(json['tag']),
      evidenceCount: serializer.fromJson<int>(json['evidenceCount']),
      score: serializer.fromJson<double>(json['score']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tag': serializer.toJson<String>(tag),
      'evidenceCount': serializer.toJson<int>(evidenceCount),
      'score': serializer.toJson<double>(score),
    };
  }

  Skill copyWith({String? tag, int? evidenceCount, double? score}) => Skill(
    tag: tag ?? this.tag,
    evidenceCount: evidenceCount ?? this.evidenceCount,
    score: score ?? this.score,
  );
  Skill copyWithCompanion(SkillsCompanion data) {
    return Skill(
      tag: data.tag.present ? data.tag.value : this.tag,
      evidenceCount: data.evidenceCount.present
          ? data.evidenceCount.value
          : this.evidenceCount,
      score: data.score.present ? data.score.value : this.score,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Skill(')
          ..write('tag: $tag, ')
          ..write('evidenceCount: $evidenceCount, ')
          ..write('score: $score')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tag, evidenceCount, score);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Skill &&
          other.tag == this.tag &&
          other.evidenceCount == this.evidenceCount &&
          other.score == this.score);
}

class SkillsCompanion extends UpdateCompanion<Skill> {
  final Value<String> tag;
  final Value<int> evidenceCount;
  final Value<double> score;
  final Value<int> rowid;
  const SkillsCompanion({
    this.tag = const Value.absent(),
    this.evidenceCount = const Value.absent(),
    this.score = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SkillsCompanion.insert({
    required String tag,
    required int evidenceCount,
    required double score,
    this.rowid = const Value.absent(),
  }) : tag = Value(tag),
       evidenceCount = Value(evidenceCount),
       score = Value(score);
  static Insertable<Skill> custom({
    Expression<String>? tag,
    Expression<int>? evidenceCount,
    Expression<double>? score,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tag != null) 'tag': tag,
      if (evidenceCount != null) 'evidence_count': evidenceCount,
      if (score != null) 'score': score,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SkillsCompanion copyWith({
    Value<String>? tag,
    Value<int>? evidenceCount,
    Value<double>? score,
    Value<int>? rowid,
  }) {
    return SkillsCompanion(
      tag: tag ?? this.tag,
      evidenceCount: evidenceCount ?? this.evidenceCount,
      score: score ?? this.score,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (evidenceCount.present) {
      map['evidence_count'] = Variable<int>(evidenceCount.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SkillsCompanion(')
          ..write('tag: $tag, ')
          ..write('evidenceCount: $evidenceCount, ')
          ..write('score: $score, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AttemptsTable attempts = $AttemptsTable(this);
  late final $ReviewsTable reviews = $ReviewsTable(this);
  late final $GamesTable games = $GamesTable(this);
  late final $EvaluationsTable evaluations = $EvaluationsTable(this);
  late final $MistakesTable mistakes = $MistakesTable(this);
  late final $SkillsTable skills = $SkillsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    attempts,
    reviews,
    games,
    evaluations,
    mistakes,
    skills,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'games',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('evaluations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'games',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('mistakes', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AttemptsTableCreateCompanionBuilder = AttemptsCompanion Function({
  Value<int> id,
  required String cardId,
  required DateTime attemptedAt,
  required bool correctFirstTry,
  Value<int> hintsUsed,
  required int durationMs,
  required bool scheduled,
});
typedef $$AttemptsTableUpdateCompanionBuilder = AttemptsCompanion Function({
  Value<int> id,
  Value<String> cardId,
  Value<DateTime> attemptedAt,
  Value<bool> correctFirstTry,
  Value<int> hintsUsed,
  Value<int> durationMs,
  Value<bool> scheduled,
});

class $$AttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get attemptedAt => $composableBuilder(
    column: $table.attemptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get correctFirstTry => $composableBuilder(
    column: $table.correctFirstTry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scheduled => $composableBuilder(
    column: $table.scheduled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get attemptedAt => $composableBuilder(
    column: $table.attemptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get correctFirstTry => $composableBuilder(
    column: $table.correctFirstTry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scheduled => $composableBuilder(
    column: $table.scheduled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<DateTime> get attemptedAt => $composableBuilder(
    column: $table.attemptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get correctFirstTry => $composableBuilder(
    column: $table.correctFirstTry,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hintsUsed =>
      $composableBuilder(column: $table.hintsUsed, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get scheduled =>
      $composableBuilder(column: $table.scheduled, builder: (column) => column);
}

class $$AttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttemptsTable,
          Attempt,
          $$AttemptsTableFilterComposer,
          $$AttemptsTableOrderingComposer,
          $$AttemptsTableAnnotationComposer,
          $$AttemptsTableCreateCompanionBuilder,
          $$AttemptsTableUpdateCompanionBuilder,
          (Attempt, BaseReferences<_$AppDatabase, $AttemptsTable, Attempt>),
          Attempt,
          PrefetchHooks Function()
        > {
  $$AttemptsTableTableManager(_$AppDatabase db, $AttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> cardId = const Value.absent(),
                Value<DateTime> attemptedAt = const Value.absent(),
                Value<bool> correctFirstTry = const Value.absent(),
                Value<int> hintsUsed = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> scheduled = const Value.absent(),
              }) => AttemptsCompanion(
                id: id,
                cardId: cardId,
                attemptedAt: attemptedAt,
                correctFirstTry: correctFirstTry,
                hintsUsed: hintsUsed,
                durationMs: durationMs,
                scheduled: scheduled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String cardId,
                required DateTime attemptedAt,
                required bool correctFirstTry,
                Value<int> hintsUsed = const Value.absent(),
                required int durationMs,
                required bool scheduled,
              }) => AttemptsCompanion.insert(
                id: id,
                cardId: cardId,
                attemptedAt: attemptedAt,
                correctFirstTry: correctFirstTry,
                hintsUsed: hintsUsed,
                durationMs: durationMs,
                scheduled: scheduled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttemptsTable, Attempt>(table),
                  BaseReferences<_$AppDatabase, $AttemptsTable, Attempt>(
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

typedef $$AttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttemptsTable,
      Attempt,
      $$AttemptsTableFilterComposer,
      $$AttemptsTableOrderingComposer,
      $$AttemptsTableAnnotationComposer,
      $$AttemptsTableCreateCompanionBuilder,
      $$AttemptsTableUpdateCompanionBuilder,
      (Attempt, BaseReferences<_$AppDatabase, $AttemptsTable, Attempt>),
      Attempt,
      PrefetchHooks Function()
    >;
typedef $$ReviewsTableCreateCompanionBuilder = ReviewsCompanion Function({
  required String cardId,
  required DateTime dueAt,
  required DateTime lastReviewedAt,
  required int intervalDays,
  required int streak,
  Value<int> rowid,
});
typedef $$ReviewsTableUpdateCompanionBuilder = ReviewsCompanion Function({
  Value<String> cardId,
  Value<DateTime> dueAt,
  Value<DateTime> lastReviewedAt,
  Value<int> intervalDays,
  Value<int> streak,
  Value<int> rowid,
});

class $$ReviewsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streak => $composableBuilder(
    column: $table.streak,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streak => $composableBuilder(
    column: $table.streak,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streak =>
      $composableBuilder(column: $table.streak, builder: (column) => column);
}

class $$ReviewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewsTable,
          Review,
          $$ReviewsTableFilterComposer,
          $$ReviewsTableOrderingComposer,
          $$ReviewsTableAnnotationComposer,
          $$ReviewsTableCreateCompanionBuilder,
          $$ReviewsTableUpdateCompanionBuilder,
          (Review, BaseReferences<_$AppDatabase, $ReviewsTable, Review>),
          Review,
          PrefetchHooks Function()
        > {
  $$ReviewsTableTableManager(_$AppDatabase db, $ReviewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cardId = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<DateTime> lastReviewedAt = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<int> streak = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewsCompanion(
                cardId: cardId,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                intervalDays: intervalDays,
                streak: streak,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cardId,
                required DateTime dueAt,
                required DateTime lastReviewedAt,
                required int intervalDays,
                required int streak,
                Value<int> rowid = const Value.absent(),
              }) => ReviewsCompanion.insert(
                cardId: cardId,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                intervalDays: intervalDays,
                streak: streak,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewsTable, Review>(table),
                  BaseReferences<_$AppDatabase, $ReviewsTable, Review>(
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

typedef $$ReviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewsTable,
      Review,
      $$ReviewsTableFilterComposer,
      $$ReviewsTableOrderingComposer,
      $$ReviewsTableAnnotationComposer,
      $$ReviewsTableCreateCompanionBuilder,
      $$ReviewsTableUpdateCompanionBuilder,
      (Review, BaseReferences<_$AppDatabase, $ReviewsTable, Review>),
      Review,
      PrefetchHooks Function()
    >;
typedef $$GamesTableCreateCompanionBuilder = GamesCompanion Function({
  Value<int> id,
  required String pgn,
  required DateTime addedAt,
  Value<DateTime?> playedAt,
  required bool playedInApp,
  Value<String?> playerSide,
  Value<DateTime?> analysedAt,
});
typedef $$GamesTableUpdateCompanionBuilder = GamesCompanion Function({
  Value<int> id,
  Value<String> pgn,
  Value<DateTime> addedAt,
  Value<DateTime?> playedAt,
  Value<bool> playedInApp,
  Value<String?> playerSide,
  Value<DateTime?> analysedAt,
});

final class $$GamesTableReferences
    extends BaseReferences<_$AppDatabase, $GamesTable, Game> {
  $$GamesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EvaluationsTable, List<Evaluation>>
  _evaluationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.evaluations,
    aliasName: 'games__id__evaluations__game_id',
  );

  $$EvaluationsTableProcessedTableManager get evaluationsRefs {
    final manager = $$EvaluationsTableTableManager(
      $_db,
      $_db.evaluations,
    ).filter((f) => f.gameId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_evaluationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MistakesTable, List<Mistake>> _mistakesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.mistakes,
    aliasName: 'games__id__mistakes__game_id',
  );

  $$MistakesTableProcessedTableManager get mistakesRefs {
    final manager = $$MistakesTableTableManager(
      $_db,
      $_db.mistakes,
    ).filter((f) => f.gameId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mistakesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GamesTableFilterComposer extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pgn => $composableBuilder(
    column: $table.pgn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get playedInApp => $composableBuilder(
    column: $table.playedInApp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get playerSide => $composableBuilder(
    column: $table.playerSide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get analysedAt => $composableBuilder(
    column: $table.analysedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> evaluationsRefs(
    Expression<bool> Function($$EvaluationsTableFilterComposer f) f,
  ) {
    final $$EvaluationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.evaluations,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EvaluationsTableFilterComposer(
            $db: $db,
            $table: $db.evaluations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mistakesRefs(
    Expression<bool> Function($$MistakesTableFilterComposer f) f,
  ) {
    final $$MistakesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mistakes,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MistakesTableFilterComposer(
            $db: $db,
            $table: $db.mistakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GamesTableOrderingComposer
    extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pgn => $composableBuilder(
    column: $table.pgn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get playedInApp => $composableBuilder(
    column: $table.playedInApp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get playerSide => $composableBuilder(
    column: $table.playerSide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get analysedAt => $composableBuilder(
    column: $table.analysedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GamesTable> {
  $$GamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pgn =>
      $composableBuilder(column: $table.pgn, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get playedAt =>
      $composableBuilder(column: $table.playedAt, builder: (column) => column);

  GeneratedColumn<bool> get playedInApp => $composableBuilder(
    column: $table.playedInApp,
    builder: (column) => column,
  );

  GeneratedColumn<String> get playerSide => $composableBuilder(
    column: $table.playerSide,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get analysedAt => $composableBuilder(
    column: $table.analysedAt,
    builder: (column) => column,
  );

  Expression<T> evaluationsRefs<T extends Object>(
    Expression<T> Function($$EvaluationsTableAnnotationComposer a) f,
  ) {
    final $$EvaluationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.evaluations,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EvaluationsTableAnnotationComposer(
            $db: $db,
            $table: $db.evaluations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mistakesRefs<T extends Object>(
    Expression<T> Function($$MistakesTableAnnotationComposer a) f,
  ) {
    final $$MistakesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mistakes,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MistakesTableAnnotationComposer(
            $db: $db,
            $table: $db.mistakes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GamesTable,
          Game,
          $$GamesTableFilterComposer,
          $$GamesTableOrderingComposer,
          $$GamesTableAnnotationComposer,
          $$GamesTableCreateCompanionBuilder,
          $$GamesTableUpdateCompanionBuilder,
          (Game, $$GamesTableReferences),
          Game,
          PrefetchHooks Function({bool evaluationsRefs, bool mistakesRefs})
        > {
  $$GamesTableTableManager(_$AppDatabase db, $GamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> pgn = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> playedAt = const Value.absent(),
                Value<bool> playedInApp = const Value.absent(),
                Value<String?> playerSide = const Value.absent(),
                Value<DateTime?> analysedAt = const Value.absent(),
              }) => GamesCompanion(
                id: id,
                pgn: pgn,
                addedAt: addedAt,
                playedAt: playedAt,
                playedInApp: playedInApp,
                playerSide: playerSide,
                analysedAt: analysedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String pgn,
                required DateTime addedAt,
                Value<DateTime?> playedAt = const Value.absent(),
                required bool playedInApp,
                Value<String?> playerSide = const Value.absent(),
                Value<DateTime?> analysedAt = const Value.absent(),
              }) => GamesCompanion.insert(
                id: id,
                pgn: pgn,
                addedAt: addedAt,
                playedAt: playedAt,
                playedInApp: playedInApp,
                playerSide: playerSide,
                analysedAt: analysedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GamesTable, Game>(table),
                  $$GamesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({evaluationsRefs = false, mistakesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (evaluationsRefs) db.evaluations,
                    if (mistakesRefs) db.mistakes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (evaluationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Game,
                          $GamesTable,
                          Evaluation,
                          $EvaluationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GamesTableReferences
                              ._evaluationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GamesTableReferences(
                                db,
                                table,
                                p0,
                              ).evaluationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'game_id',
                          typedResults: items,
                        ),
                      if (mistakesRefs)
                        await $_getPrefetchedDataByColumns<
                          Game,
                          $GamesTable,
                          Mistake,
                          $MistakesTable
                        >(
                          currentTable: table,
                          referencedTable: $$GamesTableReferences
                              ._mistakesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GamesTableReferences(
                                db,
                                table,
                                p0,
                              ).mistakesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'game_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GamesTable,
      Game,
      $$GamesTableFilterComposer,
      $$GamesTableOrderingComposer,
      $$GamesTableAnnotationComposer,
      $$GamesTableCreateCompanionBuilder,
      $$GamesTableUpdateCompanionBuilder,
      (Game, $$GamesTableReferences),
      Game,
      PrefetchHooks Function({bool evaluationsRefs, bool mistakesRefs})
    >;
typedef $$EvaluationsTableCreateCompanionBuilder =
    EvaluationsCompanion Function({
      required int gameId,
      required int ply,
      Value<int?> centipawns,
      Value<int?> mateIn,
      required String line,
      Value<int> rowid,
    });
typedef $$EvaluationsTableUpdateCompanionBuilder =
    EvaluationsCompanion Function({
      Value<int> gameId,
      Value<int> ply,
      Value<int?> centipawns,
      Value<int?> mateIn,
      Value<String> line,
      Value<int> rowid,
    });

final class $$EvaluationsTableReferences
    extends BaseReferences<_$AppDatabase, $EvaluationsTable, Evaluation> {
  $$EvaluationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GamesTable _gameIdTable(_$AppDatabase db) =>
      db.games.createAlias('evaluations__game_id__games__id');

  $$GamesTableProcessedTableManager get gameId {
    final $_column = $_itemColumn<int>('game_id')!;

    final manager = $$GamesTableTableManager(
      $_db,
      $_db.games,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gameIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EvaluationsTableFilterComposer
    extends Composer<_$AppDatabase, $EvaluationsTable> {
  $$EvaluationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get centipawns => $composableBuilder(
    column: $table.centipawns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mateIn => $composableBuilder(
    column: $table.mateIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnFilters(column),
  );

  $$GamesTableFilterComposer get gameId {
    final $$GamesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableFilterComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvaluationsTableOrderingComposer
    extends Composer<_$AppDatabase, $EvaluationsTable> {
  $$EvaluationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get centipawns => $composableBuilder(
    column: $table.centipawns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mateIn => $composableBuilder(
    column: $table.mateIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnOrderings(column),
  );

  $$GamesTableOrderingComposer get gameId {
    final $$GamesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableOrderingComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvaluationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EvaluationsTable> {
  $$EvaluationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ply =>
      $composableBuilder(column: $table.ply, builder: (column) => column);

  GeneratedColumn<int> get centipawns => $composableBuilder(
    column: $table.centipawns,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mateIn =>
      $composableBuilder(column: $table.mateIn, builder: (column) => column);

  GeneratedColumn<String> get line =>
      $composableBuilder(column: $table.line, builder: (column) => column);

  $$GamesTableAnnotationComposer get gameId {
    final $$GamesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableAnnotationComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EvaluationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EvaluationsTable,
          Evaluation,
          $$EvaluationsTableFilterComposer,
          $$EvaluationsTableOrderingComposer,
          $$EvaluationsTableAnnotationComposer,
          $$EvaluationsTableCreateCompanionBuilder,
          $$EvaluationsTableUpdateCompanionBuilder,
          (Evaluation, $$EvaluationsTableReferences),
          Evaluation,
          PrefetchHooks Function({bool gameId})
        > {
  $$EvaluationsTableTableManager(_$AppDatabase db, $EvaluationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EvaluationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EvaluationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EvaluationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> gameId = const Value.absent(),
                Value<int> ply = const Value.absent(),
                Value<int?> centipawns = const Value.absent(),
                Value<int?> mateIn = const Value.absent(),
                Value<String> line = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EvaluationsCompanion(
                gameId: gameId,
                ply: ply,
                centipawns: centipawns,
                mateIn: mateIn,
                line: line,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int gameId,
                required int ply,
                Value<int?> centipawns = const Value.absent(),
                Value<int?> mateIn = const Value.absent(),
                required String line,
                Value<int> rowid = const Value.absent(),
              }) => EvaluationsCompanion.insert(
                gameId: gameId,
                ply: ply,
                centipawns: centipawns,
                mateIn: mateIn,
                line: line,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EvaluationsTable, Evaluation>(table),
                  $$EvaluationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gameId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (gameId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.gameId,
                        referencedTable: $$EvaluationsTableReferences
                            ._gameIdTable(db),
                        referencedColumn: $$EvaluationsTableReferences
                            ._gameIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EvaluationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EvaluationsTable,
      Evaluation,
      $$EvaluationsTableFilterComposer,
      $$EvaluationsTableOrderingComposer,
      $$EvaluationsTableAnnotationComposer,
      $$EvaluationsTableCreateCompanionBuilder,
      $$EvaluationsTableUpdateCompanionBuilder,
      (Evaluation, $$EvaluationsTableReferences),
      Evaluation,
      PrefetchHooks Function({bool gameId})
    >;
typedef $$MistakesTableCreateCompanionBuilder = MistakesCompanion Function({
  Value<int> id,
  required int gameId,
  required int ply,
  required String fen,
  required String playedMove,
  required String bestMove,
  Value<String> acceptable,
  required double winChanceLoss,
  Value<String?> category,
});
typedef $$MistakesTableUpdateCompanionBuilder = MistakesCompanion Function({
  Value<int> id,
  Value<int> gameId,
  Value<int> ply,
  Value<String> fen,
  Value<String> playedMove,
  Value<String> bestMove,
  Value<String> acceptable,
  Value<double> winChanceLoss,
  Value<String?> category,
});

final class $$MistakesTableReferences
    extends BaseReferences<_$AppDatabase, $MistakesTable, Mistake> {
  $$MistakesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GamesTable _gameIdTable(_$AppDatabase db) =>
      db.games.createAlias('mistakes__game_id__games__id');

  $$GamesTableProcessedTableManager get gameId {
    final $_column = $_itemColumn<int>('game_id')!;

    final manager = $$GamesTableTableManager(
      $_db,
      $_db.games,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gameIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MistakesTableFilterComposer
    extends Composer<_$AppDatabase, $MistakesTable> {
  $$MistakesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fen => $composableBuilder(
    column: $table.fen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get playedMove => $composableBuilder(
    column: $table.playedMove,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bestMove => $composableBuilder(
    column: $table.bestMove,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get acceptable => $composableBuilder(
    column: $table.acceptable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get winChanceLoss => $composableBuilder(
    column: $table.winChanceLoss,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  $$GamesTableFilterComposer get gameId {
    final $$GamesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableFilterComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MistakesTableOrderingComposer
    extends Composer<_$AppDatabase, $MistakesTable> {
  $$MistakesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fen => $composableBuilder(
    column: $table.fen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get playedMove => $composableBuilder(
    column: $table.playedMove,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bestMove => $composableBuilder(
    column: $table.bestMove,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get acceptable => $composableBuilder(
    column: $table.acceptable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get winChanceLoss => $composableBuilder(
    column: $table.winChanceLoss,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  $$GamesTableOrderingComposer get gameId {
    final $$GamesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableOrderingComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MistakesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MistakesTable> {
  $$MistakesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ply =>
      $composableBuilder(column: $table.ply, builder: (column) => column);

  GeneratedColumn<String> get fen =>
      $composableBuilder(column: $table.fen, builder: (column) => column);

  GeneratedColumn<String> get playedMove => $composableBuilder(
    column: $table.playedMove,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bestMove =>
      $composableBuilder(column: $table.bestMove, builder: (column) => column);

  GeneratedColumn<String> get acceptable => $composableBuilder(
    column: $table.acceptable,
    builder: (column) => column,
  );

  GeneratedColumn<double> get winChanceLoss => $composableBuilder(
    column: $table.winChanceLoss,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  $$GamesTableAnnotationComposer get gameId {
    final $$GamesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.games,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GamesTableAnnotationComposer(
            $db: $db,
            $table: $db.games,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MistakesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MistakesTable,
          Mistake,
          $$MistakesTableFilterComposer,
          $$MistakesTableOrderingComposer,
          $$MistakesTableAnnotationComposer,
          $$MistakesTableCreateCompanionBuilder,
          $$MistakesTableUpdateCompanionBuilder,
          (Mistake, $$MistakesTableReferences),
          Mistake,
          PrefetchHooks Function({bool gameId})
        > {
  $$MistakesTableTableManager(_$AppDatabase db, $MistakesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MistakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MistakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MistakesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> gameId = const Value.absent(),
                Value<int> ply = const Value.absent(),
                Value<String> fen = const Value.absent(),
                Value<String> playedMove = const Value.absent(),
                Value<String> bestMove = const Value.absent(),
                Value<String> acceptable = const Value.absent(),
                Value<double> winChanceLoss = const Value.absent(),
                Value<String?> category = const Value.absent(),
              }) => MistakesCompanion(
                id: id,
                gameId: gameId,
                ply: ply,
                fen: fen,
                playedMove: playedMove,
                bestMove: bestMove,
                acceptable: acceptable,
                winChanceLoss: winChanceLoss,
                category: category,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int gameId,
                required int ply,
                required String fen,
                required String playedMove,
                required String bestMove,
                Value<String> acceptable = const Value.absent(),
                required double winChanceLoss,
                Value<String?> category = const Value.absent(),
              }) => MistakesCompanion.insert(
                id: id,
                gameId: gameId,
                ply: ply,
                fen: fen,
                playedMove: playedMove,
                bestMove: bestMove,
                acceptable: acceptable,
                winChanceLoss: winChanceLoss,
                category: category,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MistakesTable, Mistake>(table),
                  $$MistakesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gameId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (gameId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.gameId,
                        referencedTable: $$MistakesTableReferences._gameIdTable(
                          db,
                        ),
                        referencedColumn: $$MistakesTableReferences
                            ._gameIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MistakesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MistakesTable,
      Mistake,
      $$MistakesTableFilterComposer,
      $$MistakesTableOrderingComposer,
      $$MistakesTableAnnotationComposer,
      $$MistakesTableCreateCompanionBuilder,
      $$MistakesTableUpdateCompanionBuilder,
      (Mistake, $$MistakesTableReferences),
      Mistake,
      PrefetchHooks Function({bool gameId})
    >;
typedef $$SkillsTableCreateCompanionBuilder = SkillsCompanion Function({
  required String tag,
  required int evidenceCount,
  required double score,
  Value<int> rowid,
});
typedef $$SkillsTableUpdateCompanionBuilder = SkillsCompanion Function({
  Value<String> tag,
  Value<int> evidenceCount,
  Value<double> score,
  Value<int> rowid,
});

class $$SkillsTableFilterComposer
    extends Composer<_$AppDatabase, $SkillsTable> {
  $$SkillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get evidenceCount => $composableBuilder(
    column: $table.evidenceCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SkillsTableOrderingComposer
    extends Composer<_$AppDatabase, $SkillsTable> {
  $$SkillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get evidenceCount => $composableBuilder(
    column: $table.evidenceCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SkillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SkillsTable> {
  $$SkillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<int> get evidenceCount => $composableBuilder(
    column: $table.evidenceCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);
}

class $$SkillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SkillsTable,
          Skill,
          $$SkillsTableFilterComposer,
          $$SkillsTableOrderingComposer,
          $$SkillsTableAnnotationComposer,
          $$SkillsTableCreateCompanionBuilder,
          $$SkillsTableUpdateCompanionBuilder,
          (Skill, BaseReferences<_$AppDatabase, $SkillsTable, Skill>),
          Skill,
          PrefetchHooks Function()
        > {
  $$SkillsTableTableManager(_$AppDatabase db, $SkillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SkillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SkillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SkillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tag = const Value.absent(),
                Value<int> evidenceCount = const Value.absent(),
                Value<double> score = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SkillsCompanion(
                tag: tag,
                evidenceCount: evidenceCount,
                score: score,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tag,
                required int evidenceCount,
                required double score,
                Value<int> rowid = const Value.absent(),
              }) => SkillsCompanion.insert(
                tag: tag,
                evidenceCount: evidenceCount,
                score: score,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SkillsTable, Skill>(table),
                  BaseReferences<_$AppDatabase, $SkillsTable, Skill>(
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

typedef $$SkillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SkillsTable,
      Skill,
      $$SkillsTableFilterComposer,
      $$SkillsTableOrderingComposer,
      $$SkillsTableAnnotationComposer,
      $$SkillsTableCreateCompanionBuilder,
      $$SkillsTableUpdateCompanionBuilder,
      (Skill, BaseReferences<_$AppDatabase, $SkillsTable, Skill>),
      Skill,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AttemptsTableTableManager get attempts =>
      $$AttemptsTableTableManager(_db, _db.attempts);
  $$ReviewsTableTableManager get reviews =>
      $$ReviewsTableTableManager(_db, _db.reviews);
  $$GamesTableTableManager get games =>
      $$GamesTableTableManager(_db, _db.games);
  $$EvaluationsTableTableManager get evaluations =>
      $$EvaluationsTableTableManager(_db, _db.evaluations);
  $$MistakesTableTableManager get mistakes =>
      $$MistakesTableTableManager(_db, _db.mistakes);
  $$SkillsTableTableManager get skills =>
      $$SkillsTableTableManager(_db, _db.skills);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
