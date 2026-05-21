// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CycleLogRecordsTable extends CycleLogRecords
    with TableInfo<$CycleLogRecordsTable, CycleLogRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CycleLogRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _logDateMeta = const VerificationMeta(
    'logDate',
  );
  @override
  late final GeneratedColumn<DateTime> logDate = GeneratedColumn<DateTime>(
    'log_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _flowLevelMeta = const VerificationMeta(
    'flowLevel',
  );
  @override
  late final GeneratedColumn<int> flowLevel = GeneratedColumn<int>(
    'flow_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _symptomTagsJsonMeta = const VerificationMeta(
    'symptomTagsJson',
  );
  @override
  late final GeneratedColumn<String> symptomTagsJson = GeneratedColumn<String>(
    'symptom_tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('[]'),
  );
  static const VerificationMeta _moodTagMeta = const VerificationMeta(
    'moodTag',
  );
  @override
  late final GeneratedColumn<String> moodTag = GeneratedColumn<String>(
    'mood_tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _energyLevelMeta = const VerificationMeta(
    'energyLevel',
  );
  @override
  late final GeneratedColumn<int> energyLevel = GeneratedColumn<int>(
    'energy_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    logDate,
    flowLevel,
    symptomTagsJson,
    moodTag,
    energyLevel,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_log_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleLogRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('log_date')) {
      context.handle(
        _logDateMeta,
        logDate.isAcceptableOrUnknown(data['log_date']!, _logDateMeta),
      );
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    if (data.containsKey('flow_level')) {
      context.handle(
        _flowLevelMeta,
        flowLevel.isAcceptableOrUnknown(data['flow_level']!, _flowLevelMeta),
      );
    }
    if (data.containsKey('symptom_tags_json')) {
      context.handle(
        _symptomTagsJsonMeta,
        symptomTagsJson.isAcceptableOrUnknown(
          data['symptom_tags_json']!,
          _symptomTagsJsonMeta,
        ),
      );
    }
    if (data.containsKey('mood_tag')) {
      context.handle(
        _moodTagMeta,
        moodTag.isAcceptableOrUnknown(data['mood_tag']!, _moodTagMeta),
      );
    }
    if (data.containsKey('energy_level')) {
      context.handle(
        _energyLevelMeta,
        energyLevel.isAcceptableOrUnknown(
          data['energy_level']!,
          _energyLevelMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CycleLogRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleLogRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      logDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}log_date'],
      )!,
      flowLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}flow_level'],
      ),
      symptomTagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptom_tags_json'],
      )!,
      moodTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood_tag'],
      ),
      energyLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy_level'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CycleLogRecordsTable createAlias(String alias) {
    return $CycleLogRecordsTable(attachedDatabase, alias);
  }
}

