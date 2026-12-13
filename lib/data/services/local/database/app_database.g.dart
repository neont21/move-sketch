// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TrackingSessionsTableTable extends TrackingSessionsTable
    with TableInfo<$TrackingSessionsTableTable, TrackingSessionsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackingSessionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ActivityType, String>
  activityType =
      GeneratedColumn<String>(
        'activity_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ActivityType>(
        $TrackingSessionsTableTable.$converteractivityType,
      );
  @override
  late final GeneratedColumnWithTypeConverter<SessionStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SessionStatus>(
        $TrackingSessionsTableTable.$converterstatus,
      );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedDurationSecondsMeta =
      const VerificationMeta('elapsedDurationSeconds');
  @override
  late final GeneratedColumn<int> elapsedDurationSeconds = GeneratedColumn<int>(
    'elapsed_duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _movingDurationSecondsMeta =
      const VerificationMeta('movingDurationSeconds');
  @override
  late final GeneratedColumn<int> movingDurationSeconds = GeneratedColumn<int>(
    'moving_duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _distanceInMetersMeta = const VerificationMeta(
    'distanceInMeters',
  );
  @override
  late final GeneratedColumn<double> distanceInMeters = GeneratedColumn<double>(
    'distance_in_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _caloriesBurnedMeta = const VerificationMeta(
    'caloriesBurned',
  );
  @override
  late final GeneratedColumn<int> caloriesBurned = GeneratedColumn<int>(
    'calories_burned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _averagePaceInSecondsMeta =
      const VerificationMeta('averagePaceInSeconds');
  @override
  late final GeneratedColumn<int> averagePaceInSeconds = GeneratedColumn<int>(
    'average_pace_in_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _averageSpeedKmhMeta = const VerificationMeta(
    'averageSpeedKmh',
  );
  @override
  late final GeneratedColumn<double> averageSpeedKmh = GeneratedColumn<double>(
    'average_speed_kmh',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    activityType,
    status,
    startedAt,
    elapsedDurationSeconds,
    movingDurationSeconds,
    distanceInMeters,
    caloriesBurned,
    averagePaceInSeconds,
    averageSpeedKmh,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracking_sessions_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackingSessionsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('elapsed_duration_seconds')) {
      context.handle(
        _elapsedDurationSecondsMeta,
        elapsedDurationSeconds.isAcceptableOrUnknown(
          data['elapsed_duration_seconds']!,
          _elapsedDurationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('moving_duration_seconds')) {
      context.handle(
        _movingDurationSecondsMeta,
        movingDurationSeconds.isAcceptableOrUnknown(
          data['moving_duration_seconds']!,
          _movingDurationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('distance_in_meters')) {
      context.handle(
        _distanceInMetersMeta,
        distanceInMeters.isAcceptableOrUnknown(
          data['distance_in_meters']!,
          _distanceInMetersMeta,
        ),
      );
    }
    if (data.containsKey('calories_burned')) {
      context.handle(
        _caloriesBurnedMeta,
        caloriesBurned.isAcceptableOrUnknown(
          data['calories_burned']!,
          _caloriesBurnedMeta,
        ),
      );
    }
    if (data.containsKey('average_pace_in_seconds')) {
      context.handle(
        _averagePaceInSecondsMeta,
        averagePaceInSeconds.isAcceptableOrUnknown(
          data['average_pace_in_seconds']!,
          _averagePaceInSecondsMeta,
        ),
      );
    }
    if (data.containsKey('average_speed_kmh')) {
      context.handle(
        _averageSpeedKmhMeta,
        averageSpeedKmh.isAcceptableOrUnknown(
          data['average_speed_kmh']!,
          _averageSpeedKmhMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrackingSessionsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackingSessionsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      activityType: $TrackingSessionsTableTable.$converteractivityType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}activity_type'],
        )!,
      ),
      status: $TrackingSessionsTableTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      elapsedDurationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_duration_seconds'],
      )!,
      movingDurationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}moving_duration_seconds'],
      )!,
      distanceInMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_in_meters'],
      )!,
      caloriesBurned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calories_burned'],
      )!,
      averagePaceInSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}average_pace_in_seconds'],
      ),
      averageSpeedKmh: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}average_speed_kmh'],
      ),
    );
  }

  @override
  $TrackingSessionsTableTable createAlias(String alias) {
    return $TrackingSessionsTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ActivityType, String, String>
  $converteractivityType = const EnumNameConverter<ActivityType>(
    ActivityType.values,
  );
  static JsonTypeConverter2<SessionStatus, String, String> $converterstatus =
      const EnumNameConverter<SessionStatus>(SessionStatus.values);
}

