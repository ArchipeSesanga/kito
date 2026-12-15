// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ChildrenTable extends Children
    with TableInfo<$ChildrenTable, CachedChild> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChildrenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _centreIdMeta = const VerificationMeta(
    'centreId',
  );
  @override
  late final GeneratedColumn<String> centreId = GeneratedColumn<String>(
    'centre_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classGroupIdMeta = const VerificationMeta(
    'classGroupId',
  );
  @override
  late final GeneratedColumn<String> classGroupId = GeneratedColumn<String>(
    'class_group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classNameMeta = const VerificationMeta(
    'className',
  );
  @override
  late final GeneratedColumn<String> className = GeneratedColumn<String>(
    'class_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _todayStatusMeta = const VerificationMeta(
    'todayStatus',
  );
  @override
  late final GeneratedColumn<String> todayStatus = GeneratedColumn<String>(
    'today_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastEventAtMeta = const VerificationMeta(
    'lastEventAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastEventAt = GeneratedColumn<DateTime>(
    'last_event_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    centreId,
    firstName,
    lastName,
    classGroupId,
    className,
    todayStatus,
    lastEventAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'children';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedChild> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('centre_id')) {
      context.handle(
        _centreIdMeta,
        centreId.isAcceptableOrUnknown(data['centre_id']!, _centreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_centreIdMeta);
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    } else if (isInserting) {
      context.missing(_firstNameMeta);
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    } else if (isInserting) {
      context.missing(_lastNameMeta);
    }
    if (data.containsKey('class_group_id')) {
      context.handle(
        _classGroupIdMeta,
        classGroupId.isAcceptableOrUnknown(
          data['class_group_id']!,
          _classGroupIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_classGroupIdMeta);
    }
    if (data.containsKey('class_name')) {
      context.handle(
        _classNameMeta,
        className.isAcceptableOrUnknown(data['class_name']!, _classNameMeta),
      );
    } else if (isInserting) {
      context.missing(_classNameMeta);
    }
    if (data.containsKey('today_status')) {
      context.handle(
        _todayStatusMeta,
        todayStatus.isAcceptableOrUnknown(
          data['today_status']!,
          _todayStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_todayStatusMeta);
    }
    if (data.containsKey('last_event_at')) {
      context.handle(
        _lastEventAtMeta,
        lastEventAt.isAcceptableOrUnknown(
          data['last_event_at']!,
          _lastEventAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedChild map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedChild(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      centreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}centre_id'],
      )!,
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      )!,
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      )!,
      classGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_group_id'],
      )!,
      className: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_name'],
      )!,
      todayStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}today_status'],
      )!,
      lastEventAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_event_at'],
      ),
    );
  }

  @override
  $ChildrenTable createAlias(String alias) {
    return $ChildrenTable(attachedDatabase, alias);
  }
}

class CachedChild extends DataClass implements Insertable<CachedChild> {
  final String id;
  final String centreId;
  final String firstName;
  final String lastName;
  final String classGroupId;
  final String className;
  final String todayStatus;
  final DateTime? lastEventAt;
  const CachedChild({
    required this.id,
    required this.centreId,
    required this.firstName,
    required this.lastName,
    required this.classGroupId,
    required this.className,
    required this.todayStatus,
    this.lastEventAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['centre_id'] = Variable<String>(centreId);
    map['first_name'] = Variable<String>(firstName);
    map['last_name'] = Variable<String>(lastName);
    map['class_group_id'] = Variable<String>(classGroupId);
    map['class_name'] = Variable<String>(className);
    map['today_status'] = Variable<String>(todayStatus);
    if (!nullToAbsent || lastEventAt != null) {
      map['last_event_at'] = Variable<DateTime>(lastEventAt);
    }
    return map;
  }

  ChildrenCompanion toCompanion(bool nullToAbsent) {
    return ChildrenCompanion(
      id: Value(id),
      centreId: Value(centreId),
      firstName: Value(firstName),
      lastName: Value(lastName),
      classGroupId: Value(classGroupId),
      className: Value(className),
      todayStatus: Value(todayStatus),
      lastEventAt: lastEventAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastEventAt),
    );
  }