class CycleLogRecord extends DataClass implements Insertable<CycleLogRecord> {
  final int id;
  final DateTime logDate;
  final int? flowLevel;
  final String symptomTagsJson;
  final String? moodTag;
  final int? energyLevel;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CycleLogRecord({
    required this.id,
    required this.logDate,
    this.flowLevel,
    required this.symptomTagsJson,
    this.moodTag,
    this.energyLevel,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['log_date'] = Variable<DateTime>(logDate);
    if (!nullToAbsent || flowLevel != null) {
      map['flow_level'] = Variable<int>(flowLevel);
    }
    map['symptom_tags_json'] = Variable<String>(symptomTagsJson);
    if (!nullToAbsent || moodTag != null) {
      map['mood_tag'] = Variable<String>(moodTag);
    }
    if (!nullToAbsent || energyLevel != null) {
      map['energy_level'] = Variable<int>(energyLevel);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CycleLogRecordsCompanion toCompanion(bool nullToAbsent) {
    return CycleLogRecordsCompanion(
      id: Value(id),
      logDate: Value(logDate),
      flowLevel: flowLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(flowLevel),
      symptomTagsJson: Value(symptomTagsJson),
      moodTag: moodTag == null && nullToAbsent
          ? const Value.absent()
          : Value(moodTag),
      energyLevel: energyLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(energyLevel),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CycleLogRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleLogRecord(
      id: serializer.fromJson<int>(json['id']),
      logDate: serializer.fromJson<DateTime>(json['logDate']),
      flowLevel: serializer.fromJson<int?>(json['flowLevel']),
      symptomTagsJson: serializer.fromJson<String>(json['symptomTagsJson']),
      moodTag: serializer.fromJson<String?>(json['moodTag']),
      energyLevel: serializer.fromJson<int?>(json['energyLevel']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'logDate': serializer.toJson<DateTime>(logDate),
      'flowLevel': serializer.toJson<int?>(flowLevel),
      'symptomTagsJson': serializer.toJson<String>(symptomTagsJson),
      'moodTag': serializer.toJson<String?>(moodTag),
      'energyLevel': serializer.toJson<int?>(energyLevel),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CycleLogRecord copyWith({
    int? id,
    DateTime? logDate,
    Value<int?> flowLevel = const Value.absent(),
    String? symptomTagsJson,
    Value<String?> moodTag = const Value.absent(),
    Value<int?> energyLevel = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CycleLogRecord(
    id: id ?? this.id,
    logDate: logDate ?? this.logDate,
    flowLevel: flowLevel.present ? flowLevel.value : this.flowLevel,
    symptomTagsJson: symptomTagsJson ?? this.symptomTagsJson,
    moodTag: moodTag.present ? moodTag.value : this.moodTag,
    energyLevel: energyLevel.present ? energyLevel.value : this.energyLevel,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CycleLogRecord copyWithCompanion(CycleLogRecordsCompanion data) {
    return CycleLogRecord(
      id: data.id.present ? data.id.value : this.id,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
      flowLevel: data.flowLevel.present ? data.flowLevel.value : this.flowLevel,
      symptomTagsJson: data.symptomTagsJson.present
          ? data.symptomTagsJson.value
          : this.symptomTagsJson,
      moodTag: data.moodTag.present ? data.moodTag.value : this.moodTag,
      energyLevel: data.energyLevel.present
          ? data.energyLevel.value
          : this.energyLevel,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleLogRecord(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('flowLevel: $flowLevel, ')
          ..write('symptomTagsJson: $symptomTagsJson, ')
          ..write('moodTag: $moodTag, ')
          ..write('energyLevel: $energyLevel, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    logDate,
    flowLevel,
    symptomTagsJson,
    moodTag,
    energyLevel,
    note,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleLogRecord &&
          other.id == this.id &&
          other.logDate == this.logDate &&
          other.flowLevel == this.flowLevel &&
          other.symptomTagsJson == this.symptomTagsJson &&
          other.moodTag == this.moodTag &&
          other.energyLevel == this.energyLevel &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CycleLogRecordsCompanion extends UpdateCompanion<CycleLogRecord> {
  final Value<int> id;
  final Value<DateTime> logDate;
  final Value<int?> flowLevel;
  final Value<String> symptomTagsJson;
  final Value<String?> moodTag;
  final Value<int?> energyLevel;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const CycleLogRecordsCompanion({
    this.id = const Value.absent(),
    this.logDate = const Value.absent(),
    this.flowLevel = const Value.absent(),
    this.symptomTagsJson = const Value.absent(),
    this.moodTag = const Value.absent(),
    this.energyLevel = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CycleLogRecordsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime logDate,
    this.flowLevel = const Value.absent(),
    this.symptomTagsJson = const Value.absent(),
    this.moodTag = const Value.absent(),
    this.energyLevel = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : logDate = Value(logDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CycleLogRecord> custom({
    Expression<int>? id,
    Expression<DateTime>? logDate,
    Expression<int>? flowLevel,
    Expression<String>? symptomTagsJson,
    Expression<String>? moodTag,
    Expression<int>? energyLevel,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (logDate != null) 'log_date': logDate,
      if (flowLevel != null) 'flow_level': flowLevel,
      if (symptomTagsJson != null) 'symptom_tags_json': symptomTagsJson,
      if (moodTag != null) 'mood_tag': moodTag,
      if (energyLevel != null) 'energy_level': energyLevel,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CycleLogRecordsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? logDate,
    Value<int?>? flowLevel,
    Value<String>? symptomTagsJson,
    Value<String?>? moodTag,
    Value<int?>? energyLevel,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return CycleLogRecordsCompanion(
      id: id ?? this.id,
      logDate: logDate ?? this.logDate,
      flowLevel: flowLevel ?? this.flowLevel,
      symptomTagsJson: symptomTagsJson ?? this.symptomTagsJson,
      moodTag: moodTag ?? this.moodTag,
      energyLevel: energyLevel ?? this.energyLevel,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (logDate.present) {
      map['log_date'] = Variable<DateTime>(logDate.value);
    }
    if (flowLevel.present) {
      map['flow_level'] = Variable<int>(flowLevel.value);
    }
    if (symptomTagsJson.present) {
      map['symptom_tags_json'] = Variable<String>(symptomTagsJson.value);
    }
    if (moodTag.present) {
      map['mood_tag'] = Variable<String>(moodTag.value);
    }
    if (energyLevel.present) {
      map['energy_level'] = Variable<int>(energyLevel.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleLogRecordsCompanion(')
          ..write('id: $id, ')
          ..write('logDate: $logDate, ')
          ..write('flowLevel: $flowLevel, ')
          ..write('symptomTagsJson: $symptomTagsJson, ')
          ..write('moodTag: $moodTag, ')
          ..write('energyLevel: $energyLevel, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsRecordsTable extends UserSettingsRecords
    with TableInfo<$UserSettingsRecordsTable, UserSettingsRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _lastPeriodStartDateMeta =
      const VerificationMeta('lastPeriodStartDate');
  @override
  late final GeneratedColumn<DateTime> lastPeriodStartDate =
      GeneratedColumn<DateTime>(
        'last_period_start_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _usualCycleLengthDaysMeta =
      const VerificationMeta('usualCycleLengthDays');
  @override
  late final GeneratedColumn<int> usualCycleLengthDays = GeneratedColumn<int>(
    'usual_cycle_length_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usualPeriodLengthDaysMeta =
      const VerificationMeta('usualPeriodLengthDays');
  @override
  late final GeneratedColumn<int> usualPeriodLengthDays = GeneratedColumn<int>(
    'usual_period_length_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discreetModeEnabledMeta =
      const VerificationMeta('discreetModeEnabled');
  @override
  late final GeneratedColumn<bool> discreetModeEnabled = GeneratedColumn<bool>(
    'discreet_mode_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("discreet_mode_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _reducedMotionEnabledMeta =
      const VerificationMeta('reducedMotionEnabled');
  @override
  late final GeneratedColumn<bool> reducedMotionEnabled = GeneratedColumn<bool>(
    'reduced_motion_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reduced_motion_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _periodReminderEnabledMeta =
      const VerificationMeta('periodReminderEnabled');
  @override
  late final GeneratedColumn<bool> periodReminderEnabled =
      GeneratedColumn<bool>(
        'period_reminder_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("period_reminder_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant<bool>(false),
      );
  static const VerificationMeta _checkInReminderEnabledMeta =
      const VerificationMeta('checkInReminderEnabled');
  @override
  late final GeneratedColumn<bool> checkInReminderEnabled =
      GeneratedColumn<bool>(
        'check_in_reminder_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("check_in_reminder_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant<bool>(false),
      );
  static const VerificationMeta _reminderHourMeta = const VerificationMeta(
    'reminderHour',
  );
  @override
  late final GeneratedColumn<int> reminderHour = GeneratedColumn<int>(
    'reminder_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(20),
  );
  static const VerificationMeta _reminderMinuteMeta = const VerificationMeta(
    'reminderMinute',
  );
  @override
  late final GeneratedColumn<int> reminderMinute = GeneratedColumn<int>(
    'reminder_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _periodReminderLeadDaysMeta =
      const VerificationMeta('periodReminderLeadDays');
  @override
  late final GeneratedColumn<int> periodReminderLeadDays = GeneratedColumn<int>(
    'period_reminder_lead_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(2),
  );
  static const VerificationMeta _discreetNotificationLabelMeta =
      const VerificationMeta('discreetNotificationLabel');
  @override
  late final GeneratedColumn<String> discreetNotificationLabel =
      GeneratedColumn<String>(
        'discreet_notification_label',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant<String>('Private reminder'),
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    onboardingCompleted,
    lastPeriodStartDate,
    usualCycleLengthDays,
    usualPeriodLengthDays,
    discreetModeEnabled,
    reducedMotionEnabled,
    notificationsEnabled,
    periodReminderEnabled,
    checkInReminderEnabled,
    reminderHour,
    reminderMinute,
    periodReminderLeadDays,
    discreetNotificationLabel,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSettingsRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('last_period_start_date')) {
      context.handle(
        _lastPeriodStartDateMeta,
        lastPeriodStartDate.isAcceptableOrUnknown(
          data['last_period_start_date']!,
          _lastPeriodStartDateMeta,
        ),
      );
    }
    if (data.containsKey('usual_cycle_length_days')) {
      context.handle(
        _usualCycleLengthDaysMeta,
        usualCycleLengthDays.isAcceptableOrUnknown(
          data['usual_cycle_length_days']!,
          _usualCycleLengthDaysMeta,
        ),
      );
    }
    if (data.containsKey('usual_period_length_days')) {
      context.handle(
        _usualPeriodLengthDaysMeta,
        usualPeriodLengthDays.isAcceptableOrUnknown(
          data['usual_period_length_days']!,
          _usualPeriodLengthDaysMeta,
        ),
      );
    }
    if (data.containsKey('discreet_mode_enabled')) {
      context.handle(
        _discreetModeEnabledMeta,
        discreetModeEnabled.isAcceptableOrUnknown(
          data['discreet_mode_enabled']!,
          _discreetModeEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reduced_motion_enabled')) {
      context.handle(
        _reducedMotionEnabledMeta,
        reducedMotionEnabled.isAcceptableOrUnknown(
          data['reduced_motion_enabled']!,
          _reducedMotionEnabledMeta,
        ),
      );
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('period_reminder_enabled')) {
      context.handle(
        _periodReminderEnabledMeta,
        periodReminderEnabled.isAcceptableOrUnknown(
          data['period_reminder_enabled']!,
          _periodReminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('check_in_reminder_enabled')) {
      context.handle(
        _checkInReminderEnabledMeta,
        checkInReminderEnabled.isAcceptableOrUnknown(
          data['check_in_reminder_enabled']!,
          _checkInReminderEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reminder_hour')) {
      context.handle(
        _reminderHourMeta,
        reminderHour.isAcceptableOrUnknown(
          data['reminder_hour']!,
          _reminderHourMeta,
        ),
      );
    }
    if (data.containsKey('reminder_minute')) {
      context.handle(
        _reminderMinuteMeta,
        reminderMinute.isAcceptableOrUnknown(
          data['reminder_minute']!,
          _reminderMinuteMeta,
        ),
      );
    }
    if (data.containsKey('period_reminder_lead_days')) {
      context.handle(
        _periodReminderLeadDaysMeta,
        periodReminderLeadDays.isAcceptableOrUnknown(
          data['period_reminder_lead_days']!,
          _periodReminderLeadDaysMeta,
        ),
      );
    }
    if (data.containsKey('discreet_notification_label')) {
      context.handle(
        _discreetNotificationLabelMeta,
        discreetNotificationLabel.isAcceptableOrUnknown(
          data['discreet_notification_label']!,
          _discreetNotificationLabelMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserSettingsRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSettingsRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      lastPeriodStartDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_period_start_date'],
      ),
      usualCycleLengthDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usual_cycle_length_days'],
      ),
      usualPeriodLengthDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usual_period_length_days'],
      ),
      discreetModeEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}discreet_mode_enabled'],
      )!,
      reducedMotionEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reduced_motion_enabled'],
      )!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
      periodReminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}period_reminder_enabled'],
      )!,
      checkInReminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}check_in_reminder_enabled'],
      )!,
      reminderHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_hour'],
      )!,
      reminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minute'],
      )!,
      periodReminderLeadDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_reminder_lead_days'],
      )!,
      discreetNotificationLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discreet_notification_label'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserSettingsRecordsTable createAlias(String alias) {
    return $UserSettingsRecordsTable(attachedDatabase, alias);
  }
}

class UserSettingsRecord extends DataClass
    implements Insertable<UserSettingsRecord> {
  final int id;
  final bool onboardingCompleted;
  final DateTime? lastPeriodStartDate;
  final int? usualCycleLengthDays;
  final int? usualPeriodLengthDays;
  final bool discreetModeEnabled;
  final bool reducedMotionEnabled;
  final bool notificationsEnabled;
  final bool periodReminderEnabled;
  final bool checkInReminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final int periodReminderLeadDays;
  final String discreetNotificationLabel;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserSettingsRecord({
    required this.id,
    required this.onboardingCompleted,
    this.lastPeriodStartDate,
    this.usualCycleLengthDays,
    this.usualPeriodLengthDays,
    required this.discreetModeEnabled,
    required this.reducedMotionEnabled,
    required this.notificationsEnabled,
    required this.periodReminderEnabled,
    required this.checkInReminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    required this.periodReminderLeadDays,
    required this.discreetNotificationLabel,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    if (!nullToAbsent || lastPeriodStartDate != null) {
      map['last_period_start_date'] = Variable<DateTime>(lastPeriodStartDate);
    }
    if (!nullToAbsent || usualCycleLengthDays != null) {
      map['usual_cycle_length_days'] = Variable<int>(usualCycleLengthDays);
    }
    if (!nullToAbsent || usualPeriodLengthDays != null) {
      map['usual_period_length_days'] = Variable<int>(usualPeriodLengthDays);
    }
    map['discreet_mode_enabled'] = Variable<bool>(discreetModeEnabled);
    map['reduced_motion_enabled'] = Variable<bool>(reducedMotionEnabled);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['period_reminder_enabled'] = Variable<bool>(periodReminderEnabled);
    map['check_in_reminder_enabled'] = Variable<bool>(checkInReminderEnabled);
    map['reminder_hour'] = Variable<int>(reminderHour);
    map['reminder_minute'] = Variable<int>(reminderMinute);
    map['period_reminder_lead_days'] = Variable<int>(periodReminderLeadDays);
    map['discreet_notification_label'] = Variable<String>(
      discreetNotificationLabel,
    );
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserSettingsRecordsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsRecordsCompanion(
      id: Value(id),
      onboardingCompleted: Value(onboardingCompleted),
      lastPeriodStartDate: lastPeriodStartDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPeriodStartDate),
      usualCycleLengthDays: usualCycleLengthDays == null && nullToAbsent
          ? const Value.absent()
          : Value(usualCycleLengthDays),
      usualPeriodLengthDays: usualPeriodLengthDays == null && nullToAbsent
          ? const Value.absent()
          : Value(usualPeriodLengthDays),
      discreetModeEnabled: Value(discreetModeEnabled),
      reducedMotionEnabled: Value(reducedMotionEnabled),
      notificationsEnabled: Value(notificationsEnabled),
      periodReminderEnabled: Value(periodReminderEnabled),
      checkInReminderEnabled: Value(checkInReminderEnabled),
      reminderHour: Value(reminderHour),
      reminderMinute: Value(reminderMinute),
      periodReminderLeadDays: Value(periodReminderLeadDays),
      discreetNotificationLabel: Value(discreetNotificationLabel),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserSettingsRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSettingsRecord(
      id: serializer.fromJson<int>(json['id']),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      lastPeriodStartDate: serializer.fromJson<DateTime?>(
        json['lastPeriodStartDate'],
      ),
      usualCycleLengthDays: serializer.fromJson<int?>(
        json['usualCycleLengthDays'],
      ),
      usualPeriodLengthDays: serializer.fromJson<int?>(
        json['usualPeriodLengthDays'],
      ),
      discreetModeEnabled: serializer.fromJson<bool>(
        json['discreetModeEnabled'],
      ),
      reducedMotionEnabled: serializer.fromJson<bool>(
        json['reducedMotionEnabled'],
      ),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
      periodReminderEnabled: serializer.fromJson<bool>(
        json['periodReminderEnabled'],
      ),
      checkInReminderEnabled: serializer.fromJson<bool>(
        json['checkInReminderEnabled'],
      ),
      reminderHour: serializer.fromJson<int>(json['reminderHour']),
      reminderMinute: serializer.fromJson<int>(json['reminderMinute']),
      periodReminderLeadDays: serializer.fromJson<int>(
        json['periodReminderLeadDays'],
      ),
      discreetNotificationLabel: serializer.fromJson<String>(
        json['discreetNotificationLabel'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'lastPeriodStartDate': serializer.toJson<DateTime?>(lastPeriodStartDate),
      'usualCycleLengthDays': serializer.toJson<int?>(usualCycleLengthDays),
      'usualPeriodLengthDays': serializer.toJson<int?>(usualPeriodLengthDays),
      'discreetModeEnabled': serializer.toJson<bool>(discreetModeEnabled),
      'reducedMotionEnabled': serializer.toJson<bool>(reducedMotionEnabled),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'periodReminderEnabled': serializer.toJson<bool>(periodReminderEnabled),
      'checkInReminderEnabled': serializer.toJson<bool>(checkInReminderEnabled),
      'reminderHour': serializer.toJson<int>(reminderHour),
      'reminderMinute': serializer.toJson<int>(reminderMinute),
      'periodReminderLeadDays': serializer.toJson<int>(periodReminderLeadDays),
      'discreetNotificationLabel': serializer.toJson<String>(
        discreetNotificationLabel,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserSettingsRecord copyWith({
    int? id,
    bool? onboardingCompleted,
    Value<DateTime?> lastPeriodStartDate = const Value.absent(),
    Value<int?> usualCycleLengthDays = const Value.absent(),
    Value<int?> usualPeriodLengthDays = const Value.absent(),
    bool? discreetModeEnabled,
    bool? reducedMotionEnabled,
    bool? notificationsEnabled,
    bool? periodReminderEnabled,
    bool? checkInReminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    int? periodReminderLeadDays,
    String? discreetNotificationLabel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => UserSettingsRecord(
    id: id ?? this.id,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    lastPeriodStartDate: lastPeriodStartDate.present
        ? lastPeriodStartDate.value
        : this.lastPeriodStartDate,
    usualCycleLengthDays: usualCycleLengthDays.present
        ? usualCycleLengthDays.value
        : this.usualCycleLengthDays,
    usualPeriodLengthDays: usualPeriodLengthDays.present
        ? usualPeriodLengthDays.value
        : this.usualPeriodLengthDays,
    discreetModeEnabled: discreetModeEnabled ?? this.discreetModeEnabled,
    reducedMotionEnabled: reducedMotionEnabled ?? this.reducedMotionEnabled,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    periodReminderEnabled: periodReminderEnabled ?? this.periodReminderEnabled,
    checkInReminderEnabled:
        checkInReminderEnabled ?? this.checkInReminderEnabled,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    periodReminderLeadDays:
        periodReminderLeadDays ?? this.periodReminderLeadDays,
    discreetNotificationLabel:
        discreetNotificationLabel ?? this.discreetNotificationLabel,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserSettingsRecord copyWithCompanion(UserSettingsRecordsCompanion data) {
    return UserSettingsRecord(
      id: data.id.present ? data.id.value : this.id,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      lastPeriodStartDate: data.lastPeriodStartDate.present
          ? data.lastPeriodStartDate.value
          : this.lastPeriodStartDate,
      usualCycleLengthDays: data.usualCycleLengthDays.present
          ? data.usualCycleLengthDays.value
          : this.usualCycleLengthDays,
      usualPeriodLengthDays: data.usualPeriodLengthDays.present
          ? data.usualPeriodLengthDays.value
          : this.usualPeriodLengthDays,
      discreetModeEnabled: data.discreetModeEnabled.present
          ? data.discreetModeEnabled.value
          : this.discreetModeEnabled,
      reducedMotionEnabled: data.reducedMotionEnabled.present
          ? data.reducedMotionEnabled.value
          : this.reducedMotionEnabled,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      periodReminderEnabled: data.periodReminderEnabled.present
          ? data.periodReminderEnabled.value
          : this.periodReminderEnabled,
      checkInReminderEnabled: data.checkInReminderEnabled.present
          ? data.checkInReminderEnabled.value
          : this.checkInReminderEnabled,
      reminderHour: data.reminderHour.present
          ? data.reminderHour.value
          : this.reminderHour,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
      periodReminderLeadDays: data.periodReminderLeadDays.present
          ? data.periodReminderLeadDays.value
          : this.periodReminderLeadDays,
      discreetNotificationLabel: data.discreetNotificationLabel.present
          ? data.discreetNotificationLabel.value
          : this.discreetNotificationLabel,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsRecord(')
          ..write('id: $id, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('lastPeriodStartDate: $lastPeriodStartDate, ')
          ..write('usualCycleLengthDays: $usualCycleLengthDays, ')
          ..write('usualPeriodLengthDays: $usualPeriodLengthDays, ')
          ..write('discreetModeEnabled: $discreetModeEnabled, ')
          ..write('reducedMotionEnabled: $reducedMotionEnabled, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('periodReminderEnabled: $periodReminderEnabled, ')
          ..write('checkInReminderEnabled: $checkInReminderEnabled, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('periodReminderLeadDays: $periodReminderLeadDays, ')
          ..write('discreetNotificationLabel: $discreetNotificationLabel, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    onboardingCompleted,
    lastPeriodStartDate,
    usualCycleLengthDays,
    usualPeriodLengthDays,
    discreetModeEnabled,
    reducedMotionEnabled,
    notificationsEnabled,
    periodReminderEnabled,
    checkInReminderEnabled,
    reminderHour,
    reminderMinute,
    periodReminderLeadDays,
    discreetNotificationLabel,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSettingsRecord &&
          other.id == this.id &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.lastPeriodStartDate == this.lastPeriodStartDate &&
          other.usualCycleLengthDays == this.usualCycleLengthDays &&
          other.usualPeriodLengthDays == this.usualPeriodLengthDays &&
          other.discreetModeEnabled == this.discreetModeEnabled &&
          other.reducedMotionEnabled == this.reducedMotionEnabled &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.periodReminderEnabled == this.periodReminderEnabled &&
          other.checkInReminderEnabled == this.checkInReminderEnabled &&
          other.reminderHour == this.reminderHour &&
          other.reminderMinute == this.reminderMinute &&
          other.periodReminderLeadDays == this.periodReminderLeadDays &&
          other.discreetNotificationLabel == this.discreetNotificationLabel &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserSettingsRecordsCompanion extends UpdateCompanion<UserSettingsRecord> {
  final Value<int> id;
  final Value<bool> onboardingCompleted;
  final Value<DateTime?> lastPeriodStartDate;
  final Value<int?> usualCycleLengthDays;
  final Value<int?> usualPeriodLengthDays;
  final Value<bool> discreetModeEnabled;
  final Value<bool> reducedMotionEnabled;
  final Value<bool> notificationsEnabled;
  final Value<bool> periodReminderEnabled;
  final Value<bool> checkInReminderEnabled;
  final Value<int> reminderHour;
  final Value<int> reminderMinute;
  final Value<int> periodReminderLeadDays;
  final Value<String> discreetNotificationLabel;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const UserSettingsRecordsCompanion({
    this.id = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.lastPeriodStartDate = const Value.absent(),
    this.usualCycleLengthDays = const Value.absent(),
    this.usualPeriodLengthDays = const Value.absent(),
    this.discreetModeEnabled = const Value.absent(),
    this.reducedMotionEnabled = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.periodReminderEnabled = const Value.absent(),
    this.checkInReminderEnabled = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.periodReminderLeadDays = const Value.absent(),
    this.discreetNotificationLabel = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UserSettingsRecordsCompanion.insert({
    this.id = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.lastPeriodStartDate = const Value.absent(),
    this.usualCycleLengthDays = const Value.absent(),
    this.usualPeriodLengthDays = const Value.absent(),
    this.discreetModeEnabled = const Value.absent(),
    this.reducedMotionEnabled = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.periodReminderEnabled = const Value.absent(),
    this.checkInReminderEnabled = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.periodReminderLeadDays = const Value.absent(),
    this.discreetNotificationLabel = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<UserSettingsRecord> custom({
    Expression<int>? id,
    Expression<bool>? onboardingCompleted,
    Expression<DateTime>? lastPeriodStartDate,
    Expression<int>? usualCycleLengthDays,
    Expression<int>? usualPeriodLengthDays,
    Expression<bool>? discreetModeEnabled,
    Expression<bool>? reducedMotionEnabled,
    Expression<bool>? notificationsEnabled,
    Expression<bool>? periodReminderEnabled,
    Expression<bool>? checkInReminderEnabled,
    Expression<int>? reminderHour,
    Expression<int>? reminderMinute,
    Expression<int>? periodReminderLeadDays,
    Expression<String>? discreetNotificationLabel,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (lastPeriodStartDate != null)
        'last_period_start_date': lastPeriodStartDate,
      if (usualCycleLengthDays != null)
        'usual_cycle_length_days': usualCycleLengthDays,
      if (usualPeriodLengthDays != null)
        'usual_period_length_days': usualPeriodLengthDays,
      if (discreetModeEnabled != null)
        'discreet_mode_enabled': discreetModeEnabled,
      if (reducedMotionEnabled != null)
        'reduced_motion_enabled': reducedMotionEnabled,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (periodReminderEnabled != null)
        'period_reminder_enabled': periodReminderEnabled,
      if (checkInReminderEnabled != null)
        'check_in_reminder_enabled': checkInReminderEnabled,
      if (reminderHour != null) 'reminder_hour': reminderHour,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
      if (periodReminderLeadDays != null)
        'period_reminder_lead_days': periodReminderLeadDays,
      if (discreetNotificationLabel != null)
        'discreet_notification_label': discreetNotificationLabel,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UserSettingsRecordsCompanion copyWith({
    Value<int>? id,
    Value<bool>? onboardingCompleted,
    Value<DateTime?>? lastPeriodStartDate,
    Value<int?>? usualCycleLengthDays,
    Value<int?>? usualPeriodLengthDays,
    Value<bool>? discreetModeEnabled,
    Value<bool>? reducedMotionEnabled,
    Value<bool>? notificationsEnabled,
    Value<bool>? periodReminderEnabled,
    Value<bool>? checkInReminderEnabled,
    Value<int>? reminderHour,
    Value<int>? reminderMinute,
    Value<int>? periodReminderLeadDays,
    Value<String>? discreetNotificationLabel,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return UserSettingsRecordsCompanion(
      id: id ?? this.id,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      lastPeriodStartDate: lastPeriodStartDate ?? this.lastPeriodStartDate,
      usualCycleLengthDays: usualCycleLengthDays ?? this.usualCycleLengthDays,
      usualPeriodLengthDays:
          usualPeriodLengthDays ?? this.usualPeriodLengthDays,
      discreetModeEnabled: discreetModeEnabled ?? this.discreetModeEnabled,
      reducedMotionEnabled: reducedMotionEnabled ?? this.reducedMotionEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      periodReminderEnabled:
          periodReminderEnabled ?? this.periodReminderEnabled,
      checkInReminderEnabled:
          checkInReminderEnabled ?? this.checkInReminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      periodReminderLeadDays:
          periodReminderLeadDays ?? this.periodReminderLeadDays,
      discreetNotificationLabel:
          discreetNotificationLabel ?? this.discreetNotificationLabel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (lastPeriodStartDate.present) {
      map['last_period_start_date'] = Variable<DateTime>(
        lastPeriodStartDate.value,
      );
    }
    if (usualCycleLengthDays.present) {
      map['usual_cycle_length_days'] = Variable<int>(
        usualCycleLengthDays.value,
      );
    }
    if (usualPeriodLengthDays.present) {
      map['usual_period_length_days'] = Variable<int>(
        usualPeriodLengthDays.value,
      );
    }
    if (discreetModeEnabled.present) {
      map['discreet_mode_enabled'] = Variable<bool>(discreetModeEnabled.value);
    }
    if (reducedMotionEnabled.present) {
      map['reduced_motion_enabled'] = Variable<bool>(
        reducedMotionEnabled.value,
      );
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (periodReminderEnabled.present) {
      map['period_reminder_enabled'] = Variable<bool>(
        periodReminderEnabled.value,
      );
    }
    if (checkInReminderEnabled.present) {
      map['check_in_reminder_enabled'] = Variable<bool>(
        checkInReminderEnabled.value,
      );
    }
    if (reminderHour.present) {
      map['reminder_hour'] = Variable<int>(reminderHour.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    if (periodReminderLeadDays.present) {
      map['period_reminder_lead_days'] = Variable<int>(
        periodReminderLeadDays.value,
      );
    }
    if (discreetNotificationLabel.present) {
      map['discreet_notification_label'] = Variable<String>(
        discreetNotificationLabel.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsRecordsCompanion(')
          ..write('id: $id, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('lastPeriodStartDate: $lastPeriodStartDate, ')
          ..write('usualCycleLengthDays: $usualCycleLengthDays, ')
          ..write('usualPeriodLengthDays: $usualPeriodLengthDays, ')
          ..write('discreetModeEnabled: $discreetModeEnabled, ')
          ..write('reducedMotionEnabled: $reducedMotionEnabled, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('periodReminderEnabled: $periodReminderEnabled, ')
          ..write('checkInReminderEnabled: $checkInReminderEnabled, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('periodReminderLeadDays: $periodReminderLeadDays, ')
          ..write('discreetNotificationLabel: $discreetNotificationLabel, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CycleLogRecordsTable cycleLogRecords = $CycleLogRecordsTable(
    this,
  );
  late final $UserSettingsRecordsTable userSettingsRecords =
      $UserSettingsRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cycleLogRecords,
    userSettingsRecords,
  ];
}

typedef $$CycleLogRecordsTableCreateCompanionBuilder =
    CycleLogRecordsCompanion Function({
      Value<int> id,
      required DateTime logDate,
      Value<int?> flowLevel,
      Value<String> symptomTagsJson,
      Value<String?> moodTag,
      Value<int?> energyLevel,
      Value<String?> note,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$CycleLogRecordsTableUpdateCompanionBuilder =
    CycleLogRecordsCompanion Function({
      Value<int> id,
      Value<DateTime> logDate,
      Value<int?> flowLevel,
      Value<String> symptomTagsJson,
      Value<String?> moodTag,
      Value<int?> energyLevel,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$CycleLogRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $CycleLogRecordsTable> {
  $$CycleLogRecordsTableFilterComposer({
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

  ColumnFilters<DateTime> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get flowLevel => $composableBuilder(
    column: $table.flowLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symptomTagsJson => $composableBuilder(
    column: $table.symptomTagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moodTag => $composableBuilder(
    column: $table.moodTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CycleLogRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $CycleLogRecordsTable> {
  $$CycleLogRecordsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get logDate => $composableBuilder(
    column: $table.logDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get flowLevel => $composableBuilder(
    column: $table.flowLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symptomTagsJson => $composableBuilder(
    column: $table.symptomTagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moodTag => $composableBuilder(
    column: $table.moodTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CycleLogRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CycleLogRecordsTable> {
  $$CycleLogRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  GeneratedColumn<int> get flowLevel =>
      $composableBuilder(column: $table.flowLevel, builder: (column) => column);

  GeneratedColumn<String> get symptomTagsJson => $composableBuilder(
    column: $table.symptomTagsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get moodTag =>
      $composableBuilder(column: $table.moodTag, builder: (column) => column);

  GeneratedColumn<int> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CycleLogRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CycleLogRecordsTable,
          CycleLogRecord,
          $$CycleLogRecordsTableFilterComposer,
          $$CycleLogRecordsTableOrderingComposer,
          $$CycleLogRecordsTableAnnotationComposer,
          $$CycleLogRecordsTableCreateCompanionBuilder,
          $$CycleLogRecordsTableUpdateCompanionBuilder,
          (
            CycleLogRecord,
            BaseReferences<
              _$AppDatabase,
              $CycleLogRecordsTable,
              CycleLogRecord
            >,
          ),
          CycleLogRecord,
          PrefetchHooks Function()
        > {
  $$CycleLogRecordsTableTableManager(
    _$AppDatabase db,
    $CycleLogRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CycleLogRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CycleLogRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CycleLogRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> logDate = const Value.absent(),
                Value<int?> flowLevel = const Value.absent(),
                Value<String> symptomTagsJson = const Value.absent(),
                Value<String?> moodTag = const Value.absent(),
                Value<int?> energyLevel = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => CycleLogRecordsCompanion(
                id: id,
                logDate: logDate,
                flowLevel: flowLevel,
                symptomTagsJson: symptomTagsJson,
                moodTag: moodTag,
                energyLevel: energyLevel,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime logDate,
                Value<int?> flowLevel = const Value.absent(),
                Value<String> symptomTagsJson = const Value.absent(),
                Value<String?> moodTag = const Value.absent(),
                Value<int?> energyLevel = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => CycleLogRecordsCompanion.insert(
                id: id,
                logDate: logDate,
                flowLevel: flowLevel,
                symptomTagsJson: symptomTagsJson,
                moodTag: moodTag,
                energyLevel: energyLevel,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CycleLogRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CycleLogRecordsTable,
      CycleLogRecord,
      $$CycleLogRecordsTableFilterComposer,
      $$CycleLogRecordsTableOrderingComposer,
      $$CycleLogRecordsTableAnnotationComposer,
      $$CycleLogRecordsTableCreateCompanionBuilder,
      $$CycleLogRecordsTableUpdateCompanionBuilder,
      (
        CycleLogRecord,
        BaseReferences<_$AppDatabase, $CycleLogRecordsTable, CycleLogRecord>,
      ),
      CycleLogRecord,
      PrefetchHooks Function()
    >;
typedef $$UserSettingsRecordsTableCreateCompanionBuilder =
    UserSettingsRecordsCompanion Function({
      Value<int> id,
      Value<bool> onboardingCompleted,
      Value<DateTime?> lastPeriodStartDate,
      Value<int?> usualCycleLengthDays,
      Value<int?> usualPeriodLengthDays,
      Value<bool> discreetModeEnabled,
      Value<bool> reducedMotionEnabled,
      Value<bool> notificationsEnabled,
      Value<bool> periodReminderEnabled,
      Value<bool> checkInReminderEnabled,
      Value<int> reminderHour,
      Value<int> reminderMinute,
      Value<int> periodReminderLeadDays,
      Value<String> discreetNotificationLabel,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$UserSettingsRecordsTableUpdateCompanionBuilder =
    UserSettingsRecordsCompanion Function({
      Value<int> id,
      Value<bool> onboardingCompleted,
      Value<DateTime?> lastPeriodStartDate,
      Value<int?> usualCycleLengthDays,
      Value<int?> usualPeriodLengthDays,
      Value<bool> discreetModeEnabled,
      Value<bool> reducedMotionEnabled,
      Value<bool> notificationsEnabled,
      Value<bool> periodReminderEnabled,
      Value<bool> checkInReminderEnabled,
      Value<int> reminderHour,
      Value<int> reminderMinute,
      Value<int> periodReminderLeadDays,
      Value<String> discreetNotificationLabel,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$UserSettingsRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $UserSettingsRecordsTable> {
  $$UserSettingsRecordsTableFilterComposer({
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

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPeriodStartDate => $composableBuilder(
    column: $table.lastPeriodStartDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usualCycleLengthDays => $composableBuilder(
    column: $table.usualCycleLengthDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usualPeriodLengthDays => $composableBuilder(
    column: $table.usualPeriodLengthDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get discreetModeEnabled => $composableBuilder(
    column: $table.discreetModeEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reducedMotionEnabled => $composableBuilder(
    column: $table.reducedMotionEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get periodReminderEnabled => $composableBuilder(
    column: $table.periodReminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checkInReminderEnabled => $composableBuilder(
    column: $table.checkInReminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodReminderLeadDays => $composableBuilder(
    column: $table.periodReminderLeadDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get discreetNotificationLabel => $composableBuilder(
    column: $table.discreetNotificationLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserSettingsRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserSettingsRecordsTable> {
  $$UserSettingsRecordsTableOrderingComposer({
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

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPeriodStartDate => $composableBuilder(
    column: $table.lastPeriodStartDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usualCycleLengthDays => $composableBuilder(
    column: $table.usualCycleLengthDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usualPeriodLengthDays => $composableBuilder(
    column: $table.usualPeriodLengthDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get discreetModeEnabled => $composableBuilder(
    column: $table.discreetModeEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reducedMotionEnabled => $composableBuilder(
    column: $table.reducedMotionEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get periodReminderEnabled => $composableBuilder(
    column: $table.periodReminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checkInReminderEnabled => $composableBuilder(
    column: $table.checkInReminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodReminderLeadDays => $composableBuilder(
    column: $table.periodReminderLeadDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discreetNotificationLabel => $composableBuilder(
    column: $table.discreetNotificationLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserSettingsRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserSettingsRecordsTable> {
  $$UserSettingsRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastPeriodStartDate => $composableBuilder(
    column: $table.lastPeriodStartDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get usualCycleLengthDays => $composableBuilder(
    column: $table.usualCycleLengthDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get usualPeriodLengthDays => $composableBuilder(
    column: $table.usualPeriodLengthDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get discreetModeEnabled => $composableBuilder(
    column: $table.discreetModeEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reducedMotionEnabled => $composableBuilder(
    column: $table.reducedMotionEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get periodReminderEnabled => $composableBuilder(
    column: $table.periodReminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get checkInReminderEnabled => $composableBuilder(
    column: $table.checkInReminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodReminderLeadDays => $composableBuilder(
    column: $table.periodReminderLeadDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get discreetNotificationLabel => $composableBuilder(
    column: $table.discreetNotificationLabel,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserSettingsRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserSettingsRecordsTable,
          UserSettingsRecord,
          $$UserSettingsRecordsTableFilterComposer,
          $$UserSettingsRecordsTableOrderingComposer,
          $$UserSettingsRecordsTableAnnotationComposer,
          $$UserSettingsRecordsTableCreateCompanionBuilder,
          $$UserSettingsRecordsTableUpdateCompanionBuilder,
          (
            UserSettingsRecord,
            BaseReferences<
              _$AppDatabase,
              $UserSettingsRecordsTable,
              UserSettingsRecord
            >,
          ),
          UserSettingsRecord,
          PrefetchHooks Function()
        > {
  $$UserSettingsRecordsTableTableManager(
    _$AppDatabase db,
    $UserSettingsRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserSettingsRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<DateTime?> lastPeriodStartDate = const Value.absent(),
                Value<int?> usualCycleLengthDays = const Value.absent(),
                Value<int?> usualPeriodLengthDays = const Value.absent(),
                Value<bool> discreetModeEnabled = const Value.absent(),
                Value<bool> reducedMotionEnabled = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<bool> periodReminderEnabled = const Value.absent(),
                Value<bool> checkInReminderEnabled = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<int> periodReminderLeadDays = const Value.absent(),
                Value<String> discreetNotificationLabel = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => UserSettingsRecordsCompanion(
                id: id,
                onboardingCompleted: onboardingCompleted,
                lastPeriodStartDate: lastPeriodStartDate,
                usualCycleLengthDays: usualCycleLengthDays,
                usualPeriodLengthDays: usualPeriodLengthDays,
                discreetModeEnabled: discreetModeEnabled,
                reducedMotionEnabled: reducedMotionEnabled,
                notificationsEnabled: notificationsEnabled,
                periodReminderEnabled: periodReminderEnabled,
                checkInReminderEnabled: checkInReminderEnabled,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                periodReminderLeadDays: periodReminderLeadDays,
                discreetNotificationLabel: discreetNotificationLabel,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<DateTime?> lastPeriodStartDate = const Value.absent(),
                Value<int?> usualCycleLengthDays = const Value.absent(),
                Value<int?> usualPeriodLengthDays = const Value.absent(),
                Value<bool> discreetModeEnabled = const Value.absent(),
                Value<bool> reducedMotionEnabled = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<bool> periodReminderEnabled = const Value.absent(),
                Value<bool> checkInReminderEnabled = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<int> periodReminderLeadDays = const Value.absent(),
                Value<String> discreetNotificationLabel = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => UserSettingsRecordsCompanion.insert(
                id: id,
                onboardingCompleted: onboardingCompleted,
                lastPeriodStartDate: lastPeriodStartDate,
                usualCycleLengthDays: usualCycleLengthDays,
                usualPeriodLengthDays: usualPeriodLengthDays,
                discreetModeEnabled: discreetModeEnabled,
                reducedMotionEnabled: reducedMotionEnabled,
                notificationsEnabled: notificationsEnabled,
                periodReminderEnabled: periodReminderEnabled,
                checkInReminderEnabled: checkInReminderEnabled,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                periodReminderLeadDays: periodReminderLeadDays,
                discreetNotificationLabel: discreetNotificationLabel,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserSettingsRecordsTable,
      UserSettingsRecord,
      $$UserSettingsRecordsTableFilterComposer,
      $$UserSettingsRecordsTableOrderingComposer,
      $$UserSettingsRecordsTableAnnotationComposer,
      $$UserSettingsRecordsTableCreateCompanionBuilder,
      $$UserSettingsRecordsTableUpdateCompanionBuilder,
      (
        UserSettingsRecord,
        BaseReferences<
          _$AppDatabase,
          $UserSettingsRecordsTable,
          UserSettingsRecord
        >,
      ),
      UserSettingsRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CycleLogRecordsTableTableManager get cycleLogRecords =>
      $$CycleLogRecordsTableTableManager(_db, _db.cycleLogRecords);
  $$UserSettingsRecordsTableTableManager get userSettingsRecords =>
      $$UserSettingsRecordsTableTableManager(_db, _db.userSettingsRecords);
}