class TrackingSessionsTableData extends DataClass
    implements Insertable<TrackingSessionsTableData> {
  /// 운동 세션 고유 식별자. (기본키)
  final String id;

  /// 운동을 수행 중인 사용자의 고유 식별자.
  final String userId;

  /// 운동 활동 종목.
  final ActivityType activityType;

  /// 현재 세션의 기록 상태.
  final SessionStatus status;

  /// 운동 세션이 최초 시작된 일시.
  final DateTime startedAt;

  /// 일시정지를 포함한 세션 전체 경과 시간. (초 단위)
  final int elapsedDurationSeconds;

  /// 일시정지를 제외한 순수 이동 활동 시간. (초 단위)
  final int movingDurationSeconds;

  /// 현재까지 누적된 총 이동 거리. (미터 단위)
  final double distanceInMeters;

  /// 현재까지 소모된 추정 칼로리. (kcal)
  final int caloriesBurned;

  /// 조깅 세션의 현재까지 1km당 평균 페이스. (초 단위)
  final int? averagePaceInSeconds;

  /// 라이딩 세션의 현재까지 평균 이동 시속. (km/h 단위)
  final double? averageSpeedKmh;
  const TrackingSessionsTableData({
    required this.id,
    required this.userId,
    required this.activityType,
    required this.status,
    required this.startedAt,
    required this.elapsedDurationSeconds,
    required this.movingDurationSeconds,
    required this.distanceInMeters,
    required this.caloriesBurned,
    this.averagePaceInSeconds,
    this.averageSpeedKmh,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    {
      map['activity_type'] = Variable<String>(
        $TrackingSessionsTableTable.$converteractivityType.toSql(activityType),
      );
    }
    {
      map['status'] = Variable<String>(
        $TrackingSessionsTableTable.$converterstatus.toSql(status),
      );
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    map['elapsed_duration_seconds'] = Variable<int>(elapsedDurationSeconds);
    map['moving_duration_seconds'] = Variable<int>(movingDurationSeconds);
    map['distance_in_meters'] = Variable<double>(distanceInMeters);
    map['calories_burned'] = Variable<int>(caloriesBurned);
    if (!nullToAbsent || averagePaceInSeconds != null) {
      map['average_pace_in_seconds'] = Variable<int>(averagePaceInSeconds);
    }
    if (!nullToAbsent || averageSpeedKmh != null) {
      map['average_speed_kmh'] = Variable<double>(averageSpeedKmh);
    }
    return map;
  }

  TrackingSessionsTableCompanion toCompanion(bool nullToAbsent) {
    return TrackingSessionsTableCompanion(
      id: Value(id),
      userId: Value(userId),
      activityType: Value(activityType),
      status: Value(status),
      startedAt: Value(startedAt),
      elapsedDurationSeconds: Value(elapsedDurationSeconds),
      movingDurationSeconds: Value(movingDurationSeconds),
      distanceInMeters: Value(distanceInMeters),
      caloriesBurned: Value(caloriesBurned),
      averagePaceInSeconds: averagePaceInSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(averagePaceInSeconds),
      averageSpeedKmh: averageSpeedKmh == null && nullToAbsent
          ? const Value.absent()
          : Value(averageSpeedKmh),
    );
  }

  factory TrackingSessionsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackingSessionsTableData(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      activityType: $TrackingSessionsTableTable.$converteractivityType.fromJson(
        serializer.fromJson<String>(json['activityType']),
      ),
      status: $TrackingSessionsTableTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      elapsedDurationSeconds: serializer.fromJson<int>(
        json['elapsedDurationSeconds'],
      ),
      movingDurationSeconds: serializer.fromJson<int>(
        json['movingDurationSeconds'],
      ),
      distanceInMeters: serializer.fromJson<double>(json['distanceInMeters']),
      caloriesBurned: serializer.fromJson<int>(json['caloriesBurned']),
      averagePaceInSeconds: serializer.fromJson<int?>(
        json['averagePaceInSeconds'],
      ),
      averageSpeedKmh: serializer.fromJson<double?>(json['averageSpeedKmh']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'activityType': serializer.toJson<String>(
        $TrackingSessionsTableTable.$converteractivityType.toJson(activityType),
      ),
      'status': serializer.toJson<String>(
        $TrackingSessionsTableTable.$converterstatus.toJson(status),
      ),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'elapsedDurationSeconds': serializer.toJson<int>(elapsedDurationSeconds),
      'movingDurationSeconds': serializer.toJson<int>(movingDurationSeconds),
      'distanceInMeters': serializer.toJson<double>(distanceInMeters),
      'caloriesBurned': serializer.toJson<int>(caloriesBurned),
      'averagePaceInSeconds': serializer.toJson<int?>(averagePaceInSeconds),
      'averageSpeedKmh': serializer.toJson<double?>(averageSpeedKmh),
    };
  }

  TrackingSessionsTableData copyWith({
    String? id,
    String? userId,
    ActivityType? activityType,
    SessionStatus? status,
    DateTime? startedAt,
    int? elapsedDurationSeconds,
    int? movingDurationSeconds,
    double? distanceInMeters,
    int? caloriesBurned,
    Value<int?> averagePaceInSeconds = const Value.absent(),
    Value<double?> averageSpeedKmh = const Value.absent(),
  }) => TrackingSessionsTableData(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    activityType: activityType ?? this.activityType,
    status: status ?? this.status,
    startedAt: startedAt ?? this.startedAt,
    elapsedDurationSeconds:
        elapsedDurationSeconds ?? this.elapsedDurationSeconds,
    movingDurationSeconds: movingDurationSeconds ?? this.movingDurationSeconds,
    distanceInMeters: distanceInMeters ?? this.distanceInMeters,
    caloriesBurned: caloriesBurned ?? this.caloriesBurned,
    averagePaceInSeconds: averagePaceInSeconds.present
        ? averagePaceInSeconds.value
        : this.averagePaceInSeconds,
    averageSpeedKmh: averageSpeedKmh.present
        ? averageSpeedKmh.value
        : this.averageSpeedKmh,
  );
  TrackingSessionsTableData copyWithCompanion(
    TrackingSessionsTableCompanion data,
  ) {
    return TrackingSessionsTableData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      activityType: data.activityType.present
          ? data.activityType.value
          : this.activityType,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      elapsedDurationSeconds: data.elapsedDurationSeconds.present
          ? data.elapsedDurationSeconds.value
          : this.elapsedDurationSeconds,
      movingDurationSeconds: data.movingDurationSeconds.present
          ? data.movingDurationSeconds.value
          : this.movingDurationSeconds,
      distanceInMeters: data.distanceInMeters.present
          ? data.distanceInMeters.value
          : this.distanceInMeters,
      caloriesBurned: data.caloriesBurned.present
          ? data.caloriesBurned.value
          : this.caloriesBurned,
      averagePaceInSeconds: data.averagePaceInSeconds.present
          ? data.averagePaceInSeconds.value
          : this.averagePaceInSeconds,
      averageSpeedKmh: data.averageSpeedKmh.present
          ? data.averageSpeedKmh.value
          : this.averageSpeedKmh,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackingSessionsTableData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('activityType: $activityType, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('elapsedDurationSeconds: $elapsedDurationSeconds, ')
          ..write('movingDurationSeconds: $movingDurationSeconds, ')
          ..write('distanceInMeters: $distanceInMeters, ')
          ..write('caloriesBurned: $caloriesBurned, ')
          ..write('averagePaceInSeconds: $averagePaceInSeconds, ')
          ..write('averageSpeedKmh: $averageSpeedKmh')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    activityType,
    status,
    startedAt,
    elapsedDurationSeconds,
    movingDurationSeconds,
    distanceInMeters,
    caloriesBurned,
    averagePaceInSeconds,
    averageSpeedKmh,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackingSessionsTableData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.activityType == this.activityType &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.elapsedDurationSeconds == this.elapsedDurationSeconds &&
          other.movingDurationSeconds == this.movingDurationSeconds &&
          other.distanceInMeters == this.distanceInMeters &&
          other.caloriesBurned == this.caloriesBurned &&
          other.averagePaceInSeconds == this.averagePaceInSeconds &&
          other.averageSpeedKmh == this.averageSpeedKmh);
}

class TrackingSessionsTableCompanion
    extends UpdateCompanion<TrackingSessionsTableData> {
  final Value<String> id;
  final Value<String> userId;
  final Value<ActivityType> activityType;
  final Value<SessionStatus> status;
  final Value<DateTime> startedAt;
  final Value<int> elapsedDurationSeconds;
  final Value<int> movingDurationSeconds;
  final Value<double> distanceInMeters;
  final Value<int> caloriesBurned;
  final Value<int?> averagePaceInSeconds;
  final Value<double?> averageSpeedKmh;
  final Value<int> rowid;
  const TrackingSessionsTableCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.activityType = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.elapsedDurationSeconds = const Value.absent(),
    this.movingDurationSeconds = const Value.absent(),
    this.distanceInMeters = const Value.absent(),
    this.caloriesBurned = const Value.absent(),
    this.averagePaceInSeconds = const Value.absent(),
    this.averageSpeedKmh = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackingSessionsTableCompanion.insert({
    required String id,
    required String userId,
    required ActivityType activityType,
    required SessionStatus status,
    required DateTime startedAt,
    this.elapsedDurationSeconds = const Value.absent(),
    this.movingDurationSeconds = const Value.absent(),
    this.distanceInMeters = const Value.absent(),
    this.caloriesBurned = const Value.absent(),
    this.averagePaceInSeconds = const Value.absent(),
    this.averageSpeedKmh = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       activityType = Value(activityType),
       status = Value(status),
       startedAt = Value(startedAt);
  static Insertable<TrackingSessionsTableData> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? activityType,
    Expression<String>? status,
    Expression<DateTime>? startedAt,
    Expression<int>? elapsedDurationSeconds,
    Expression<int>? movingDurationSeconds,
    Expression<double>? distanceInMeters,
    Expression<int>? caloriesBurned,
    Expression<int>? averagePaceInSeconds,
    Expression<double>? averageSpeedKmh,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (activityType != null) 'activity_type': activityType,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (elapsedDurationSeconds != null)
        'elapsed_duration_seconds': elapsedDurationSeconds,
      if (movingDurationSeconds != null)
        'moving_duration_seconds': movingDurationSeconds,
      if (distanceInMeters != null) 'distance_in_meters': distanceInMeters,
      if (caloriesBurned != null) 'calories_burned': caloriesBurned,
      if (averagePaceInSeconds != null)
        'average_pace_in_seconds': averagePaceInSeconds,
      if (averageSpeedKmh != null) 'average_speed_kmh': averageSpeedKmh,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackingSessionsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<ActivityType>? activityType,
    Value<SessionStatus>? status,
    Value<DateTime>? startedAt,
    Value<int>? elapsedDurationSeconds,
    Value<int>? movingDurationSeconds,
    Value<double>? distanceInMeters,
    Value<int>? caloriesBurned,
    Value<int?>? averagePaceInSeconds,
    Value<double?>? averageSpeedKmh,
    Value<int>? rowid,
  }) {
    return TrackingSessionsTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      activityType: activityType ?? this.activityType,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      elapsedDurationSeconds:
          elapsedDurationSeconds ?? this.elapsedDurationSeconds,
      movingDurationSeconds:
          movingDurationSeconds ?? this.movingDurationSeconds,
      distanceInMeters: distanceInMeters ?? this.distanceInMeters,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      averagePaceInSeconds: averagePaceInSeconds ?? this.averagePaceInSeconds,
      averageSpeedKmh: averageSpeedKmh ?? this.averageSpeedKmh,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (activityType.present) {
      map['activity_type'] = Variable<String>(
        $TrackingSessionsTableTable.$converteractivityType.toSql(
          activityType.value,
        ),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $TrackingSessionsTableTable.$converterstatus.toSql(status.value),
      );
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (elapsedDurationSeconds.present) {
      map['elapsed_duration_seconds'] = Variable<int>(
        elapsedDurationSeconds.value,
      );
    }
    if (movingDurationSeconds.present) {
      map['moving_duration_seconds'] = Variable<int>(
        movingDurationSeconds.value,
      );
    }
    if (distanceInMeters.present) {
      map['distance_in_meters'] = Variable<double>(distanceInMeters.value);
    }
    if (caloriesBurned.present) {
      map['calories_burned'] = Variable<int>(caloriesBurned.value);
    }
    if (averagePaceInSeconds.present) {
      map['average_pace_in_seconds'] = Variable<int>(
        averagePaceInSeconds.value,
      );
    }
    if (averageSpeedKmh.present) {
      map['average_speed_kmh'] = Variable<double>(averageSpeedKmh.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackingSessionsTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('activityType: $activityType, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('elapsedDurationSeconds: $elapsedDurationSeconds, ')
          ..write('movingDurationSeconds: $movingDurationSeconds, ')
          ..write('distanceInMeters: $distanceInMeters, ')
          ..write('caloriesBurned: $caloriesBurned, ')
          ..write('averagePaceInSeconds: $averagePaceInSeconds, ')
          ..write('averageSpeedKmh: $averageSpeedKmh, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocationPointsTableTable extends LocationPointsTable
    with TableInfo<$LocationPointsTableTable, LocationPointsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocationPointsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sequenceIdMeta = const VerificationMeta(
    'sequenceId',
  );
  @override
  late final GeneratedColumn<int> sequenceId = GeneratedColumn<int>(
    'sequence_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracking_sessions_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _altitudeMeta = const VerificationMeta(
    'altitude',
  );
  @override
  late final GeneratedColumn<double> altitude = GeneratedColumn<double>(
    'altitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speedMeta = const VerificationMeta('speed');
  @override
  late final GeneratedColumn<double> speed = GeneratedColumn<double>(
    'speed',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sequenceId,
    sessionId,
    latitude,
    longitude,
    timestamp,
    altitude,
    speed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'location_points_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocationPointsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sequence_id')) {
      context.handle(
        _sequenceIdMeta,
        sequenceId.isAcceptableOrUnknown(data['sequence_id']!, _sequenceIdMeta),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('altitude')) {
      context.handle(
        _altitudeMeta,
        altitude.isAcceptableOrUnknown(data['altitude']!, _altitudeMeta),
      );
    }
    if (data.containsKey('speed')) {
      context.handle(
        _speedMeta,
        speed.isAcceptableOrUnknown(data['speed']!, _speedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sequenceId};
  @override
  LocationPointsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocationPointsTableData(
      sequenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      altitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}altitude'],
      ),
      speed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed'],
      ),
    );
  }

  @override
  $LocationPointsTableTable createAlias(String alias) {
    return $LocationPointsTableTable(attachedDatabase, alias);
  }
}

class LocationPointsTableData extends DataClass
    implements Insertable<LocationPointsTableData> {
  /// 좌표 삽입 순서를 보장하는 자동 증가 기본키.
  final int sequenceId;

  /// 소속 운동 세션의 외래키. (세션 삭제 시 CASCADE 연쇄 삭제)
  final String sessionId;

  /// 위도 좌표. (WGS84 도 단위)
  final double latitude;

  /// 경도 좌표. (WGS84 도 단위)
  final double longitude;

  /// 위치 좌표가 측정된 일시.
  final DateTime timestamp;

  /// 해발 고도. (미터 단위)
  final double? altitude;

  /// 이동 속도. (초당 미터 m/s 단위)
  final double? speed;
  const LocationPointsTableData({
    required this.sequenceId,
    required this.sessionId,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.altitude,
    this.speed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sequence_id'] = Variable<int>(sequenceId);
    map['session_id'] = Variable<String>(sessionId);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['timestamp'] = Variable<DateTime>(timestamp);
    if (!nullToAbsent || altitude != null) {
      map['altitude'] = Variable<double>(altitude);
    }
    if (!nullToAbsent || speed != null) {
      map['speed'] = Variable<double>(speed);
    }
    return map;
  }

  LocationPointsTableCompanion toCompanion(bool nullToAbsent) {
    return LocationPointsTableCompanion(
      sequenceId: Value(sequenceId),
      sessionId: Value(sessionId),
      latitude: Value(latitude),
      longitude: Value(longitude),
      timestamp: Value(timestamp),
      altitude: altitude == null && nullToAbsent
          ? const Value.absent()
          : Value(altitude),
      speed: speed == null && nullToAbsent
          ? const Value.absent()
          : Value(speed),
    );
  }

  factory LocationPointsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocationPointsTableData(
      sequenceId: serializer.fromJson<int>(json['sequenceId']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      altitude: serializer.fromJson<double?>(json['altitude']),
      speed: serializer.fromJson<double?>(json['speed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sequenceId': serializer.toJson<int>(sequenceId),
      'sessionId': serializer.toJson<String>(sessionId),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'altitude': serializer.toJson<double?>(altitude),
      'speed': serializer.toJson<double?>(speed),
    };
  }

  LocationPointsTableData copyWith({
    int? sequenceId,
    String? sessionId,
    double? latitude,
    double? longitude,
    DateTime? timestamp,
    Value<double?> altitude = const Value.absent(),
    Value<double?> speed = const Value.absent(),
  }) => LocationPointsTableData(
    sequenceId: sequenceId ?? this.sequenceId,
    sessionId: sessionId ?? this.sessionId,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    timestamp: timestamp ?? this.timestamp,
    altitude: altitude.present ? altitude.value : this.altitude,
    speed: speed.present ? speed.value : this.speed,
  );
  LocationPointsTableData copyWithCompanion(LocationPointsTableCompanion data) {
    return LocationPointsTableData(
      sequenceId: data.sequenceId.present
          ? data.sequenceId.value
          : this.sequenceId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      altitude: data.altitude.present ? data.altitude.value : this.altitude,
      speed: data.speed.present ? data.speed.value : this.speed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocationPointsTableData(')
          ..write('sequenceId: $sequenceId, ')
          ..write('sessionId: $sessionId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('timestamp: $timestamp, ')
          ..write('altitude: $altitude, ')
          ..write('speed: $speed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sequenceId,
    sessionId,
    latitude,
    longitude,
    timestamp,
    altitude,
    speed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocationPointsTableData &&
          other.sequenceId == this.sequenceId &&
          other.sessionId == this.sessionId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.timestamp == this.timestamp &&
          other.altitude == this.altitude &&
          other.speed == this.speed);
}

class LocationPointsTableCompanion
    extends UpdateCompanion<LocationPointsTableData> {
  final Value<int> sequenceId;
  final Value<String> sessionId;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<DateTime> timestamp;
  final Value<double?> altitude;
  final Value<double?> speed;
  const LocationPointsTableCompanion({
    this.sequenceId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.altitude = const Value.absent(),
    this.speed = const Value.absent(),
  });
  LocationPointsTableCompanion.insert({
    this.sequenceId = const Value.absent(),
    required String sessionId,
    required double latitude,
    required double longitude,
    required DateTime timestamp,
    this.altitude = const Value.absent(),
    this.speed = const Value.absent(),
  }) : sessionId = Value(sessionId),
       latitude = Value(latitude),
       longitude = Value(longitude),
       timestamp = Value(timestamp);
  static Insertable<LocationPointsTableData> custom({
    Expression<int>? sequenceId,
    Expression<String>? sessionId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<DateTime>? timestamp,
    Expression<double>? altitude,
    Expression<double>? speed,
  }) {
    return RawValuesInsertable({
      if (sequenceId != null) 'sequence_id': sequenceId,
      if (sessionId != null) 'session_id': sessionId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (timestamp != null) 'timestamp': timestamp,
      if (altitude != null) 'altitude': altitude,
      if (speed != null) 'speed': speed,
    });
  }

  LocationPointsTableCompanion copyWith({
    Value<int>? sequenceId,
    Value<String>? sessionId,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<DateTime>? timestamp,
    Value<double?>? altitude,
    Value<double?>? speed,
  }) {
    return LocationPointsTableCompanion(
      sequenceId: sequenceId ?? this.sequenceId,
      sessionId: sessionId ?? this.sessionId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timestamp: timestamp ?? this.timestamp,
      altitude: altitude ?? this.altitude,
      speed: speed ?? this.speed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sequenceId.present) {
      map['sequence_id'] = Variable<int>(sequenceId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (altitude.present) {
      map['altitude'] = Variable<double>(altitude.value);
    }
    if (speed.present) {
      map['speed'] = Variable<double>(speed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocationPointsTableCompanion(')
          ..write('sequenceId: $sequenceId, ')
          ..write('sessionId: $sessionId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('timestamp: $timestamp, ')
          ..write('altitude: $altitude, ')
          ..write('speed: $speed')
          ..write(')'))
        .toString();
  }
}

class $MissionInstancesTableTable extends MissionInstancesTable
    with TableInfo<$MissionInstancesTableTable, MissionInstancesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MissionInstancesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracking_sessions_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _missionTemplateIdMeta = const VerificationMeta(
    'missionTemplateId',
  );
  @override
  late final GeneratedColumn<String> missionTemplateId =
      GeneratedColumn<String>(
        'mission_template_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  late final GeneratedColumnWithTypeConverter<MissionAxis, String> axis =
      GeneratedColumn<String>(
        'axis',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MissionAxis>($MissionInstancesTableTable.$converteraxis);
  static const VerificationMeta _baselineValueMeta = const VerificationMeta(
    'baselineValue',
  );
  @override
  late final GeneratedColumn<double> baselineValue = GeneratedColumn<double>(
    'baseline_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentValueMeta = const VerificationMeta(
    'currentValue',
  );
  @override
  late final GeneratedColumn<double> currentValue = GeneratedColumn<double>(
    'current_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _achievedTierMeta = const VerificationMeta(
    'achievedTier',
  );
  @override
  late final GeneratedColumn<int> achievedTier = GeneratedColumn<int>(
    'achieved_tier',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _partIdMeta = const VerificationMeta('partId');
  @override
  late final GeneratedColumn<String> partId = GeneratedColumn<String>(
    'part_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    missionTemplateId,
    axis,
    baselineValue,
    currentValue,
    achievedTier,
    partId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mission_instances_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<MissionInstancesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('mission_template_id')) {
      context.handle(
        _missionTemplateIdMeta,
        missionTemplateId.isAcceptableOrUnknown(
          data['mission_template_id']!,
          _missionTemplateIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_missionTemplateIdMeta);
    }
    if (data.containsKey('baseline_value')) {
      context.handle(
        _baselineValueMeta,
        baselineValue.isAcceptableOrUnknown(
          data['baseline_value']!,
          _baselineValueMeta,
        ),
      );
    }
    if (data.containsKey('current_value')) {
      context.handle(
        _currentValueMeta,
        currentValue.isAcceptableOrUnknown(
          data['current_value']!,
          _currentValueMeta,
        ),
      );
    }
    if (data.containsKey('achieved_tier')) {
      context.handle(
        _achievedTierMeta,
        achievedTier.isAcceptableOrUnknown(
          data['achieved_tier']!,
          _achievedTierMeta,
        ),
      );
    }
    if (data.containsKey('part_id')) {
      context.handle(
        _partIdMeta,
        partId.isAcceptableOrUnknown(data['part_id']!, _partIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MissionInstancesTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MissionInstancesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      missionTemplateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mission_template_id'],
      )!,
      axis: $MissionInstancesTableTable.$converteraxis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}axis'],
        )!,
      ),
      baselineValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}baseline_value'],
      ),
      currentValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_value'],
      )!,
      achievedTier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}achieved_tier'],
      )!,
      partId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_id'],
      ),
    );
  }

  @override
  $MissionInstancesTableTable createAlias(String alias) {
    return $MissionInstancesTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MissionAxis, String, String> $converteraxis =
      const EnumNameConverter<MissionAxis>(MissionAxis.values);
}

class MissionInstancesTableData extends DataClass
    implements Insertable<MissionInstancesTableData> {
  /// 미션 인스턴스 고유 식별자. (기본키)
  final String id;

  /// 소속 운동 세션의 외래키. (세션 삭제 시 CASCADE 연쇄 삭제)
  final String sessionId;

  /// 기반이 되는 미션 템플릿 식별자.
  final String missionTemplateId;

  /// 미션 성과 평가 축.
  final MissionAxis axis;

  /// 상대적 평가에 사용되는 세션 시작 기준값.
  final double? baselineValue;

  /// 현재 세션에서 누적 기록된 측정값.
  final double currentValue;

  /// 현재 측정값 기준으로 달성된 최고 티어 단계.
  final int achievedTier;

  /// 달성한 티어에 따라 해금된 스케치 파츠 식별자.
  final String? partId;
  const MissionInstancesTableData({
    required this.id,
    required this.sessionId,
    required this.missionTemplateId,
    required this.axis,
    this.baselineValue,
    required this.currentValue,
    required this.achievedTier,
    this.partId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['mission_template_id'] = Variable<String>(missionTemplateId);
    {
      map['axis'] = Variable<String>(
        $MissionInstancesTableTable.$converteraxis.toSql(axis),
      );
    }
    if (!nullToAbsent || baselineValue != null) {
      map['baseline_value'] = Variable<double>(baselineValue);
    }
    map['current_value'] = Variable<double>(currentValue);
    map['achieved_tier'] = Variable<int>(achievedTier);
    if (!nullToAbsent || partId != null) {
      map['part_id'] = Variable<String>(partId);
    }
    return map;
  }

  MissionInstancesTableCompanion toCompanion(bool nullToAbsent) {
    return MissionInstancesTableCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      missionTemplateId: Value(missionTemplateId),
      axis: Value(axis),
      baselineValue: baselineValue == null && nullToAbsent
          ? const Value.absent()
          : Value(baselineValue),
      currentValue: Value(currentValue),
      achievedTier: Value(achievedTier),
      partId: partId == null && nullToAbsent
          ? const Value.absent()
          : Value(partId),
    );
  }

  factory MissionInstancesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MissionInstancesTableData(
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      missionTemplateId: serializer.fromJson<String>(json['missionTemplateId']),
      axis: $MissionInstancesTableTable.$converteraxis.fromJson(
        serializer.fromJson<String>(json['axis']),
      ),
      baselineValue: serializer.fromJson<double?>(json['baselineValue']),
      currentValue: serializer.fromJson<double>(json['currentValue']),
      achievedTier: serializer.fromJson<int>(json['achievedTier']),
      partId: serializer.fromJson<String?>(json['partId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'missionTemplateId': serializer.toJson<String>(missionTemplateId),
      'axis': serializer.toJson<String>(
        $MissionInstancesTableTable.$converteraxis.toJson(axis),
      ),
      'baselineValue': serializer.toJson<double?>(baselineValue),
      'currentValue': serializer.toJson<double>(currentValue),
      'achievedTier': serializer.toJson<int>(achievedTier),
      'partId': serializer.toJson<String?>(partId),
    };
  }

  MissionInstancesTableData copyWith({
    String? id,
    String? sessionId,
    String? missionTemplateId,
    MissionAxis? axis,
    Value<double?> baselineValue = const Value.absent(),
    double? currentValue,
    int? achievedTier,
    Value<String?> partId = const Value.absent(),
  }) => MissionInstancesTableData(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    missionTemplateId: missionTemplateId ?? this.missionTemplateId,
    axis: axis ?? this.axis,
    baselineValue: baselineValue.present
        ? baselineValue.value
        : this.baselineValue,
    currentValue: currentValue ?? this.currentValue,
    achievedTier: achievedTier ?? this.achievedTier,
    partId: partId.present ? partId.value : this.partId,
  );
  MissionInstancesTableData copyWithCompanion(
    MissionInstancesTableCompanion data,
  ) {
    return MissionInstancesTableData(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      missionTemplateId: data.missionTemplateId.present
          ? data.missionTemplateId.value
          : this.missionTemplateId,
      axis: data.axis.present ? data.axis.value : this.axis,
      baselineValue: data.baselineValue.present
          ? data.baselineValue.value
          : this.baselineValue,
      currentValue: data.currentValue.present
          ? data.currentValue.value
          : this.currentValue,
      achievedTier: data.achievedTier.present
          ? data.achievedTier.value
          : this.achievedTier,
      partId: data.partId.present ? data.partId.value : this.partId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MissionInstancesTableData(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('missionTemplateId: $missionTemplateId, ')
          ..write('axis: $axis, ')
          ..write('baselineValue: $baselineValue, ')
          ..write('currentValue: $currentValue, ')
          ..write('achievedTier: $achievedTier, ')
          ..write('partId: $partId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    missionTemplateId,
    axis,
    baselineValue,
    currentValue,
    achievedTier,
    partId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MissionInstancesTableData &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.missionTemplateId == this.missionTemplateId &&
          other.axis == this.axis &&
          other.baselineValue == this.baselineValue &&
          other.currentValue == this.currentValue &&
          other.achievedTier == this.achievedTier &&
          other.partId == this.partId);
}

class MissionInstancesTableCompanion
    extends UpdateCompanion<MissionInstancesTableData> {
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> missionTemplateId;
  final Value<MissionAxis> axis;
  final Value<double?> baselineValue;
  final Value<double> currentValue;
  final Value<int> achievedTier;
  final Value<String?> partId;
  final Value<int> rowid;
  const MissionInstancesTableCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.missionTemplateId = const Value.absent(),
    this.axis = const Value.absent(),
    this.baselineValue = const Value.absent(),
    this.currentValue = const Value.absent(),
    this.achievedTier = const Value.absent(),
    this.partId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MissionInstancesTableCompanion.insert({
    required String id,
    required String sessionId,
    required String missionTemplateId,
    required MissionAxis axis,
    this.baselineValue = const Value.absent(),
    this.currentValue = const Value.absent(),
    this.achievedTier = const Value.absent(),
    this.partId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       missionTemplateId = Value(missionTemplateId),
       axis = Value(axis);
  static Insertable<MissionInstancesTableData> custom({
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? missionTemplateId,
    Expression<String>? axis,
    Expression<double>? baselineValue,
    Expression<double>? currentValue,
    Expression<int>? achievedTier,
    Expression<String>? partId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (missionTemplateId != null) 'mission_template_id': missionTemplateId,
      if (axis != null) 'axis': axis,
      if (baselineValue != null) 'baseline_value': baselineValue,
      if (currentValue != null) 'current_value': currentValue,
      if (achievedTier != null) 'achieved_tier': achievedTier,
      if (partId != null) 'part_id': partId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MissionInstancesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? missionTemplateId,
    Value<MissionAxis>? axis,
    Value<double?>? baselineValue,
    Value<double>? currentValue,
    Value<int>? achievedTier,
    Value<String?>? partId,
    Value<int>? rowid,
  }) {
    return MissionInstancesTableCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      missionTemplateId: missionTemplateId ?? this.missionTemplateId,
      axis: axis ?? this.axis,
      baselineValue: baselineValue ?? this.baselineValue,
      currentValue: currentValue ?? this.currentValue,
      achievedTier: achievedTier ?? this.achievedTier,
      partId: partId ?? this.partId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (missionTemplateId.present) {
      map['mission_template_id'] = Variable<String>(missionTemplateId.value);
    }
    if (axis.present) {
      map['axis'] = Variable<String>(
        $MissionInstancesTableTable.$converteraxis.toSql(axis.value),
      );
    }
    if (baselineValue.present) {
      map['baseline_value'] = Variable<double>(baselineValue.value);
    }
    if (currentValue.present) {
      map['current_value'] = Variable<double>(currentValue.value);
    }
    if (achievedTier.present) {
      map['achieved_tier'] = Variable<int>(achievedTier.value);
    }
    if (partId.present) {
      map['part_id'] = Variable<String>(partId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MissionInstancesTableCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('missionTemplateId: $missionTemplateId, ')
          ..write('axis: $axis, ')
          ..write('baselineValue: $baselineValue, ')
          ..write('currentValue: $currentValue, ')
          ..write('achievedTier: $achievedTier, ')
          ..write('partId: $partId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OfflineSessionQueueTableTable extends OfflineSessionQueueTable
    with
        TableInfo<
          $OfflineSessionQueueTableTable,
          OfflineSessionQueueTableData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineSessionQueueTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionResultJsonMeta = const VerificationMeta(
    'sessionResultJson',
  );
  @override
  late final GeneratedColumn<String> sessionResultJson =
      GeneratedColumn<String>(
        'session_result_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sketchImagePathMeta = const VerificationMeta(
    'sketchImagePath',
  );
  @override
  late final GeneratedColumn<String> sketchImagePath = GeneratedColumn<String>(
    'sketch_image_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  late final GeneratedColumnWithTypeConverter<SyncStatus, String> syncStatus =
      GeneratedColumn<String>(
        'sync_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SyncStatus>(
        $OfflineSessionQueueTableTable.$convertersyncStatus,
      );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastAttemptedAtMeta = const VerificationMeta(
    'lastAttemptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptedAt =
      GeneratedColumn<DateTime>(
        'last_attempted_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    sessionResultJson,
    sketchImagePath,
    createdAt,
    syncStatus,
    retryCount,
    lastAttemptedAt,
    errorMessage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_session_queue_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineSessionQueueTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('session_result_json')) {
      context.handle(
        _sessionResultJsonMeta,
        sessionResultJson.isAcceptableOrUnknown(
          data['session_result_json']!,
          _sessionResultJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionResultJsonMeta);
    }
    if (data.containsKey('sketch_image_path')) {
      context.handle(
        _sketchImagePathMeta,
        sketchImagePath.isAcceptableOrUnknown(
          data['sketch_image_path']!,
          _sketchImagePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sketchImagePathMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('last_attempted_at')) {
      context.handle(
        _lastAttemptedAtMeta,
        lastAttemptedAt.isAcceptableOrUnknown(
          data['last_attempted_at']!,
          _lastAttemptedAtMeta,
        ),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OfflineSessionQueueTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineSessionQueueTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      sessionResultJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_result_json'],
      )!,
      sketchImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sketch_image_path'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      syncStatus: $OfflineSessionQueueTableTable.$convertersyncStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sync_status'],
        )!,
      ),
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      lastAttemptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempted_at'],
      ),
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
    );
  }

  @override
  $OfflineSessionQueueTableTable createAlias(String alias) {
    return $OfflineSessionQueueTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SyncStatus, String, String> $convertersyncStatus =
      const EnumNameConverter<SyncStatus>(SyncStatus.values);
}

class OfflineSessionQueueTableData extends DataClass
    implements Insertable<OfflineSessionQueueTableData> {
  /// 대기 작업 고유 식별자. (완료된 세션 ID와 동일, 기본키)
  final String id;

  /// 세션을 소유한 사용자의 고유 식별자.
  final String userId;

  /// 직렬화된 `SessionResult` JSON 문자열.
  final String sessionResultJson;

  /// 로컬 파일 시스템에 임시 저장된 완성 스케치 이미지 파일 경로.
  final String sketchImagePath;

  /// 대기 작업이 큐에 적재된 일시.
  final DateTime createdAt;

  /// 원격 동기화 진행 상태.
  final SyncStatus syncStatus;

  /// 동기화 실패 후 재시도한 누적 횟수.
  final int retryCount;

  /// 가장 최근에 동기화를 시도한 일시.
  final DateTime? lastAttemptedAt;

  /// 최근 동기화 시도 실패 시 발생한 오류 메시지.
  final String? errorMessage;
  const OfflineSessionQueueTableData({
    required this.id,
    required this.userId,
    required this.sessionResultJson,
    required this.sketchImagePath,
    required this.createdAt,
    required this.syncStatus,
    required this.retryCount,
    this.lastAttemptedAt,
    this.errorMessage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['session_result_json'] = Variable<String>(sessionResultJson);
    map['sketch_image_path'] = Variable<String>(sketchImagePath);
    map['created_at'] = Variable<DateTime>(createdAt);
    {
      map['sync_status'] = Variable<String>(
        $OfflineSessionQueueTableTable.$convertersyncStatus.toSql(syncStatus),
      );
    }
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastAttemptedAt != null) {
      map['last_attempted_at'] = Variable<DateTime>(lastAttemptedAt);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    return map;
  }

  OfflineSessionQueueTableCompanion toCompanion(bool nullToAbsent) {
    return OfflineSessionQueueTableCompanion(
      id: Value(id),
      userId: Value(userId),
      sessionResultJson: Value(sessionResultJson),
      sketchImagePath: Value(sketchImagePath),
      createdAt: Value(createdAt),
      syncStatus: Value(syncStatus),
      retryCount: Value(retryCount),
      lastAttemptedAt: lastAttemptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptedAt),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
    );
  }

  factory OfflineSessionQueueTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineSessionQueueTableData(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      sessionResultJson: serializer.fromJson<String>(json['sessionResultJson']),
      sketchImagePath: serializer.fromJson<String>(json['sketchImagePath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      syncStatus: $OfflineSessionQueueTableTable.$convertersyncStatus.fromJson(
        serializer.fromJson<String>(json['syncStatus']),
      ),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastAttemptedAt: serializer.fromJson<DateTime?>(json['lastAttemptedAt']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'sessionResultJson': serializer.toJson<String>(sessionResultJson),
      'sketchImagePath': serializer.toJson<String>(sketchImagePath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'syncStatus': serializer.toJson<String>(
        $OfflineSessionQueueTableTable.$convertersyncStatus.toJson(syncStatus),
      ),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastAttemptedAt': serializer.toJson<DateTime?>(lastAttemptedAt),
      'errorMessage': serializer.toJson<String?>(errorMessage),
    };
  }

  OfflineSessionQueueTableData copyWith({
    String? id,
    String? userId,
    String? sessionResultJson,
    String? sketchImagePath,
    DateTime? createdAt,
    SyncStatus? syncStatus,
    int? retryCount,
    Value<DateTime?> lastAttemptedAt = const Value.absent(),
    Value<String?> errorMessage = const Value.absent(),
  }) => OfflineSessionQueueTableData(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    sessionResultJson: sessionResultJson ?? this.sessionResultJson,
    sketchImagePath: sketchImagePath ?? this.sketchImagePath,
    createdAt: createdAt ?? this.createdAt,
    syncStatus: syncStatus ?? this.syncStatus,
    retryCount: retryCount ?? this.retryCount,
    lastAttemptedAt: lastAttemptedAt.present
        ? lastAttemptedAt.value
        : this.lastAttemptedAt,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
  );
  OfflineSessionQueueTableData copyWithCompanion(
    OfflineSessionQueueTableCompanion data,
  ) {
    return OfflineSessionQueueTableData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      sessionResultJson: data.sessionResultJson.present
          ? data.sessionResultJson.value
          : this.sessionResultJson,
      sketchImagePath: data.sketchImagePath.present
          ? data.sketchImagePath.value
          : this.sketchImagePath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      lastAttemptedAt: data.lastAttemptedAt.present
          ? data.lastAttemptedAt.value
          : this.lastAttemptedAt,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineSessionQueueTableData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('sessionResultJson: $sessionResultJson, ')
          ..write('sketchImagePath: $sketchImagePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastAttemptedAt: $lastAttemptedAt, ')
          ..write('errorMessage: $errorMessage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    sessionResultJson,
    sketchImagePath,
    createdAt,
    syncStatus,
    retryCount,
    lastAttemptedAt,
    errorMessage,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineSessionQueueTableData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.sessionResultJson == this.sessionResultJson &&
          other.sketchImagePath == this.sketchImagePath &&
          other.createdAt == this.createdAt &&
          other.syncStatus == this.syncStatus &&
          other.retryCount == this.retryCount &&
          other.lastAttemptedAt == this.lastAttemptedAt &&
          other.errorMessage == this.errorMessage);
}

class OfflineSessionQueueTableCompanion
    extends UpdateCompanion<OfflineSessionQueueTableData> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> sessionResultJson;
  final Value<String> sketchImagePath;
  final Value<DateTime> createdAt;
  final Value<SyncStatus> syncStatus;
  final Value<int> retryCount;
  final Value<DateTime?> lastAttemptedAt;
  final Value<String?> errorMessage;
  final Value<int> rowid;
  const OfflineSessionQueueTableCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.sessionResultJson = const Value.absent(),
    this.sketchImagePath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastAttemptedAt = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineSessionQueueTableCompanion.insert({
    required String id,
    required String userId,
    required String sessionResultJson,
    required String sketchImagePath,
    required DateTime createdAt,
    required SyncStatus syncStatus,
    this.retryCount = const Value.absent(),
    this.lastAttemptedAt = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       sessionResultJson = Value(sessionResultJson),
       sketchImagePath = Value(sketchImagePath),
       createdAt = Value(createdAt),
       syncStatus = Value(syncStatus);
  static Insertable<OfflineSessionQueueTableData> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? sessionResultJson,
    Expression<String>? sketchImagePath,
    Expression<DateTime>? createdAt,
    Expression<String>? syncStatus,
    Expression<int>? retryCount,
    Expression<DateTime>? lastAttemptedAt,
    Expression<String>? errorMessage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (sessionResultJson != null) 'session_result_json': sessionResultJson,
      if (sketchImagePath != null) 'sketch_image_path': sketchImagePath,
      if (createdAt != null) 'created_at': createdAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastAttemptedAt != null) 'last_attempted_at': lastAttemptedAt,
      if (errorMessage != null) 'error_message': errorMessage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineSessionQueueTableCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? sessionResultJson,
    Value<String>? sketchImagePath,
    Value<DateTime>? createdAt,
    Value<SyncStatus>? syncStatus,
    Value<int>? retryCount,
    Value<DateTime?>? lastAttemptedAt,
    Value<String?>? errorMessage,
    Value<int>? rowid,
  }) {
    return OfflineSessionQueueTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sessionResultJson: sessionResultJson ?? this.sessionResultJson,
      sketchImagePath: sketchImagePath ?? this.sketchImagePath,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
      retryCount: retryCount ?? this.retryCount,
      lastAttemptedAt: lastAttemptedAt ?? this.lastAttemptedAt,
      errorMessage: errorMessage ?? this.errorMessage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (sessionResultJson.present) {
      map['session_result_json'] = Variable<String>(sessionResultJson.value);
    }
    if (sketchImagePath.present) {
      map['sketch_image_path'] = Variable<String>(sketchImagePath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(
        $OfflineSessionQueueTableTable.$convertersyncStatus.toSql(
          syncStatus.value,
        ),
      );
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastAttemptedAt.present) {
      map['last_attempted_at'] = Variable<DateTime>(lastAttemptedAt.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineSessionQueueTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('sessionResultJson: $sessionResultJson, ')
          ..write('sketchImagePath: $sketchImagePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastAttemptedAt: $lastAttemptedAt, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VisitedGeohashesTableTable extends VisitedGeohashesTable
    with TableInfo<$VisitedGeohashesTableTable, VisitedGeohashesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitedGeohashesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _geohashMeta = const VerificationMeta(
    'geohash',
  );
  @override
  late final GeneratedColumn<String> geohash = GeneratedColumn<String>(
    'geohash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstVisitedAtMeta = const VerificationMeta(
    'firstVisitedAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstVisitedAt =
      GeneratedColumn<DateTime>(
        'first_visited_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastVisitedAtMeta = const VerificationMeta(
    'lastVisitedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastVisitedAt =
      GeneratedColumn<DateTime>(
        'last_visited_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _visitCountMeta = const VerificationMeta(
    'visitCount',
  );
  @override
  late final GeneratedColumn<int> visitCount = GeneratedColumn<int>(
    'visit_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    geohash,
    userId,
    firstVisitedAt,
    lastVisitedAt,
    visitCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visited_geohashes_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<VisitedGeohashesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('geohash')) {
      context.handle(
        _geohashMeta,
        geohash.isAcceptableOrUnknown(data['geohash']!, _geohashMeta),
      );
    } else if (isInserting) {
      context.missing(_geohashMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('first_visited_at')) {
      context.handle(
        _firstVisitedAtMeta,
        firstVisitedAt.isAcceptableOrUnknown(
          data['first_visited_at']!,
          _firstVisitedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstVisitedAtMeta);
    }
    if (data.containsKey('last_visited_at')) {
      context.handle(
        _lastVisitedAtMeta,
        lastVisitedAt.isAcceptableOrUnknown(
          data['last_visited_at']!,
          _lastVisitedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastVisitedAtMeta);
    }
    if (data.containsKey('visit_count')) {
      context.handle(
        _visitCountMeta,
        visitCount.isAcceptableOrUnknown(data['visit_count']!, _visitCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {geohash, userId};
  @override
  VisitedGeohashesTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VisitedGeohashesTableData(
      geohash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geohash'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      firstVisitedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_visited_at'],
      )!,
      lastVisitedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_visited_at'],
      )!,
      visitCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}visit_count'],
      )!,
    );
  }

  @override
  $VisitedGeohashesTableTable createAlias(String alias) {
    return $VisitedGeohashesTableTable(attachedDatabase, alias);
  }
}

class VisitedGeohashesTableData extends DataClass
    implements Insertable<VisitedGeohashesTableData> {
  /// Geohash Base32 격자 코드. (복합 기본키)
  final String geohash;

  /// 방문한 사용자의 고유 식별자. (복합 기본키)
  final String userId;

  /// 해당 타일을 최초로 방문한 일시.
  final DateTime firstVisitedAt;

  /// 해당 타일을 가장 최근에 방문한 일시.
  final DateTime lastVisitedAt;

  /// 해당 타일에 누적 방문한 총 세션 횟수.
  final int visitCount;
  const VisitedGeohashesTableData({
    required this.geohash,
    required this.userId,
    required this.firstVisitedAt,
    required this.lastVisitedAt,
    required this.visitCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['geohash'] = Variable<String>(geohash);
    map['user_id'] = Variable<String>(userId);
    map['first_visited_at'] = Variable<DateTime>(firstVisitedAt);
    map['last_visited_at'] = Variable<DateTime>(lastVisitedAt);
    map['visit_count'] = Variable<int>(visitCount);
    return map;
  }

  VisitedGeohashesTableCompanion toCompanion(bool nullToAbsent) {
    return VisitedGeohashesTableCompanion(
      geohash: Value(geohash),
      userId: Value(userId),
      firstVisitedAt: Value(firstVisitedAt),
      lastVisitedAt: Value(lastVisitedAt),
      visitCount: Value(visitCount),
    );
  }

  factory VisitedGeohashesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VisitedGeohashesTableData(
      geohash: serializer.fromJson<String>(json['geohash']),
      userId: serializer.fromJson<String>(json['userId']),
      firstVisitedAt: serializer.fromJson<DateTime>(json['firstVisitedAt']),
      lastVisitedAt: serializer.fromJson<DateTime>(json['lastVisitedAt']),
      visitCount: serializer.fromJson<int>(json['visitCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'geohash': serializer.toJson<String>(geohash),
      'userId': serializer.toJson<String>(userId),
      'firstVisitedAt': serializer.toJson<DateTime>(firstVisitedAt),
      'lastVisitedAt': serializer.toJson<DateTime>(lastVisitedAt),
      'visitCount': serializer.toJson<int>(visitCount),
    };
  }

  VisitedGeohashesTableData copyWith({
    String? geohash,
    String? userId,
    DateTime? firstVisitedAt,
    DateTime? lastVisitedAt,
    int? visitCount,
  }) => VisitedGeohashesTableData(
    geohash: geohash ?? this.geohash,
    userId: userId ?? this.userId,
    firstVisitedAt: firstVisitedAt ?? this.firstVisitedAt,
    lastVisitedAt: lastVisitedAt ?? this.lastVisitedAt,
    visitCount: visitCount ?? this.visitCount,
  );
  VisitedGeohashesTableData copyWithCompanion(
    VisitedGeohashesTableCompanion data,
  ) {
    return VisitedGeohashesTableData(
      geohash: data.geohash.present ? data.geohash.value : this.geohash,
      userId: data.userId.present ? data.userId.value : this.userId,
      firstVisitedAt: data.firstVisitedAt.present
          ? data.firstVisitedAt.value
          : this.firstVisitedAt,
      lastVisitedAt: data.lastVisitedAt.present
          ? data.lastVisitedAt.value
          : this.lastVisitedAt,
      visitCount: data.visitCount.present
          ? data.visitCount.value
          : this.visitCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VisitedGeohashesTableData(')
          ..write('geohash: $geohash, ')
          ..write('userId: $userId, ')
          ..write('firstVisitedAt: $firstVisitedAt, ')
          ..write('lastVisitedAt: $lastVisitedAt, ')
          ..write('visitCount: $visitCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(geohash, userId, firstVisitedAt, lastVisitedAt, visitCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VisitedGeohashesTableData &&
          other.geohash == this.geohash &&
          other.userId == this.userId &&
          other.firstVisitedAt == this.firstVisitedAt &&
          other.lastVisitedAt == this.lastVisitedAt &&
          other.visitCount == this.visitCount);
}

class VisitedGeohashesTableCompanion
    extends UpdateCompanion<VisitedGeohashesTableData> {
  final Value<String> geohash;
  final Value<String> userId;
  final Value<DateTime> firstVisitedAt;
  final Value<DateTime> lastVisitedAt;
  final Value<int> visitCount;
  final Value<int> rowid;
  const VisitedGeohashesTableCompanion({
    this.geohash = const Value.absent(),
    this.userId = const Value.absent(),
    this.firstVisitedAt = const Value.absent(),
    this.lastVisitedAt = const Value.absent(),
    this.visitCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VisitedGeohashesTableCompanion.insert({
    required String geohash,
    required String userId,
    required DateTime firstVisitedAt,
    required DateTime lastVisitedAt,
    this.visitCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : geohash = Value(geohash),
       userId = Value(userId),
       firstVisitedAt = Value(firstVisitedAt),
       lastVisitedAt = Value(lastVisitedAt);
  static Insertable<VisitedGeohashesTableData> custom({
    Expression<String>? geohash,
    Expression<String>? userId,
    Expression<DateTime>? firstVisitedAt,
    Expression<DateTime>? lastVisitedAt,
    Expression<int>? visitCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (geohash != null) 'geohash': geohash,
      if (userId != null) 'user_id': userId,
      if (firstVisitedAt != null) 'first_visited_at': firstVisitedAt,
      if (lastVisitedAt != null) 'last_visited_at': lastVisitedAt,
      if (visitCount != null) 'visit_count': visitCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VisitedGeohashesTableCompanion copyWith({
    Value<String>? geohash,
    Value<String>? userId,
    Value<DateTime>? firstVisitedAt,
    Value<DateTime>? lastVisitedAt,
    Value<int>? visitCount,
    Value<int>? rowid,
  }) {
    return VisitedGeohashesTableCompanion(
      geohash: geohash ?? this.geohash,
      userId: userId ?? this.userId,
      firstVisitedAt: firstVisitedAt ?? this.firstVisitedAt,
      lastVisitedAt: lastVisitedAt ?? this.lastVisitedAt,
      visitCount: visitCount ?? this.visitCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (geohash.present) {
      map['geohash'] = Variable<String>(geohash.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (firstVisitedAt.present) {
      map['first_visited_at'] = Variable<DateTime>(firstVisitedAt.value);
    }
    if (lastVisitedAt.present) {
      map['last_visited_at'] = Variable<DateTime>(lastVisitedAt.value);
    }
    if (visitCount.present) {
      map['visit_count'] = Variable<int>(visitCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitedGeohashesTableCompanion(')
          ..write('geohash: $geohash, ')
          ..write('userId: $userId, ')
          ..write('firstVisitedAt: $firstVisitedAt, ')
          ..write('lastVisitedAt: $lastVisitedAt, ')
          ..write('visitCount: $visitCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TrackingSessionsTableTable trackingSessionsTable =
      $TrackingSessionsTableTable(this);
  late final $LocationPointsTableTable locationPointsTable =
      $LocationPointsTableTable(this);
  late final $MissionInstancesTableTable missionInstancesTable =
      $MissionInstancesTableTable(this);
  late final $OfflineSessionQueueTableTable offlineSessionQueueTable =
      $OfflineSessionQueueTableTable(this);
  late final $VisitedGeohashesTableTable visitedGeohashesTable =
      $VisitedGeohashesTableTable(this);
  late final SessionDao sessionDao = SessionDao(this as AppDatabase);
  late final OfflineSessionQueueDao offlineSessionQueueDao =
      OfflineSessionQueueDao(this as AppDatabase);
  late final ExplorationDao explorationDao = ExplorationDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    trackingSessionsTable,
    locationPointsTable,
    missionInstancesTable,
    offlineSessionQueueTable,
    visitedGeohashesTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracking_sessions_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('location_points_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracking_sessions_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('mission_instances_table', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TrackingSessionsTableTableCreateCompanionBuilder =
    TrackingSessionsTableCompanion Function({
      required String id,
      required String userId,
      required ActivityType activityType,
      required SessionStatus status,
      required DateTime startedAt,
      Value<int> elapsedDurationSeconds,
      Value<int> movingDurationSeconds,
      Value<double> distanceInMeters,
      Value<int> caloriesBurned,
      Value<int?> averagePaceInSeconds,
      Value<double?> averageSpeedKmh,
      Value<int> rowid,
    });
typedef $$TrackingSessionsTableTableUpdateCompanionBuilder =
    TrackingSessionsTableCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<ActivityType> activityType,
      Value<SessionStatus> status,
      Value<DateTime> startedAt,
      Value<int> elapsedDurationSeconds,
      Value<int> movingDurationSeconds,
      Value<double> distanceInMeters,
      Value<int> caloriesBurned,
      Value<int?> averagePaceInSeconds,
      Value<double?> averageSpeedKmh,
      Value<int> rowid,
    });

final class $$TrackingSessionsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TrackingSessionsTableTable,
          TrackingSessionsTableData
        > {
  $$TrackingSessionsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $LocationPointsTableTable,
    List<LocationPointsTableData>
  >
  _locationPointsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.locationPointsTable,
        aliasName:
            'tracking_sessions_table__id__location_points_table__session_id',
      );

  $$LocationPointsTableTableProcessedTableManager get locationPointsTableRefs {
    final manager = $$LocationPointsTableTableTableManager(
      $_db,
      $_db.locationPointsTable,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _locationPointsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MissionInstancesTableTable,
    List<MissionInstancesTableData>
  >
  _missionInstancesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.missionInstancesTable,
        aliasName:
            'tracking_sessions_table__id__mission_instances_table__session_id',
      );

  $$MissionInstancesTableTableProcessedTableManager
  get missionInstancesTableRefs {
    final manager = $$MissionInstancesTableTableTableManager(
      $_db,
      $_db.missionInstancesTable,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _missionInstancesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TrackingSessionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $TrackingSessionsTableTable> {
  $$TrackingSessionsTableTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ActivityType, ActivityType, String>
  get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<SessionStatus, SessionStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedDurationSeconds => $composableBuilder(
    column: $table.elapsedDurationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get movingDurationSeconds => $composableBuilder(
    column: $table.movingDurationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceInMeters => $composableBuilder(
    column: $table.distanceInMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get caloriesBurned => $composableBuilder(
    column: $table.caloriesBurned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get averagePaceInSeconds => $composableBuilder(
    column: $table.averagePaceInSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get averageSpeedKmh => $composableBuilder(
    column: $table.averageSpeedKmh,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> locationPointsTableRefs(
    Expression<bool> Function($$LocationPointsTableTableFilterComposer f) f,
  ) {
    final $$LocationPointsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.locationPointsTable,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocationPointsTableTableFilterComposer(
            $db: $db,
            $table: $db.locationPointsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> missionInstancesTableRefs(
    Expression<bool> Function($$MissionInstancesTableTableFilterComposer f) f,
  ) {
    final $$MissionInstancesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.missionInstancesTable,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MissionInstancesTableTableFilterComposer(
                $db: $db,
                $table: $db.missionInstancesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TrackingSessionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackingSessionsTableTable> {
  $$TrackingSessionsTableTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedDurationSeconds => $composableBuilder(
    column: $table.elapsedDurationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get movingDurationSeconds => $composableBuilder(
    column: $table.movingDurationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceInMeters => $composableBuilder(
    column: $table.distanceInMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get caloriesBurned => $composableBuilder(
    column: $table.caloriesBurned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get averagePaceInSeconds => $composableBuilder(
    column: $table.averagePaceInSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get averageSpeedKmh => $composableBuilder(
    column: $table.averageSpeedKmh,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrackingSessionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackingSessionsTableTable> {
  $$TrackingSessionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ActivityType, String> get activityType =>
      $composableBuilder(
        column: $table.activityType,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<SessionStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get elapsedDurationSeconds => $composableBuilder(
    column: $table.elapsedDurationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get movingDurationSeconds => $composableBuilder(
    column: $table.movingDurationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceInMeters => $composableBuilder(
    column: $table.distanceInMeters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get caloriesBurned => $composableBuilder(
    column: $table.caloriesBurned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get averagePaceInSeconds => $composableBuilder(
    column: $table.averagePaceInSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get averageSpeedKmh => $composableBuilder(
    column: $table.averageSpeedKmh,
    builder: (column) => column,
  );

  Expression<T> locationPointsTableRefs<T extends Object>(
    Expression<T> Function($$LocationPointsTableTableAnnotationComposer a) f,
  ) {
    final $$LocationPointsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.locationPointsTable,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LocationPointsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.locationPointsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> missionInstancesTableRefs<T extends Object>(
    Expression<T> Function($$MissionInstancesTableTableAnnotationComposer a) f,
  ) {
    final $$MissionInstancesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.missionInstancesTable,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MissionInstancesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.missionInstancesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TrackingSessionsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackingSessionsTableTable,
          TrackingSessionsTableData,
          $$TrackingSessionsTableTableFilterComposer,
          $$TrackingSessionsTableTableOrderingComposer,
          $$TrackingSessionsTableTableAnnotationComposer,
          $$TrackingSessionsTableTableCreateCompanionBuilder,
          $$TrackingSessionsTableTableUpdateCompanionBuilder,
          (TrackingSessionsTableData, $$TrackingSessionsTableTableReferences),
          TrackingSessionsTableData,
          PrefetchHooks Function({
            bool locationPointsTableRefs,
            bool missionInstancesTableRefs,
          })
        > {
  $$TrackingSessionsTableTableTableManager(
    _$AppDatabase db,
    $TrackingSessionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackingSessionsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$TrackingSessionsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TrackingSessionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<ActivityType> activityType = const Value.absent(),
                Value<SessionStatus> status = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> elapsedDurationSeconds = const Value.absent(),
                Value<int> movingDurationSeconds = const Value.absent(),
                Value<double> distanceInMeters = const Value.absent(),
                Value<int> caloriesBurned = const Value.absent(),
                Value<int?> averagePaceInSeconds = const Value.absent(),
                Value<double?> averageSpeedKmh = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackingSessionsTableCompanion(
                id: id,
                userId: userId,
                activityType: activityType,
                status: status,
                startedAt: startedAt,
                elapsedDurationSeconds: elapsedDurationSeconds,
                movingDurationSeconds: movingDurationSeconds,
                distanceInMeters: distanceInMeters,
                caloriesBurned: caloriesBurned,
                averagePaceInSeconds: averagePaceInSeconds,
                averageSpeedKmh: averageSpeedKmh,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required ActivityType activityType,
                required SessionStatus status,
                required DateTime startedAt,
                Value<int> elapsedDurationSeconds = const Value.absent(),
                Value<int> movingDurationSeconds = const Value.absent(),
                Value<double> distanceInMeters = const Value.absent(),
                Value<int> caloriesBurned = const Value.absent(),
                Value<int?> averagePaceInSeconds = const Value.absent(),
                Value<double?> averageSpeedKmh = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackingSessionsTableCompanion.insert(
                id: id,
                userId: userId,
                activityType: activityType,
                status: status,
                startedAt: startedAt,
                elapsedDurationSeconds: elapsedDurationSeconds,
                movingDurationSeconds: movingDurationSeconds,
                distanceInMeters: distanceInMeters,
                caloriesBurned: caloriesBurned,
                averagePaceInSeconds: averagePaceInSeconds,
                averageSpeedKmh: averageSpeedKmh,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $TrackingSessionsTableTable,
                    TrackingSessionsTableData
                  >(table),
                  $$TrackingSessionsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                locationPointsTableRefs = false,
                missionInstancesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (locationPointsTableRefs) db.locationPointsTable,
                    if (missionInstancesTableRefs) db.missionInstancesTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (locationPointsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          TrackingSessionsTableData,
                          $TrackingSessionsTableTable,
                          LocationPointsTableData,
                          $LocationPointsTableTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$TrackingSessionsTableTableReferences
                                  ._locationPointsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrackingSessionsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).locationPointsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (missionInstancesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          TrackingSessionsTableData,
                          $TrackingSessionsTableTable,
                          MissionInstancesTableData,
                          $MissionInstancesTableTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$TrackingSessionsTableTableReferences
                                  ._missionInstancesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TrackingSessionsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).missionInstancesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TrackingSessionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackingSessionsTableTable,
      TrackingSessionsTableData,
      $$TrackingSessionsTableTableFilterComposer,
      $$TrackingSessionsTableTableOrderingComposer,
      $$TrackingSessionsTableTableAnnotationComposer,
      $$TrackingSessionsTableTableCreateCompanionBuilder,
      $$TrackingSessionsTableTableUpdateCompanionBuilder,
      (TrackingSessionsTableData, $$TrackingSessionsTableTableReferences),
      TrackingSessionsTableData,
      PrefetchHooks Function({
        bool locationPointsTableRefs,
        bool missionInstancesTableRefs,
      })
    >;
typedef $$LocationPointsTableTableCreateCompanionBuilder =
    LocationPointsTableCompanion Function({
      Value<int> sequenceId,
      required String sessionId,
      required double latitude,
      required double longitude,
      required DateTime timestamp,
      Value<double?> altitude,
      Value<double?> speed,
    });
typedef $$LocationPointsTableTableUpdateCompanionBuilder =
    LocationPointsTableCompanion Function({
      Value<int> sequenceId,
      Value<String> sessionId,
      Value<double> latitude,
      Value<double> longitude,
      Value<DateTime> timestamp,
      Value<double?> altitude,
      Value<double?> speed,
    });

final class $$LocationPointsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LocationPointsTableTable,
          LocationPointsTableData
        > {
  $$LocationPointsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TrackingSessionsTableTable _sessionIdTable(_$AppDatabase db) =>
      db.trackingSessionsTable.createAlias(
        'location_points_table__session_id__tracking_sessions_table__id',
      );

  $$TrackingSessionsTableTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$TrackingSessionsTableTableTableManager(
      $_db,
      $_db.trackingSessionsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LocationPointsTableTableFilterComposer
    extends Composer<_$AppDatabase, $LocationPointsTableTable> {
  $$LocationPointsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sequenceId => $composableBuilder(
    column: $table.sequenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get altitude => $composableBuilder(
    column: $table.altitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnFilters(column),
  );

  $$TrackingSessionsTableTableFilterComposer get sessionId {
    final $$TrackingSessionsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.trackingSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TrackingSessionsTableTableFilterComposer(
                $db: $db,
                $table: $db.trackingSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$LocationPointsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LocationPointsTableTable> {
  $$LocationPointsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sequenceId => $composableBuilder(
    column: $table.sequenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get altitude => $composableBuilder(
    column: $table.altitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnOrderings(column),
  );

  $$TrackingSessionsTableTableOrderingComposer get sessionId {
    final $$TrackingSessionsTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.trackingSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TrackingSessionsTableTableOrderingComposer(
                $db: $db,
                $table: $db.trackingSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$LocationPointsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocationPointsTableTable> {
  $$LocationPointsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sequenceId => $composableBuilder(
    column: $table.sequenceId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<double> get altitude =>
      $composableBuilder(column: $table.altitude, builder: (column) => column);

  GeneratedColumn<double> get speed =>
      $composableBuilder(column: $table.speed, builder: (column) => column);

  $$TrackingSessionsTableTableAnnotationComposer get sessionId {
    final $$TrackingSessionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.trackingSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TrackingSessionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.trackingSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$LocationPointsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocationPointsTableTable,
          LocationPointsTableData,
          $$LocationPointsTableTableFilterComposer,
          $$LocationPointsTableTableOrderingComposer,
          $$LocationPointsTableTableAnnotationComposer,
          $$LocationPointsTableTableCreateCompanionBuilder,
          $$LocationPointsTableTableUpdateCompanionBuilder,
          (LocationPointsTableData, $$LocationPointsTableTableReferences),
          LocationPointsTableData,
          PrefetchHooks Function({bool sessionId})
        > {
  $$LocationPointsTableTableTableManager(
    _$AppDatabase db,
    $LocationPointsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocationPointsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocationPointsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocationPointsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> sequenceId = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<double?> altitude = const Value.absent(),
                Value<double?> speed = const Value.absent(),
              }) => LocationPointsTableCompanion(
                sequenceId: sequenceId,
                sessionId: sessionId,
                latitude: latitude,
                longitude: longitude,
                timestamp: timestamp,
                altitude: altitude,
                speed: speed,
              ),
          createCompanionCallback:
              ({
                Value<int> sequenceId = const Value.absent(),
                required String sessionId,
                required double latitude,
                required double longitude,
                required DateTime timestamp,
                Value<double?> altitude = const Value.absent(),
                Value<double?> speed = const Value.absent(),
              }) => LocationPointsTableCompanion.insert(
                sequenceId: sequenceId,
                sessionId: sessionId,
                latitude: latitude,
                longitude: longitude,
                timestamp: timestamp,
                altitude: altitude,
                speed: speed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $LocationPointsTableTable,
                    LocationPointsTableData
                  >(table),
                  $$LocationPointsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable:
                                    $$LocationPointsTableTableReferences
                                        ._sessionIdTable(db),
                                referencedColumn:
                                    $$LocationPointsTableTableReferences
                                        ._sessionIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$LocationPointsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocationPointsTableTable,
      LocationPointsTableData,
      $$LocationPointsTableTableFilterComposer,
      $$LocationPointsTableTableOrderingComposer,
      $$LocationPointsTableTableAnnotationComposer,
      $$LocationPointsTableTableCreateCompanionBuilder,
      $$LocationPointsTableTableUpdateCompanionBuilder,
      (LocationPointsTableData, $$LocationPointsTableTableReferences),
      LocationPointsTableData,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$MissionInstancesTableTableCreateCompanionBuilder =
    MissionInstancesTableCompanion Function({
      required String id,
      required String sessionId,
      required String missionTemplateId,
      required MissionAxis axis,
      Value<double?> baselineValue,
      Value<double> currentValue,
      Value<int> achievedTier,
      Value<String?> partId,
      Value<int> rowid,
    });
typedef $$MissionInstancesTableTableUpdateCompanionBuilder =
    MissionInstancesTableCompanion Function({
      Value<String> id,
      Value<String> sessionId,
      Value<String> missionTemplateId,
      Value<MissionAxis> axis,
      Value<double?> baselineValue,
      Value<double> currentValue,
      Value<int> achievedTier,
      Value<String?> partId,
      Value<int> rowid,
    });

final class $$MissionInstancesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MissionInstancesTableTable,
          MissionInstancesTableData
        > {
  $$MissionInstancesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TrackingSessionsTableTable _sessionIdTable(_$AppDatabase db) =>
      db.trackingSessionsTable.createAlias(
        'mission_instances_table__session_id__tracking_sessions_table__id',
      );

  $$TrackingSessionsTableTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$TrackingSessionsTableTableTableManager(
      $_db,
      $_db.trackingSessionsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MissionInstancesTableTableFilterComposer
    extends Composer<_$AppDatabase, $MissionInstancesTableTable> {
  $$MissionInstancesTableTableFilterComposer({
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

  ColumnFilters<String> get missionTemplateId => $composableBuilder(
    column: $table.missionTemplateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MissionAxis, MissionAxis, String> get axis =>
      $composableBuilder(
        column: $table.axis,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get baselineValue => $composableBuilder(
    column: $table.baselineValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentValue => $composableBuilder(
    column: $table.currentValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get achievedTier => $composableBuilder(
    column: $table.achievedTier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partId => $composableBuilder(
    column: $table.partId,
    builder: (column) => ColumnFilters(column),
  );

  $$TrackingSessionsTableTableFilterComposer get sessionId {
    final $$TrackingSessionsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.trackingSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TrackingSessionsTableTableFilterComposer(
                $db: $db,
                $table: $db.trackingSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MissionInstancesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MissionInstancesTableTable> {
  $$MissionInstancesTableTableOrderingComposer({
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

  ColumnOrderings<String> get missionTemplateId => $composableBuilder(
    column: $table.missionTemplateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get axis => $composableBuilder(
    column: $table.axis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get baselineValue => $composableBuilder(
    column: $table.baselineValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentValue => $composableBuilder(
    column: $table.currentValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get achievedTier => $composableBuilder(
    column: $table.achievedTier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partId => $composableBuilder(
    column: $table.partId,
    builder: (column) => ColumnOrderings(column),
  );

  $$TrackingSessionsTableTableOrderingComposer get sessionId {
    final $$TrackingSessionsTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.trackingSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TrackingSessionsTableTableOrderingComposer(
                $db: $db,
                $table: $db.trackingSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MissionInstancesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MissionInstancesTableTable> {
  $$MissionInstancesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get missionTemplateId => $composableBuilder(
    column: $table.missionTemplateId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<MissionAxis, String> get axis =>
      $composableBuilder(column: $table.axis, builder: (column) => column);

  GeneratedColumn<double> get baselineValue => $composableBuilder(
    column: $table.baselineValue,
    builder: (column) => column,
  );

  GeneratedColumn<double> get currentValue => $composableBuilder(
    column: $table.currentValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get achievedTier => $composableBuilder(
    column: $table.achievedTier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partId =>
      $composableBuilder(column: $table.partId, builder: (column) => column);

  $$TrackingSessionsTableTableAnnotationComposer get sessionId {
    final $$TrackingSessionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.trackingSessionsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TrackingSessionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.trackingSessionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MissionInstancesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MissionInstancesTableTable,
          MissionInstancesTableData,
          $$MissionInstancesTableTableFilterComposer,
          $$MissionInstancesTableTableOrderingComposer,
          $$MissionInstancesTableTableAnnotationComposer,
          $$MissionInstancesTableTableCreateCompanionBuilder,
          $$MissionInstancesTableTableUpdateCompanionBuilder,
          (MissionInstancesTableData, $$MissionInstancesTableTableReferences),
          MissionInstancesTableData,
          PrefetchHooks Function({bool sessionId})
        > {
  $$MissionInstancesTableTableTableManager(
    _$AppDatabase db,
    $MissionInstancesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MissionInstancesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MissionInstancesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MissionInstancesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> missionTemplateId = const Value.absent(),
                Value<MissionAxis> axis = const Value.absent(),
                Value<double?> baselineValue = const Value.absent(),
                Value<double> currentValue = const Value.absent(),
                Value<int> achievedTier = const Value.absent(),
                Value<String?> partId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MissionInstancesTableCompanion(
                id: id,
                sessionId: sessionId,
                missionTemplateId: missionTemplateId,
                axis: axis,
                baselineValue: baselineValue,
                currentValue: currentValue,
                achievedTier: achievedTier,
                partId: partId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sessionId,
                required String missionTemplateId,
                required MissionAxis axis,
                Value<double?> baselineValue = const Value.absent(),
                Value<double> currentValue = const Value.absent(),
                Value<int> achievedTier = const Value.absent(),
                Value<String?> partId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MissionInstancesTableCompanion.insert(
                id: id,
                sessionId: sessionId,
                missionTemplateId: missionTemplateId,
                axis: axis,
                baselineValue: baselineValue,
                currentValue: currentValue,
                achievedTier: achievedTier,
                partId: partId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MissionInstancesTableTable,
                    MissionInstancesTableData
                  >(table),
                  $$MissionInstancesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable:
                                    $$MissionInstancesTableTableReferences
                                        ._sessionIdTable(db),
                                referencedColumn:
                                    $$MissionInstancesTableTableReferences
                                        ._sessionIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$MissionInstancesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MissionInstancesTableTable,
      MissionInstancesTableData,
      $$MissionInstancesTableTableFilterComposer,
      $$MissionInstancesTableTableOrderingComposer,
      $$MissionInstancesTableTableAnnotationComposer,
      $$MissionInstancesTableTableCreateCompanionBuilder,
      $$MissionInstancesTableTableUpdateCompanionBuilder,
      (MissionInstancesTableData, $$MissionInstancesTableTableReferences),
      MissionInstancesTableData,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$OfflineSessionQueueTableTableCreateCompanionBuilder =
    OfflineSessionQueueTableCompanion Function({
      required String id,
      required String userId,
      required String sessionResultJson,
      required String sketchImagePath,
      required DateTime createdAt,
      required SyncStatus syncStatus,
      Value<int> retryCount,
      Value<DateTime?> lastAttemptedAt,
      Value<String?> errorMessage,
      Value<int> rowid,
    });
typedef $$OfflineSessionQueueTableTableUpdateCompanionBuilder =
    OfflineSessionQueueTableCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> sessionResultJson,
      Value<String> sketchImagePath,
      Value<DateTime> createdAt,
      Value<SyncStatus> syncStatus,
      Value<int> retryCount,
      Value<DateTime?> lastAttemptedAt,
      Value<String?> errorMessage,
      Value<int> rowid,
    });

class $$OfflineSessionQueueTableTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineSessionQueueTableTable> {
  $$OfflineSessionQueueTableTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionResultJson => $composableBuilder(
    column: $table.sessionResultJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sketchImagePath => $composableBuilder(
    column: $table.sketchImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SyncStatus, SyncStatus, String>
  get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflineSessionQueueTableTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineSessionQueueTableTable> {
  $$OfflineSessionQueueTableTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionResultJson => $composableBuilder(
    column: $table.sessionResultJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sketchImagePath => $composableBuilder(
    column: $table.sketchImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineSessionQueueTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineSessionQueueTableTable> {
  $$OfflineSessionQueueTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get sessionResultJson => $composableBuilder(
    column: $table.sessionResultJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sketchImagePath => $composableBuilder(
    column: $table.sketchImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SyncStatus, String> get syncStatus =>
      $composableBuilder(
        column: $table.syncStatus,
        builder: (column) => column,
      );

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAttemptedAt => $composableBuilder(
    column: $table.lastAttemptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );
}

class $$OfflineSessionQueueTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineSessionQueueTableTable,
          OfflineSessionQueueTableData,
          $$OfflineSessionQueueTableTableFilterComposer,
          $$OfflineSessionQueueTableTableOrderingComposer,
          $$OfflineSessionQueueTableTableAnnotationComposer,
          $$OfflineSessionQueueTableTableCreateCompanionBuilder,
          $$OfflineSessionQueueTableTableUpdateCompanionBuilder,
          (
            OfflineSessionQueueTableData,
            BaseReferences<
              _$AppDatabase,
              $OfflineSessionQueueTableTable,
              OfflineSessionQueueTableData
            >,
          ),
          OfflineSessionQueueTableData,
          PrefetchHooks Function()
        > {
  $$OfflineSessionQueueTableTableTableManager(
    _$AppDatabase db,
    $OfflineSessionQueueTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineSessionQueueTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$OfflineSessionQueueTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OfflineSessionQueueTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> sessionResultJson = const Value.absent(),
                Value<String> sketchImagePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<SyncStatus> syncStatus = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> lastAttemptedAt = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineSessionQueueTableCompanion(
                id: id,
                userId: userId,
                sessionResultJson: sessionResultJson,
                sketchImagePath: sketchImagePath,
                createdAt: createdAt,
                syncStatus: syncStatus,
                retryCount: retryCount,
                lastAttemptedAt: lastAttemptedAt,
                errorMessage: errorMessage,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String sessionResultJson,
                required String sketchImagePath,
                required DateTime createdAt,
                required SyncStatus syncStatus,
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> lastAttemptedAt = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineSessionQueueTableCompanion.insert(
                id: id,
                userId: userId,
                sessionResultJson: sessionResultJson,
                sketchImagePath: sketchImagePath,
                createdAt: createdAt,
                syncStatus: syncStatus,
                retryCount: retryCount,
                lastAttemptedAt: lastAttemptedAt,
                errorMessage: errorMessage,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $OfflineSessionQueueTableTable,
                    OfflineSessionQueueTableData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OfflineSessionQueueTableTable,
                    OfflineSessionQueueTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineSessionQueueTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineSessionQueueTableTable,
      OfflineSessionQueueTableData,
      $$OfflineSessionQueueTableTableFilterComposer,
      $$OfflineSessionQueueTableTableOrderingComposer,
      $$OfflineSessionQueueTableTableAnnotationComposer,
      $$OfflineSessionQueueTableTableCreateCompanionBuilder,
      $$OfflineSessionQueueTableTableUpdateCompanionBuilder,
      (
        OfflineSessionQueueTableData,
        BaseReferences<
          _$AppDatabase,
          $OfflineSessionQueueTableTable,
          OfflineSessionQueueTableData
        >,
      ),
      OfflineSessionQueueTableData,
      PrefetchHooks Function()
    >;
typedef $$VisitedGeohashesTableTableCreateCompanionBuilder =
    VisitedGeohashesTableCompanion Function({
      required String geohash,
      required String userId,
      required DateTime firstVisitedAt,
      required DateTime lastVisitedAt,
      Value<int> visitCount,
      Value<int> rowid,
    });
typedef $$VisitedGeohashesTableTableUpdateCompanionBuilder =
    VisitedGeohashesTableCompanion Function({
      Value<String> geohash,
      Value<String> userId,
      Value<DateTime> firstVisitedAt,
      Value<DateTime> lastVisitedAt,
      Value<int> visitCount,
      Value<int> rowid,
    });

class $$VisitedGeohashesTableTableFilterComposer
    extends Composer<_$AppDatabase, $VisitedGeohashesTableTable> {
  $$VisitedGeohashesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get geohash => $composableBuilder(
    column: $table.geohash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstVisitedAt => $composableBuilder(
    column: $table.firstVisitedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastVisitedAt => $composableBuilder(
    column: $table.lastVisitedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get visitCount => $composableBuilder(
    column: $table.visitCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VisitedGeohashesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $VisitedGeohashesTableTable> {
  $$VisitedGeohashesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get geohash => $composableBuilder(
    column: $table.geohash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstVisitedAt => $composableBuilder(
    column: $table.firstVisitedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastVisitedAt => $composableBuilder(
    column: $table.lastVisitedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get visitCount => $composableBuilder(
    column: $table.visitCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VisitedGeohashesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $VisitedGeohashesTableTable> {
  $$VisitedGeohashesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get geohash =>
      $composableBuilder(column: $table.geohash, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<DateTime> get firstVisitedAt => $composableBuilder(
    column: $table.firstVisitedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastVisitedAt => $composableBuilder(
    column: $table.lastVisitedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get visitCount => $composableBuilder(
    column: $table.visitCount,
    builder: (column) => column,
  );
}

class $$VisitedGeohashesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VisitedGeohashesTableTable,
          VisitedGeohashesTableData,
          $$VisitedGeohashesTableTableFilterComposer,
          $$VisitedGeohashesTableTableOrderingComposer,
          $$VisitedGeohashesTableTableAnnotationComposer,
          $$VisitedGeohashesTableTableCreateCompanionBuilder,
          $$VisitedGeohashesTableTableUpdateCompanionBuilder,
          (
            VisitedGeohashesTableData,
            BaseReferences<
              _$AppDatabase,
              $VisitedGeohashesTableTable,
              VisitedGeohashesTableData
            >,
          ),
          VisitedGeohashesTableData,
          PrefetchHooks Function()
        > {
  $$VisitedGeohashesTableTableTableManager(
    _$AppDatabase db,
    $VisitedGeohashesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisitedGeohashesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$VisitedGeohashesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$VisitedGeohashesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> geohash = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<DateTime> firstVisitedAt = const Value.absent(),
                Value<DateTime> lastVisitedAt = const Value.absent(),
                Value<int> visitCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitedGeohashesTableCompanion(
                geohash: geohash,
                userId: userId,
                firstVisitedAt: firstVisitedAt,
                lastVisitedAt: lastVisitedAt,
                visitCount: visitCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String geohash,
                required String userId,
                required DateTime firstVisitedAt,
                required DateTime lastVisitedAt,
                Value<int> visitCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitedGeohashesTableCompanion.insert(
                geohash: geohash,
                userId: userId,
                firstVisitedAt: firstVisitedAt,
                lastVisitedAt: lastVisitedAt,
                visitCount: visitCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $VisitedGeohashesTableTable,
                    VisitedGeohashesTableData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VisitedGeohashesTableTable,
                    VisitedGeohashesTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VisitedGeohashesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VisitedGeohashesTableTable,
      VisitedGeohashesTableData,
      $$VisitedGeohashesTableTableFilterComposer,
      $$VisitedGeohashesTableTableOrderingComposer,
      $$VisitedGeohashesTableTableAnnotationComposer,
      $$VisitedGeohashesTableTableCreateCompanionBuilder,
      $$VisitedGeohashesTableTableUpdateCompanionBuilder,
      (
        VisitedGeohashesTableData,
        BaseReferences<
          _$AppDatabase,
          $VisitedGeohashesTableTable,
          VisitedGeohashesTableData
        >,
      ),
      VisitedGeohashesTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TrackingSessionsTableTableTableManager get trackingSessionsTable =>
      $$TrackingSessionsTableTableTableManager(_db, _db.trackingSessionsTable);
  $$LocationPointsTableTableTableManager get locationPointsTable =>
      $$LocationPointsTableTableTableManager(_db, _db.locationPointsTable);
  $$MissionInstancesTableTableTableManager get missionInstancesTable =>
      $$MissionInstancesTableTableTableManager(_db, _db.missionInstancesTable);
  $$OfflineSessionQueueTableTableTableManager get offlineSessionQueueTable =>
      $$OfflineSessionQueueTableTableTableManager(
        _db,
        _db.offlineSessionQueueTable,
      );
  $$VisitedGeohashesTableTableTableManager get visitedGeohashesTable =>
      $$VisitedGeohashesTableTableTableManager(_db, _db.visitedGeohashesTable);
}