  factory CachedChild.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedChild(
      id: serializer.fromJson<String>(json['id']),
      centreId: serializer.fromJson<String>(json['centreId']),
      firstName: serializer.fromJson<String>(json['firstName']),
      lastName: serializer.fromJson<String>(json['lastName']),
      classGroupId: serializer.fromJson<String>(json['classGroupId']),
      className: serializer.fromJson<String>(json['className']),
      todayStatus: serializer.fromJson<String>(json['todayStatus']),
      lastEventAt: serializer.fromJson<DateTime?>(json['lastEventAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'centreId': serializer.toJson<String>(centreId),
      'firstName': serializer.toJson<String>(firstName),
      'lastName': serializer.toJson<String>(lastName),
      'classGroupId': serializer.toJson<String>(classGroupId),
      'className': serializer.toJson<String>(className),
      'todayStatus': serializer.toJson<String>(todayStatus),
      'lastEventAt': serializer.toJson<DateTime?>(lastEventAt),
    };
  }

  CachedChild copyWith({
    String? id,
    String? centreId,
    String? firstName,
    String? lastName,
    String? classGroupId,
    String? className,
    String? todayStatus,
    Value<DateTime?> lastEventAt = const Value.absent(),
  }) => CachedChild(
    id: id ?? this.id,
    centreId: centreId ?? this.centreId,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    classGroupId: classGroupId ?? this.classGroupId,
    className: className ?? this.className,
    todayStatus: todayStatus ?? this.todayStatus,
    lastEventAt: lastEventAt.present ? lastEventAt.value : this.lastEventAt,
  );
  CachedChild copyWithCompanion(ChildrenCompanion data) {
    return CachedChild(
      id: data.id.present ? data.id.value : this.id,
      centreId: data.centreId.present ? data.centreId.value : this.centreId,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      classGroupId: data.classGroupId.present
          ? data.classGroupId.value
          : this.classGroupId,
      className: data.className.present ? data.className.value : this.className,
      todayStatus: data.todayStatus.present
          ? data.todayStatus.value
          : this.todayStatus,
      lastEventAt: data.lastEventAt.present
          ? data.lastEventAt.value
          : this.lastEventAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedChild(')
          ..write('id: $id, ')
          ..write('centreId: $centreId, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('classGroupId: $classGroupId, ')
          ..write('className: $className, ')
          ..write('todayStatus: $todayStatus, ')
          ..write('lastEventAt: $lastEventAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    centreId,
    firstName,
    lastName,
    classGroupId,
    className,
    todayStatus,
    lastEventAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedChild &&
          other.id == this.id &&
          other.centreId == this.centreId &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.classGroupId == this.classGroupId &&
          other.className == this.className &&
          other.todayStatus == this.todayStatus &&
          other.lastEventAt == this.lastEventAt);
}

class ChildrenCompanion extends UpdateCompanion<CachedChild> {
  final Value<String> id;
  final Value<String> centreId;
  final Value<String> firstName;
  final Value<String> lastName;
  final Value<String> classGroupId;
  final Value<String> className;
  final Value<String> todayStatus;
  final Value<DateTime?> lastEventAt;
  final Value<int> rowid;
  const ChildrenCompanion({
    this.id = const Value.absent(),
    this.centreId = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.classGroupId = const Value.absent(),
    this.className = const Value.absent(),
    this.todayStatus = const Value.absent(),
    this.lastEventAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChildrenCompanion.insert({
    required String id,
    required String centreId,
    required String firstName,
    required String lastName,
    required String classGroupId,
    required String className,
    required String todayStatus,
    this.lastEventAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       centreId = Value(centreId),
       firstName = Value(firstName),
       lastName = Value(lastName),
       classGroupId = Value(classGroupId),
       className = Value(className),
       todayStatus = Value(todayStatus);
  static Insertable<CachedChild> custom({
    Expression<String>? id,
    Expression<String>? centreId,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? classGroupId,
    Expression<String>? className,
    Expression<String>? todayStatus,
    Expression<DateTime>? lastEventAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (centreId != null) 'centre_id': centreId,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (classGroupId != null) 'class_group_id': classGroupId,
      if (className != null) 'class_name': className,
      if (todayStatus != null) 'today_status': todayStatus,
      if (lastEventAt != null) 'last_event_at': lastEventAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChildrenCompanion copyWith({
    Value<String>? id,
    Value<String>? centreId,
    Value<String>? firstName,
    Value<String>? lastName,
    Value<String>? classGroupId,
    Value<String>? className,
    Value<String>? todayStatus,
    Value<DateTime?>? lastEventAt,
    Value<int>? rowid,
  }) {
    return ChildrenCompanion(
      id: id ?? this.id,
      centreId: centreId ?? this.centreId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      classGroupId: classGroupId ?? this.classGroupId,
      className: className ?? this.className,
      todayStatus: todayStatus ?? this.todayStatus,
      lastEventAt: lastEventAt ?? this.lastEventAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (centreId.present) {
      map['centre_id'] = Variable<String>(centreId.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (classGroupId.present) {
      map['class_group_id'] = Variable<String>(classGroupId.value);
    }
    if (className.present) {
      map['class_name'] = Variable<String>(className.value);
    }
    if (todayStatus.present) {
      map['today_status'] = Variable<String>(todayStatus.value);
    }
    if (lastEventAt.present) {
      map['last_event_at'] = Variable<DateTime>(lastEventAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChildrenCompanion(')
          ..write('id: $id, ')
          ..write('centreId: $centreId, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('classGroupId: $classGroupId, ')
          ..write('className: $className, ')
          ..write('todayStatus: $todayStatus, ')
          ..write('lastEventAt: $lastEventAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxItemsTable extends OutboxItems
    with TableInfo<$OutboxItemsTable, OutboxItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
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
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    childId,
    payloadJson,
    createdAt,
    attempts,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $OutboxItemsTable createAlias(String alias) {
    return $OutboxItemsTable(attachedDatabase, alias);
  }
}

class OutboxItem extends DataClass implements Insertable<OutboxItem> {
  final String id;
  final String kind;
  final String? childId;
  final String payloadJson;
  final DateTime createdAt;
  final int attempts;
  final String? lastError;
  const OutboxItem({
    required this.id,
    required this.kind,
    this.childId,
    required this.payloadJson,
    required this.createdAt,
    required this.attempts,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || childId != null) {
      map['child_id'] = Variable<String>(childId);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  OutboxItemsCompanion toCompanion(bool nullToAbsent) {
    return OutboxItemsCompanion(
      id: Value(id),
      kind: Value(kind),
      childId: childId == null && nullToAbsent
          ? const Value.absent()
          : Value(childId),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory OutboxItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxItem(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      childId: serializer.fromJson<String?>(json['childId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'childId': serializer.toJson<String?>(childId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  OutboxItem copyWith({
    String? id,
    String? kind,
    Value<String?> childId = const Value.absent(),
    String? payloadJson,
    DateTime? createdAt,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
  }) => OutboxItem(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    childId: childId.present ? childId.value : this.childId,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  OutboxItem copyWithCompanion(OutboxItemsCompanion data) {
    return OutboxItem(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      childId: data.childId.present ? data.childId.value : this.childId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxItem(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('childId: $childId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    childId,
    payloadJson,
    createdAt,
    attempts,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxItem &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.childId == this.childId &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError);
}

class OutboxItemsCompanion extends UpdateCompanion<OutboxItem> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String?> childId;
  final Value<String> payloadJson;
  final Value<DateTime> createdAt;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<int> rowid;
  const OutboxItemsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.childId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxItemsCompanion.insert({
    required String id,
    required String kind,
    this.childId = const Value.absent(),
    required String payloadJson,
    required DateTime createdAt,
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<OutboxItem> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? childId,
    Expression<String>? payloadJson,
    Expression<DateTime>? createdAt,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (childId != null) 'child_id': childId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String?>? childId,
    Value<String>? payloadJson,
    Value<DateTime>? createdAt,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return OutboxItemsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      childId: childId ?? this.childId,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxItemsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('childId: $childId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsedCodesTable extends UsedCodes
    with TableInfo<$UsedCodesTable, UsedCode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsedCodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeIdMeta = const VerificationMeta('codeId');
  @override
  late final GeneratedColumn<String> codeId = GeneratedColumn<String>(
    'code_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedAtMeta = const VerificationMeta('usedAt');
  @override
  late final GeneratedColumn<DateTime> usedAt = GeneratedColumn<DateTime>(
    'used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [codeId, usedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'used_codes';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsedCode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code_id')) {
      context.handle(
        _codeIdMeta,
        codeId.isAcceptableOrUnknown(data['code_id']!, _codeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_codeIdMeta);
    }
    if (data.containsKey('used_at')) {
      context.handle(
        _usedAtMeta,
        usedAt.isAcceptableOrUnknown(data['used_at']!, _usedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_usedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {codeId};
  @override
  UsedCode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsedCode(
      codeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code_id'],
      )!,
      usedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}used_at'],
      )!,
    );
  }

  @override
  $UsedCodesTable createAlias(String alias) {
    return $UsedCodesTable(attachedDatabase, alias);
  }
}

class UsedCode extends DataClass implements Insertable<UsedCode> {
  final String codeId;
  final DateTime usedAt;
  const UsedCode({required this.codeId, required this.usedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code_id'] = Variable<String>(codeId);
    map['used_at'] = Variable<DateTime>(usedAt);
    return map;
  }

  UsedCodesCompanion toCompanion(bool nullToAbsent) {
    return UsedCodesCompanion(codeId: Value(codeId), usedAt: Value(usedAt));
  }

  factory UsedCode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsedCode(
      codeId: serializer.fromJson<String>(json['codeId']),
      usedAt: serializer.fromJson<DateTime>(json['usedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'codeId': serializer.toJson<String>(codeId),
      'usedAt': serializer.toJson<DateTime>(usedAt),
    };
  }

  UsedCode copyWith({String? codeId, DateTime? usedAt}) =>
      UsedCode(codeId: codeId ?? this.codeId, usedAt: usedAt ?? this.usedAt);
  UsedCode copyWithCompanion(UsedCodesCompanion data) {
    return UsedCode(
      codeId: data.codeId.present ? data.codeId.value : this.codeId,
      usedAt: data.usedAt.present ? data.usedAt.value : this.usedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsedCode(')
          ..write('codeId: $codeId, ')
          ..write('usedAt: $usedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(codeId, usedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsedCode &&
          other.codeId == this.codeId &&
          other.usedAt == this.usedAt);
}

class UsedCodesCompanion extends UpdateCompanion<UsedCode> {
  final Value<String> codeId;
  final Value<DateTime> usedAt;
  final Value<int> rowid;
  const UsedCodesCompanion({
    this.codeId = const Value.absent(),
    this.usedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsedCodesCompanion.insert({
    required String codeId,
    required DateTime usedAt,
    this.rowid = const Value.absent(),
  }) : codeId = Value(codeId),
       usedAt = Value(usedAt);
  static Insertable<UsedCode> custom({
    Expression<String>? codeId,
    Expression<DateTime>? usedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (codeId != null) 'code_id': codeId,
      if (usedAt != null) 'used_at': usedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsedCodesCompanion copyWith({
    Value<String>? codeId,
    Value<DateTime>? usedAt,
    Value<int>? rowid,
  }) {
    return UsedCodesCompanion(
      codeId: codeId ?? this.codeId,
      usedAt: usedAt ?? this.usedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (codeId.present) {
      map['code_id'] = Variable<String>(codeId.value);
    }
    if (usedAt.present) {
      map['used_at'] = Variable<DateTime>(usedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsedCodesCompanion(')
          ..write('codeId: $codeId, ')
          ..write('usedAt: $usedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CancelledCodesTable extends CancelledCodes
    with TableInfo<$CancelledCodesTable, CancelledCode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CancelledCodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeIdMeta = const VerificationMeta('codeId');
  @override
  late final GeneratedColumn<String> codeId = GeneratedColumn<String>(
    'code_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [codeId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cancelled_codes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CancelledCode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code_id')) {
      context.handle(
        _codeIdMeta,
        codeId.isAcceptableOrUnknown(data['code_id']!, _codeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_codeIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {codeId};
  @override
  CancelledCode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CancelledCode(
      codeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code_id'],
      )!,
    );
  }

  @override
  $CancelledCodesTable createAlias(String alias) {
    return $CancelledCodesTable(attachedDatabase, alias);
  }
}

class CancelledCode extends DataClass implements Insertable<CancelledCode> {
  final String codeId;
  const CancelledCode({required this.codeId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code_id'] = Variable<String>(codeId);
    return map;
  }

  CancelledCodesCompanion toCompanion(bool nullToAbsent) {
    return CancelledCodesCompanion(codeId: Value(codeId));
  }

  factory CancelledCode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CancelledCode(codeId: serializer.fromJson<String>(json['codeId']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'codeId': serializer.toJson<String>(codeId)};
  }

  CancelledCode copyWith({String? codeId}) =>
      CancelledCode(codeId: codeId ?? this.codeId);
  CancelledCode copyWithCompanion(CancelledCodesCompanion data) {
    return CancelledCode(
      codeId: data.codeId.present ? data.codeId.value : this.codeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CancelledCode(')
          ..write('codeId: $codeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => codeId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CancelledCode && other.codeId == this.codeId);
}

class CancelledCodesCompanion extends UpdateCompanion<CancelledCode> {
  final Value<String> codeId;
  final Value<int> rowid;
  const CancelledCodesCompanion({
    this.codeId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CancelledCodesCompanion.insert({
    required String codeId,
    this.rowid = const Value.absent(),
  }) : codeId = Value(codeId);
  static Insertable<CancelledCode> custom({
    Expression<String>? codeId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (codeId != null) 'code_id': codeId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CancelledCodesCompanion copyWith({Value<String>? codeId, Value<int>? rowid}) {
    return CancelledCodesCompanion(
      codeId: codeId ?? this.codeId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (codeId.present) {
      map['code_id'] = Variable<String>(codeId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CancelledCodesCompanion(')
          ..write('codeId: $codeId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncInfoTable extends SyncInfo
    with TableInfo<$SyncInfoTable, SyncInfoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncInfoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _centreIdMeta = const VerificationMeta(
    'centreId',
  );
  @override
  late final GeneratedColumn<String> centreId = GeneratedColumn<String>(
    'centre_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverTimeMeta = const VerificationMeta(
    'serverTime',
  );
  @override
  late final GeneratedColumn<DateTime> serverTime = GeneratedColumn<DateTime>(
    'server_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    centreId,
    lastSyncedAt,
    serverTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_info';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncInfoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('centre_id')) {
      context.handle(
        _centreIdMeta,
        centreId.isAcceptableOrUnknown(data['centre_id']!, _centreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_centreIdMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSyncedAtMeta);
    }
    if (data.containsKey('server_time')) {
      context.handle(
        _serverTimeMeta,
        serverTime.isAcceptableOrUnknown(data['server_time']!, _serverTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_serverTimeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncInfoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncInfoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      centreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}centre_id'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      )!,
      serverTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}server_time'],
      )!,
    );
  }

  @override
  $SyncInfoTable createAlias(String alias) {
    return $SyncInfoTable(attachedDatabase, alias);
  }
}

class SyncInfoRow extends DataClass implements Insertable<SyncInfoRow> {
  final int id;
  final String centreId;
  final DateTime lastSyncedAt;
  final DateTime serverTime;
  const SyncInfoRow({
    required this.id,
    required this.centreId,
    required this.lastSyncedAt,
    required this.serverTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['centre_id'] = Variable<String>(centreId);
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    map['server_time'] = Variable<DateTime>(serverTime);
    return map;
  }

  SyncInfoCompanion toCompanion(bool nullToAbsent) {
    return SyncInfoCompanion(
      id: Value(id),
      centreId: Value(centreId),
      lastSyncedAt: Value(lastSyncedAt),
      serverTime: Value(serverTime),
    );
  }

  factory SyncInfoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncInfoRow(
      id: serializer.fromJson<int>(json['id']),
      centreId: serializer.fromJson<String>(json['centreId']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
      serverTime: serializer.fromJson<DateTime>(json['serverTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'centreId': serializer.toJson<String>(centreId),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
      'serverTime': serializer.toJson<DateTime>(serverTime),
    };
  }

  SyncInfoRow copyWith({
    int? id,
    String? centreId,
    DateTime? lastSyncedAt,
    DateTime? serverTime,
  }) => SyncInfoRow(
    id: id ?? this.id,
    centreId: centreId ?? this.centreId,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    serverTime: serverTime ?? this.serverTime,
  );
  SyncInfoRow copyWithCompanion(SyncInfoCompanion data) {
    return SyncInfoRow(
      id: data.id.present ? data.id.value : this.id,
      centreId: data.centreId.present ? data.centreId.value : this.centreId,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      serverTime: data.serverTime.present
          ? data.serverTime.value
          : this.serverTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncInfoRow(')
          ..write('id: $id, ')
          ..write('centreId: $centreId, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('serverTime: $serverTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, centreId, lastSyncedAt, serverTime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncInfoRow &&
          other.id == this.id &&
          other.centreId == this.centreId &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.serverTime == this.serverTime);
}

class SyncInfoCompanion extends UpdateCompanion<SyncInfoRow> {
  final Value<int> id;
  final Value<String> centreId;
  final Value<DateTime> lastSyncedAt;
  final Value<DateTime> serverTime;
  const SyncInfoCompanion({
    this.id = const Value.absent(),
    this.centreId = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.serverTime = const Value.absent(),
  });
  SyncInfoCompanion.insert({
    this.id = const Value.absent(),
    required String centreId,
    required DateTime lastSyncedAt,
    required DateTime serverTime,
  }) : centreId = Value(centreId),
       lastSyncedAt = Value(lastSyncedAt),
       serverTime = Value(serverTime);
  static Insertable<SyncInfoRow> custom({
    Expression<int>? id,
    Expression<String>? centreId,
    Expression<DateTime>? lastSyncedAt,
    Expression<DateTime>? serverTime,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (centreId != null) 'centre_id': centreId,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (serverTime != null) 'server_time': serverTime,
    });
  }

  SyncInfoCompanion copyWith({
    Value<int>? id,
    Value<String>? centreId,
    Value<DateTime>? lastSyncedAt,
    Value<DateTime>? serverTime,
  }) {
    return SyncInfoCompanion(
      id: id ?? this.id,
      centreId: centreId ?? this.centreId,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      serverTime: serverTime ?? this.serverTime,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (centreId.present) {
      map['centre_id'] = Variable<String>(centreId.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (serverTime.present) {
      map['server_time'] = Variable<DateTime>(serverTime.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncInfoCompanion(')
          ..write('id: $id, ')
          ..write('centreId: $centreId, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('serverTime: $serverTime')
          ..write(')'))
        .toString();
  }
}

class $PickupAlertsTable extends PickupAlerts
    with TableInfo<$PickupAlertsTable, PickupAlert> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PickupAlertsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _releaseIdMeta = const VerificationMeta(
    'releaseId',
  );
  @override
  late final GeneratedColumn<String> releaseId = GeneratedColumn<String>(
    'release_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta(
    'childId',
  );
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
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
  List<GeneratedColumn> get $columns => [releaseId, childId, reason, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pickup_alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<PickupAlert> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('release_id')) {
      context.handle(
        _releaseIdMeta,
        releaseId.isAcceptableOrUnknown(data['release_id']!, _releaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_releaseIdMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(
        _childIdMeta,
        childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta),
      );
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {releaseId};
  @override
  PickupAlert map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PickupAlert(
      releaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}release_id'],
      )!,
      childId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_id'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PickupAlertsTable createAlias(String alias) {
    return $PickupAlertsTable(attachedDatabase, alias);
  }
}

class PickupAlert extends DataClass implements Insertable<PickupAlert> {
  final String releaseId;
  final String childId;
  final String reason;
  final DateTime createdAt;
  const PickupAlert({
    required this.releaseId,
    required this.childId,
    required this.reason,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['release_id'] = Variable<String>(releaseId);
    map['child_id'] = Variable<String>(childId);
    map['reason'] = Variable<String>(reason);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PickupAlertsCompanion toCompanion(bool nullToAbsent) {
    return PickupAlertsCompanion(
      releaseId: Value(releaseId),
      childId: Value(childId),
      reason: Value(reason),
      createdAt: Value(createdAt),
    );
  }

  factory PickupAlert.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PickupAlert(
      releaseId: serializer.fromJson<String>(json['releaseId']),
      childId: serializer.fromJson<String>(json['childId']),
      reason: serializer.fromJson<String>(json['reason']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'releaseId': serializer.toJson<String>(releaseId),
      'childId': serializer.toJson<String>(childId),
      'reason': serializer.toJson<String>(reason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PickupAlert copyWith({
    String? releaseId,
    String? childId,
    String? reason,
    DateTime? createdAt,
  }) => PickupAlert(
    releaseId: releaseId ?? this.releaseId,
    childId: childId ?? this.childId,
    reason: reason ?? this.reason,
    createdAt: createdAt ?? this.createdAt,
  );
  PickupAlert copyWithCompanion(PickupAlertsCompanion data) {
    return PickupAlert(
      releaseId: data.releaseId.present ? data.releaseId.value : this.releaseId,
      childId: data.childId.present ? data.childId.value : this.childId,
      reason: data.reason.present ? data.reason.value : this.reason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PickupAlert(')
          ..write('releaseId: $releaseId, ')
          ..write('childId: $childId, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(releaseId, childId, reason, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PickupAlert &&
          other.releaseId == this.releaseId &&
          other.childId == this.childId &&
          other.reason == this.reason &&
          other.createdAt == this.createdAt);
}

class PickupAlertsCompanion extends UpdateCompanion<PickupAlert> {
  final Value<String> releaseId;
  final Value<String> childId;
  final Value<String> reason;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PickupAlertsCompanion({
    this.releaseId = const Value.absent(),
    this.childId = const Value.absent(),
    this.reason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PickupAlertsCompanion.insert({
    required String releaseId,
    required String childId,
    required String reason,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : releaseId = Value(releaseId),
       childId = Value(childId),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<PickupAlert> custom({
    Expression<String>? releaseId,
    Expression<String>? childId,
    Expression<String>? reason,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (releaseId != null) 'release_id': releaseId,
      if (childId != null) 'child_id': childId,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PickupAlertsCompanion copyWith({
    Value<String>? releaseId,
    Value<String>? childId,
    Value<String>? reason,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PickupAlertsCompanion(
      releaseId: releaseId ?? this.releaseId,
      childId: childId ?? this.childId,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (releaseId.present) {
      map['release_id'] = Variable<String>(releaseId.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PickupAlertsCompanion(')
          ..write('releaseId: $releaseId, ')
          ..write('childId: $childId, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfilePicturesTable extends ProfilePictures
    with TableInfo<$ProfilePicturesTable, CachedPicture> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilePicturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [uid, bytes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profile_pictures';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedPicture> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid};
  @override
  CachedPicture map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedPicture(
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
    );
  }

  @override
  $ProfilePicturesTable createAlias(String alias) {
    return $ProfilePicturesTable(attachedDatabase, alias);
  }
}

class CachedPicture extends DataClass implements Insertable<CachedPicture> {
  final String uid;
  final Uint8List bytes;
  const CachedPicture({required this.uid, required this.bytes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uid'] = Variable<String>(uid);
    map['bytes'] = Variable<Uint8List>(bytes);
    return map;
  }

  ProfilePicturesCompanion toCompanion(bool nullToAbsent) {
    return ProfilePicturesCompanion(uid: Value(uid), bytes: Value(bytes));
  }

  factory CachedPicture.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedPicture(
      uid: serializer.fromJson<String>(json['uid']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uid': serializer.toJson<String>(uid),
      'bytes': serializer.toJson<Uint8List>(bytes),
    };
  }

  CachedPicture copyWith({String? uid, Uint8List? bytes}) =>
      CachedPicture(uid: uid ?? this.uid, bytes: bytes ?? this.bytes);
  CachedPicture copyWithCompanion(ProfilePicturesCompanion data) {
    return CachedPicture(
      uid: data.uid.present ? data.uid.value : this.uid,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedPicture(')
          ..write('uid: $uid, ')
          ..write('bytes: $bytes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(uid, $driftBlobEquality.hash(bytes));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedPicture &&
          other.uid == this.uid &&
          $driftBlobEquality.equals(other.bytes, this.bytes));
}

class ProfilePicturesCompanion extends UpdateCompanion<CachedPicture> {
  final Value<String> uid;
  final Value<Uint8List> bytes;
  final Value<int> rowid;
  const ProfilePicturesCompanion({
    this.uid = const Value.absent(),
    this.bytes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilePicturesCompanion.insert({
    required String uid,
    required Uint8List bytes,
    this.rowid = const Value.absent(),
  }) : uid = Value(uid),
       bytes = Value(bytes);
  static Insertable<CachedPicture> custom({
    Expression<String>? uid,
    Expression<Uint8List>? bytes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uid != null) 'uid': uid,
      if (bytes != null) 'bytes': bytes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilePicturesCompanion copyWith({
    Value<String>? uid,
    Value<Uint8List>? bytes,
    Value<int>? rowid,
  }) {
    return ProfilePicturesCompanion(
      uid: uid ?? this.uid,
      bytes: bytes ?? this.bytes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilePicturesCompanion(')
          ..write('uid: $uid, ')
          ..write('bytes: $bytes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ChildrenTable children = $ChildrenTable(this);
  late final $OutboxItemsTable outboxItems = $OutboxItemsTable(this);
  late final $UsedCodesTable usedCodes = $UsedCodesTable(this);
  late final $CancelledCodesTable cancelledCodes = $CancelledCodesTable(this);
  late final $SyncInfoTable syncInfo = $SyncInfoTable(this);
  late final $PickupAlertsTable pickupAlerts = $PickupAlertsTable(this);
  late final $ProfilePicturesTable profilePictures = $ProfilePicturesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    children,
    outboxItems,
    usedCodes,
    cancelledCodes,
    syncInfo,
    pickupAlerts,
    profilePictures,
  ];
}

typedef $$ChildrenTableCreateCompanionBuilder = ChildrenCompanion Function({
  required String id,
  required String centreId,
  required String firstName,
  required String lastName,
  required String classGroupId,
  required String className,
  required String todayStatus,
  Value<DateTime?> lastEventAt,
  Value<int> rowid,
});
typedef $$ChildrenTableUpdateCompanionBuilder = ChildrenCompanion Function({
  Value<String> id,
  Value<String> centreId,
  Value<String> firstName,
  Value<String> lastName,
  Value<String> classGroupId,
  Value<String> className,
  Value<String> todayStatus,
  Value<DateTime?> lastEventAt,
  Value<int> rowid,
});

class $$ChildrenTableFilterComposer
    extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableFilterComposer({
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

  ColumnFilters<String> get centreId => $composableBuilder(
    column: $table.centreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get classGroupId => $composableBuilder(
    column: $table.classGroupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get className => $composableBuilder(
    column: $table.className,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get todayStatus => $composableBuilder(
    column: $table.todayStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastEventAt => $composableBuilder(
    column: $table.lastEventAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChildrenTableOrderingComposer
    extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableOrderingComposer({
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

  ColumnOrderings<String> get centreId => $composableBuilder(
    column: $table.centreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get classGroupId => $composableBuilder(
    column: $table.classGroupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get className => $composableBuilder(
    column: $table.className,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get todayStatus => $composableBuilder(
    column: $table.todayStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastEventAt => $composableBuilder(
    column: $table.lastEventAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChildrenTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get centreId =>
      $composableBuilder(column: $table.centreId, builder: (column) => column);

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get classGroupId => $composableBuilder(
    column: $table.classGroupId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get className =>
      $composableBuilder(column: $table.className, builder: (column) => column);

  GeneratedColumn<String> get todayStatus => $composableBuilder(
    column: $table.todayStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastEventAt => $composableBuilder(
    column: $table.lastEventAt,
    builder: (column) => column,
  );
}

class $$ChildrenTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChildrenTable,
          CachedChild,
          $$ChildrenTableFilterComposer,
          $$ChildrenTableOrderingComposer,
          $$ChildrenTableAnnotationComposer,
          $$ChildrenTableCreateCompanionBuilder,
          $$ChildrenTableUpdateCompanionBuilder,
          (
            CachedChild,
            BaseReferences<_$AppDatabase, $ChildrenTable, CachedChild>,
          ),
          CachedChild,
          PrefetchHooks Function()
        > {
  $$ChildrenTableTableManager(_$AppDatabase db, $ChildrenTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChildrenTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChildrenTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChildrenTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> centreId = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String> lastName = const Value.absent(),
                Value<String> classGroupId = const Value.absent(),
                Value<String> className = const Value.absent(),
                Value<String> todayStatus = const Value.absent(),
                Value<DateTime?> lastEventAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChildrenCompanion(
                id: id,
                centreId: centreId,
                firstName: firstName,
                lastName: lastName,
                classGroupId: classGroupId,
                className: className,
                todayStatus: todayStatus,
                lastEventAt: lastEventAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String centreId,
                required String firstName,
                required String lastName,
                required String classGroupId,
                required String className,
                required String todayStatus,
                Value<DateTime?> lastEventAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChildrenCompanion.insert(
                id: id,
                centreId: centreId,
                firstName: firstName,
                lastName: lastName,
                classGroupId: classGroupId,
                className: className,
                todayStatus: todayStatus,
                lastEventAt: lastEventAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChildrenTable, CachedChild>(table),
                  BaseReferences<_$AppDatabase, $ChildrenTable, CachedChild>(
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

typedef $$ChildrenTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChildrenTable,
      CachedChild,
      $$ChildrenTableFilterComposer,
      $$ChildrenTableOrderingComposer,
      $$ChildrenTableAnnotationComposer,
      $$ChildrenTableCreateCompanionBuilder,
      $$ChildrenTableUpdateCompanionBuilder,
      (CachedChild, BaseReferences<_$AppDatabase, $ChildrenTable, CachedChild>),
      CachedChild,
      PrefetchHooks Function()
    >;
typedef $$OutboxItemsTableCreateCompanionBuilder =
    OutboxItemsCompanion Function({
      required String id,
      required String kind,
      Value<String?> childId,
      required String payloadJson,
      required DateTime createdAt,
      Value<int> attempts,
      Value<String?> lastError,
      Value<int> rowid,
    });
typedef $$OutboxItemsTableUpdateCompanionBuilder =
    OutboxItemsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String?> childId,
      Value<String> payloadJson,
      Value<DateTime> createdAt,
      Value<int> attempts,
      Value<String?> lastError,
      Value<int> rowid,
    });

class $$OutboxItemsTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxItemsTable> {
  $$OutboxItemsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxItemsTable> {
  $$OutboxItemsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxItemsTable> {
  $$OutboxItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$OutboxItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxItemsTable,
          OutboxItem,
          $$OutboxItemsTableFilterComposer,
          $$OutboxItemsTableOrderingComposer,
          $$OutboxItemsTableAnnotationComposer,
          $$OutboxItemsTableCreateCompanionBuilder,
          $$OutboxItemsTableUpdateCompanionBuilder,
          (
            OutboxItem,
            BaseReferences<_$AppDatabase, $OutboxItemsTable, OutboxItem>,
          ),
          OutboxItem,
          PrefetchHooks Function()
        > {
  $$OutboxItemsTableTableManager(_$AppDatabase db, $OutboxItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> childId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxItemsCompanion(
                id: id,
                kind: kind,
                childId: childId,
                payloadJson: payloadJson,
                createdAt: createdAt,
                attempts: attempts,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                Value<String?> childId = const Value.absent(),
                required String payloadJson,
                required DateTime createdAt,
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxItemsCompanion.insert(
                id: id,
                kind: kind,
                childId: childId,
                payloadJson: payloadJson,
                createdAt: createdAt,
                attempts: attempts,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxItemsTable, OutboxItem>(table),
                  BaseReferences<_$AppDatabase, $OutboxItemsTable, OutboxItem>(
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

typedef $$OutboxItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxItemsTable,
      OutboxItem,
      $$OutboxItemsTableFilterComposer,
      $$OutboxItemsTableOrderingComposer,
      $$OutboxItemsTableAnnotationComposer,
      $$OutboxItemsTableCreateCompanionBuilder,
      $$OutboxItemsTableUpdateCompanionBuilder,
      (
        OutboxItem,
        BaseReferences<_$AppDatabase, $OutboxItemsTable, OutboxItem>,
      ),
      OutboxItem,
      PrefetchHooks Function()
    >;
typedef $$UsedCodesTableCreateCompanionBuilder = UsedCodesCompanion Function({
  required String codeId,
  required DateTime usedAt,
  Value<int> rowid,
});
typedef $$UsedCodesTableUpdateCompanionBuilder = UsedCodesCompanion Function({
  Value<String> codeId,
  Value<DateTime> usedAt,
  Value<int> rowid,
});

class $$UsedCodesTableFilterComposer
    extends Composer<_$AppDatabase, $UsedCodesTable> {
  $$UsedCodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get codeId => $composableBuilder(
    column: $table.codeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsedCodesTableOrderingComposer
    extends Composer<_$AppDatabase, $UsedCodesTable> {
  $$UsedCodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get codeId => $composableBuilder(
    column: $table.codeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsedCodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsedCodesTable> {
  $$UsedCodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get codeId =>
      $composableBuilder(column: $table.codeId, builder: (column) => column);

  GeneratedColumn<DateTime> get usedAt =>
      $composableBuilder(column: $table.usedAt, builder: (column) => column);
}

class $$UsedCodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsedCodesTable,
          UsedCode,
          $$UsedCodesTableFilterComposer,
          $$UsedCodesTableOrderingComposer,
          $$UsedCodesTableAnnotationComposer,
          $$UsedCodesTableCreateCompanionBuilder,
          $$UsedCodesTableUpdateCompanionBuilder,
          (UsedCode, BaseReferences<_$AppDatabase, $UsedCodesTable, UsedCode>),
          UsedCode,
          PrefetchHooks Function()
        > {
  $$UsedCodesTableTableManager(_$AppDatabase db, $UsedCodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsedCodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsedCodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsedCodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> codeId = const Value.absent(),
                Value<DateTime> usedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsedCodesCompanion(
                codeId: codeId,
                usedAt: usedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String codeId,
                required DateTime usedAt,
                Value<int> rowid = const Value.absent(),
              }) => UsedCodesCompanion.insert(
                codeId: codeId,
                usedAt: usedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsedCodesTable, UsedCode>(table),
                  BaseReferences<_$AppDatabase, $UsedCodesTable, UsedCode>(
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

typedef $$UsedCodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsedCodesTable,
      UsedCode,
      $$UsedCodesTableFilterComposer,
      $$UsedCodesTableOrderingComposer,
      $$UsedCodesTableAnnotationComposer,
      $$UsedCodesTableCreateCompanionBuilder,
      $$UsedCodesTableUpdateCompanionBuilder,
      (UsedCode, BaseReferences<_$AppDatabase, $UsedCodesTable, UsedCode>),
      UsedCode,
      PrefetchHooks Function()
    >;
typedef $$CancelledCodesTableCreateCompanionBuilder =
    CancelledCodesCompanion Function({
      required String codeId,
      Value<int> rowid,
    });
typedef $$CancelledCodesTableUpdateCompanionBuilder =
    CancelledCodesCompanion Function({Value<String> codeId, Value<int> rowid});

class $$CancelledCodesTableFilterComposer
    extends Composer<_$AppDatabase, $CancelledCodesTable> {
  $$CancelledCodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get codeId => $composableBuilder(
    column: $table.codeId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CancelledCodesTableOrderingComposer
    extends Composer<_$AppDatabase, $CancelledCodesTable> {
  $$CancelledCodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get codeId => $composableBuilder(
    column: $table.codeId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CancelledCodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CancelledCodesTable> {
  $$CancelledCodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get codeId =>
      $composableBuilder(column: $table.codeId, builder: (column) => column);
}

class $$CancelledCodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CancelledCodesTable,
          CancelledCode,
          $$CancelledCodesTableFilterComposer,
          $$CancelledCodesTableOrderingComposer,
          $$CancelledCodesTableAnnotationComposer,
          $$CancelledCodesTableCreateCompanionBuilder,
          $$CancelledCodesTableUpdateCompanionBuilder,
          (
            CancelledCode,
            BaseReferences<_$AppDatabase, $CancelledCodesTable, CancelledCode>,
          ),
          CancelledCode,
          PrefetchHooks Function()
        > {
  $$CancelledCodesTableTableManager(
    _$AppDatabase db,
    $CancelledCodesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CancelledCodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CancelledCodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CancelledCodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> codeId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CancelledCodesCompanion(codeId: codeId, rowid: rowid),
          createCompanionCallback: ({
            required String codeId,
            Value<int> rowid = const Value.absent(),
          }) => CancelledCodesCompanion.insert(codeId: codeId, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CancelledCodesTable, CancelledCode>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CancelledCodesTable,
                    CancelledCode
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CancelledCodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CancelledCodesTable,
      CancelledCode,
      $$CancelledCodesTableFilterComposer,
      $$CancelledCodesTableOrderingComposer,
      $$CancelledCodesTableAnnotationComposer,
      $$CancelledCodesTableCreateCompanionBuilder,
      $$CancelledCodesTableUpdateCompanionBuilder,
      (
        CancelledCode,
        BaseReferences<_$AppDatabase, $CancelledCodesTable, CancelledCode>,
      ),
      CancelledCode,
      PrefetchHooks Function()
    >;
typedef $$SyncInfoTableCreateCompanionBuilder = SyncInfoCompanion Function({
  Value<int> id,
  required String centreId,
  required DateTime lastSyncedAt,
  required DateTime serverTime,
});
typedef $$SyncInfoTableUpdateCompanionBuilder = SyncInfoCompanion Function({
  Value<int> id,
  Value<String> centreId,
  Value<DateTime> lastSyncedAt,
  Value<DateTime> serverTime,
});

class $$SyncInfoTableFilterComposer
    extends Composer<_$AppDatabase, $SyncInfoTable> {
  $$SyncInfoTableFilterComposer({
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

  ColumnFilters<String> get centreId => $composableBuilder(
    column: $table.centreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get serverTime => $composableBuilder(
    column: $table.serverTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncInfoTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncInfoTable> {
  $$SyncInfoTableOrderingComposer({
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

  ColumnOrderings<String> get centreId => $composableBuilder(
    column: $table.centreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get serverTime => $composableBuilder(
    column: $table.serverTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncInfoTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncInfoTable> {
  $$SyncInfoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get centreId =>
      $composableBuilder(column: $table.centreId, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get serverTime => $composableBuilder(
    column: $table.serverTime,
    builder: (column) => column,
  );
}

class $$SyncInfoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncInfoTable,
          SyncInfoRow,
          $$SyncInfoTableFilterComposer,
          $$SyncInfoTableOrderingComposer,
          $$SyncInfoTableAnnotationComposer,
          $$SyncInfoTableCreateCompanionBuilder,
          $$SyncInfoTableUpdateCompanionBuilder,
          (
            SyncInfoRow,
            BaseReferences<_$AppDatabase, $SyncInfoTable, SyncInfoRow>,
          ),
          SyncInfoRow,
          PrefetchHooks Function()
        > {
  $$SyncInfoTableTableManager(_$AppDatabase db, $SyncInfoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncInfoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncInfoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncInfoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> centreId = const Value.absent(),
                Value<DateTime> lastSyncedAt = const Value.absent(),
                Value<DateTime> serverTime = const Value.absent(),
              }) => SyncInfoCompanion(
                id: id,
                centreId: centreId,
                lastSyncedAt: lastSyncedAt,
                serverTime: serverTime,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String centreId,
                required DateTime lastSyncedAt,
                required DateTime serverTime,
              }) => SyncInfoCompanion.insert(
                id: id,
                centreId: centreId,
                lastSyncedAt: lastSyncedAt,
                serverTime: serverTime,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncInfoTable, SyncInfoRow>(table),
                  BaseReferences<_$AppDatabase, $SyncInfoTable, SyncInfoRow>(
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

typedef $$SyncInfoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncInfoTable,
      SyncInfoRow,
      $$SyncInfoTableFilterComposer,
      $$SyncInfoTableOrderingComposer,
      $$SyncInfoTableAnnotationComposer,
      $$SyncInfoTableCreateCompanionBuilder,
      $$SyncInfoTableUpdateCompanionBuilder,
      (SyncInfoRow, BaseReferences<_$AppDatabase, $SyncInfoTable, SyncInfoRow>),
      SyncInfoRow,
      PrefetchHooks Function()
    >;
typedef $$PickupAlertsTableCreateCompanionBuilder =
    PickupAlertsCompanion Function({
      required String releaseId,
      required String childId,
      required String reason,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PickupAlertsTableUpdateCompanionBuilder =
    PickupAlertsCompanion Function({
      Value<String> releaseId,
      Value<String> childId,
      Value<String> reason,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PickupAlertsTableFilterComposer
    extends Composer<_$AppDatabase, $PickupAlertsTable> {
  $$PickupAlertsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get releaseId => $composableBuilder(
    column: $table.releaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PickupAlertsTableOrderingComposer
    extends Composer<_$AppDatabase, $PickupAlertsTable> {
  $$PickupAlertsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get releaseId => $composableBuilder(
    column: $table.releaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get childId => $composableBuilder(
    column: $table.childId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PickupAlertsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PickupAlertsTable> {
  $$PickupAlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get releaseId =>
      $composableBuilder(column: $table.releaseId, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PickupAlertsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PickupAlertsTable,
          PickupAlert,
          $$PickupAlertsTableFilterComposer,
          $$PickupAlertsTableOrderingComposer,
          $$PickupAlertsTableAnnotationComposer,
          $$PickupAlertsTableCreateCompanionBuilder,
          $$PickupAlertsTableUpdateCompanionBuilder,
          (
            PickupAlert,
            BaseReferences<_$AppDatabase, $PickupAlertsTable, PickupAlert>,
          ),
          PickupAlert,
          PrefetchHooks Function()
        > {
  $$PickupAlertsTableTableManager(_$AppDatabase db, $PickupAlertsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PickupAlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PickupAlertsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PickupAlertsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> releaseId = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PickupAlertsCompanion(
                releaseId: releaseId,
                childId: childId,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String releaseId,
                required String childId,
                required String reason,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PickupAlertsCompanion.insert(
                releaseId: releaseId,
                childId: childId,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PickupAlertsTable, PickupAlert>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PickupAlertsTable,
                    PickupAlert
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PickupAlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PickupAlertsTable,
      PickupAlert,
      $$PickupAlertsTableFilterComposer,
      $$PickupAlertsTableOrderingComposer,
      $$PickupAlertsTableAnnotationComposer,
      $$PickupAlertsTableCreateCompanionBuilder,
      $$PickupAlertsTableUpdateCompanionBuilder,
      (
        PickupAlert,
        BaseReferences<_$AppDatabase, $PickupAlertsTable, PickupAlert>,
      ),
      PickupAlert,
      PrefetchHooks Function()
    >;
typedef $$ProfilePicturesTableCreateCompanionBuilder =
    ProfilePicturesCompanion Function({
      required String uid,
      required Uint8List bytes,
      Value<int> rowid,
    });
typedef $$ProfilePicturesTableUpdateCompanionBuilder =
    ProfilePicturesCompanion Function({
      Value<String> uid,
      Value<Uint8List> bytes,
      Value<int> rowid,
    });

class $$ProfilePicturesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilePicturesTable> {
  $$ProfilePicturesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilePicturesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilePicturesTable> {
  $$ProfilePicturesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilePicturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilePicturesTable> {
  $$ProfilePicturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);
}

class $$ProfilePicturesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilePicturesTable,
          CachedPicture,
          $$ProfilePicturesTableFilterComposer,
          $$ProfilePicturesTableOrderingComposer,
          $$ProfilePicturesTableAnnotationComposer,
          $$ProfilePicturesTableCreateCompanionBuilder,
          $$ProfilePicturesTableUpdateCompanionBuilder,
          (
            CachedPicture,
            BaseReferences<_$AppDatabase, $ProfilePicturesTable, CachedPicture>,
          ),
          CachedPicture,
          PrefetchHooks Function()
        > {
  $$ProfilePicturesTableTableManager(
    _$AppDatabase db,
    $ProfilePicturesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilePicturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilePicturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilePicturesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> uid = const Value.absent(),
            Value<Uint8List> bytes = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ProfilePicturesCompanion(uid: uid, bytes: bytes, rowid: rowid),
          createCompanionCallback:
              ({
                required String uid,
                required Uint8List bytes,
                Value<int> rowid = const Value.absent(),
              }) => ProfilePicturesCompanion.insert(
                uid: uid,
                bytes: bytes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilePicturesTable, CachedPicture>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ProfilePicturesTable,
                    CachedPicture
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilePicturesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilePicturesTable,
      CachedPicture,
      $$ProfilePicturesTableFilterComposer,
      $$ProfilePicturesTableOrderingComposer,
      $$ProfilePicturesTableAnnotationComposer,
      $$ProfilePicturesTableCreateCompanionBuilder,
      $$ProfilePicturesTableUpdateCompanionBuilder,
      (
        CachedPicture,
        BaseReferences<_$AppDatabase, $ProfilePicturesTable, CachedPicture>,
      ),
      CachedPicture,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ChildrenTableTableManager get children =>
      $$ChildrenTableTableManager(_db, _db.children);
  $$OutboxItemsTableTableManager get outboxItems =>
      $$OutboxItemsTableTableManager(_db, _db.outboxItems);
  $$UsedCodesTableTableManager get usedCodes =>
      $$UsedCodesTableTableManager(_db, _db.usedCodes);
  $$CancelledCodesTableTableManager get cancelledCodes =>
      $$CancelledCodesTableTableManager(_db, _db.cancelledCodes);
  $$SyncInfoTableTableManager get syncInfo =>
      $$SyncInfoTableTableManager(_db, _db.syncInfo);
  $$PickupAlertsTableTableManager get pickupAlerts =>
      $$PickupAlertsTableTableManager(_db, _db.pickupAlerts);
  $$ProfilePicturesTableTableManager get profilePictures =>
      $$ProfilePicturesTableTableManager(_db, _db.profilePictures);
}
