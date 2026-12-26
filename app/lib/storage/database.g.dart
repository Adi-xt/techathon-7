// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $BatchesTable extends Batches with TableInfo<$BatchesTable, BatchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _protocolIdMeta = const VerificationMeta(
    'protocolId',
  );
  @override
  late final GeneratedColumn<String> protocolId = GeneratedColumn<String>(
    'protocol_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _protocolVersionMeta = const VerificationMeta(
    'protocolVersion',
  );
  @override
  late final GeneratedColumn<int> protocolVersion = GeneratedColumn<int>(
    'protocol_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lockedAtMeta = const VerificationMeta(
    'lockedAt',
  );
  @override
  late final GeneratedColumn<int> lockedAt = GeneratedColumn<int>(
    'locked_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _demoMeta = const VerificationMeta('demo');
  @override
  late final GeneratedColumn<bool> demo = GeneratedColumn<bool>(
    'demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    code,
    protocolId,
    protocolVersion,
    createdAt,
    lockedAt,
    demo,
    deviceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<BatchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('protocol_id')) {
      context.handle(
        _protocolIdMeta,
        protocolId.isAcceptableOrUnknown(data['protocol_id']!, _protocolIdMeta),
      );
    } else if (isInserting) {
      context.missing(_protocolIdMeta);
    }
    if (data.containsKey('protocol_version')) {
      context.handle(
        _protocolVersionMeta,
        protocolVersion.isAcceptableOrUnknown(
          data['protocol_version']!,
          _protocolVersionMeta,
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
    if (data.containsKey('locked_at')) {
      context.handle(
        _lockedAtMeta,
        lockedAt.isAcceptableOrUnknown(data['locked_at']!, _lockedAtMeta),
      );
    }
    if (data.containsKey('demo')) {
      context.handle(
        _demoMeta,
        demo.isAcceptableOrUnknown(data['demo']!, _demoMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BatchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BatchRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      protocolId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}protocol_id'],
      )!,
      protocolVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protocol_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      lockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}locked_at'],
      ),
      demo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}demo'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  $BatchesTable createAlias(String alias) {
    return $BatchesTable(attachedDatabase, alias);
  }
}

class BatchRow extends DataClass implements Insertable<BatchRow> {
  final String id;
  final String name;
  final String code;
  final String protocolId;
  final int protocolVersion;
  final int createdAt;
  final int? lockedAt;
  final bool demo;
  final String deviceId;
  const BatchRow({
    required this.id,
    required this.name,
    required this.code,
    required this.protocolId,
    required this.protocolVersion,
    required this.createdAt,
    this.lockedAt,
    required this.demo,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['code'] = Variable<String>(code);
    map['protocol_id'] = Variable<String>(protocolId);
    map['protocol_version'] = Variable<int>(protocolVersion);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || lockedAt != null) {
      map['locked_at'] = Variable<int>(lockedAt);
    }
    map['demo'] = Variable<bool>(demo);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  BatchesCompanion toCompanion(bool nullToAbsent) {
    return BatchesCompanion(
      id: Value(id),
      name: Value(name),
      code: Value(code),
      protocolId: Value(protocolId),
      protocolVersion: Value(protocolVersion),
      createdAt: Value(createdAt),
      lockedAt: lockedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lockedAt),
      demo: Value(demo),
      deviceId: Value(deviceId),
    );
  }

  factory BatchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BatchRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      code: serializer.fromJson<String>(json['code']),
      protocolId: serializer.fromJson<String>(json['protocolId']),
      protocolVersion: serializer.fromJson<int>(json['protocolVersion']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      lockedAt: serializer.fromJson<int?>(json['lockedAt']),
      demo: serializer.fromJson<bool>(json['demo']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'code': serializer.toJson<String>(code),
      'protocolId': serializer.toJson<String>(protocolId),
      'protocolVersion': serializer.toJson<int>(protocolVersion),
      'createdAt': serializer.toJson<int>(createdAt),
      'lockedAt': serializer.toJson<int?>(lockedAt),
      'demo': serializer.toJson<bool>(demo),
      'deviceId': serializer.toJson<String>(deviceId),
    };
  }

  BatchRow copyWith({
    String? id,
    String? name,
    String? code,
    String? protocolId,
    int? protocolVersion,
    int? createdAt,
    Value<int?> lockedAt = const Value.absent(),
    bool? demo,
    String? deviceId,
  }) => BatchRow(
    id: id ?? this.id,
    name: name ?? this.name,
    code: code ?? this.code,
    protocolId: protocolId ?? this.protocolId,
    protocolVersion: protocolVersion ?? this.protocolVersion,
    createdAt: createdAt ?? this.createdAt,
    lockedAt: lockedAt.present ? lockedAt.value : this.lockedAt,
    demo: demo ?? this.demo,
    deviceId: deviceId ?? this.deviceId,
  );
  BatchRow copyWithCompanion(BatchesCompanion data) {
    return BatchRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      code: data.code.present ? data.code.value : this.code,
      protocolId: data.protocolId.present
          ? data.protocolId.value
          : this.protocolId,
      protocolVersion: data.protocolVersion.present
          ? data.protocolVersion.value
          : this.protocolVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lockedAt: data.lockedAt.present ? data.lockedAt.value : this.lockedAt,
      demo: data.demo.present ? data.demo.value : this.demo,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BatchRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('code: $code, ')
          ..write('protocolId: $protocolId, ')
          ..write('protocolVersion: $protocolVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('lockedAt: $lockedAt, ')
          ..write('demo: $demo, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    code,
    protocolId,
    protocolVersion,
    createdAt,
    lockedAt,
    demo,
    deviceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BatchRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.code == this.code &&
          other.protocolId == this.protocolId &&
          other.protocolVersion == this.protocolVersion &&
          other.createdAt == this.createdAt &&
          other.lockedAt == this.lockedAt &&
          other.demo == this.demo &&
          other.deviceId == this.deviceId);
}

class BatchesCompanion extends UpdateCompanion<BatchRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> code;
  final Value<String> protocolId;
  final Value<int> protocolVersion;
  final Value<int> createdAt;
  final Value<int?> lockedAt;
  final Value<bool> demo;
  final Value<String> deviceId;
  final Value<int> rowid;
  const BatchesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.code = const Value.absent(),
    this.protocolId = const Value.absent(),
    this.protocolVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lockedAt = const Value.absent(),
    this.demo = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BatchesCompanion.insert({
    required String id,
    required String name,
    required String code,
    required String protocolId,
    this.protocolVersion = const Value.absent(),
    required int createdAt,
    this.lockedAt = const Value.absent(),
    this.demo = const Value.absent(),
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       code = Value(code),
       protocolId = Value(protocolId),
       createdAt = Value(createdAt),
       deviceId = Value(deviceId);
  static Insertable<BatchRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? code,
    Expression<String>? protocolId,
    Expression<int>? protocolVersion,
    Expression<int>? createdAt,
    Expression<int>? lockedAt,
    Expression<bool>? demo,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (code != null) 'code': code,
      if (protocolId != null) 'protocol_id': protocolId,
      if (protocolVersion != null) 'protocol_version': protocolVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (lockedAt != null) 'locked_at': lockedAt,
      if (demo != null) 'demo': demo,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? code,
    Value<String>? protocolId,
    Value<int>? protocolVersion,
    Value<int>? createdAt,
    Value<int?>? lockedAt,
    Value<bool>? demo,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return BatchesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      protocolId: protocolId ?? this.protocolId,
      protocolVersion: protocolVersion ?? this.protocolVersion,
      createdAt: createdAt ?? this.createdAt,
      lockedAt: lockedAt ?? this.lockedAt,
      demo: demo ?? this.demo,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (protocolId.present) {
      map['protocol_id'] = Variable<String>(protocolId.value);
    }
    if (protocolVersion.present) {
      map['protocol_version'] = Variable<int>(protocolVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (lockedAt.present) {
      map['locked_at'] = Variable<int>(lockedAt.value);
    }
    if (demo.present) {
      map['demo'] = Variable<bool>(demo.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BatchesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('code: $code, ')
          ..write('protocolId: $protocolId, ')
          ..write('protocolVersion: $protocolVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('lockedAt: $lockedAt, ')
          ..write('demo: $demo, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SamplesTable extends Samples with TableInfo<$SamplesTable, Sample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES batches (id)',
    ),
  );
  static const VerificationMeta _sourceLabelMeta = const VerificationMeta(
    'sourceLabel',
  );
  @override
  late final GeneratedColumn<String> sourceLabel = GeneratedColumn<String>(
    'source_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bottleCodeMeta = const VerificationMeta(
    'bottleCode',
  );
  @override
  late final GeneratedColumn<String> bottleCode = GeneratedColumn<String>(
    'bottle_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelCodeMeta = const VerificationMeta(
    'labelCode',
  );
  @override
  late final GeneratedColumn<String> labelCode = GeneratedColumn<String>(
    'label_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<int> closedAt = GeneratedColumn<int>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    batchId,
    sourceLabel,
    bottleCode,
    labelCode,
    position,
    closedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_batchIdMeta);
    }
    if (data.containsKey('source_label')) {
      context.handle(
        _sourceLabelMeta,
        sourceLabel.isAcceptableOrUnknown(
          data['source_label']!,
          _sourceLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceLabelMeta);
    }
    if (data.containsKey('bottle_code')) {
      context.handle(
        _bottleCodeMeta,
        bottleCode.isAcceptableOrUnknown(data['bottle_code']!, _bottleCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_bottleCodeMeta);
    }
    if (data.containsKey('label_code')) {
      context.handle(
        _labelCodeMeta,
        labelCode.isAcceptableOrUnknown(data['label_code']!, _labelCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_labelCodeMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {batchId, bottleCode},
    {batchId, labelCode},
  ];
  @override
  Sample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sample(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      )!,
      sourceLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_label'],
      )!,
      bottleCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bottle_code'],
      )!,
      labelCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_code'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closed_at'],
      ),
    );
  }

  @override
  $SamplesTable createAlias(String alias) {
    return $SamplesTable(attachedDatabase, alias);
  }
}

class Sample extends DataClass implements Insertable<Sample> {
  final String id;
  final String batchId;
  final String sourceLabel;
  final String bottleCode;
  final String labelCode;
  final int position;
  final int? closedAt;
  const Sample({
    required this.id,
    required this.batchId,
    required this.sourceLabel,
    required this.bottleCode,
    required this.labelCode,
    required this.position,
    this.closedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['batch_id'] = Variable<String>(batchId);
    map['source_label'] = Variable<String>(sourceLabel);
    map['bottle_code'] = Variable<String>(bottleCode);
    map['label_code'] = Variable<String>(labelCode);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<int>(closedAt);
    }
    return map;
  }

  SamplesCompanion toCompanion(bool nullToAbsent) {
    return SamplesCompanion(
      id: Value(id),
      batchId: Value(batchId),
      sourceLabel: Value(sourceLabel),
      bottleCode: Value(bottleCode),
      labelCode: Value(labelCode),
      position: Value(position),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
    );
  }

  factory Sample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sample(
      id: serializer.fromJson<String>(json['id']),
      batchId: serializer.fromJson<String>(json['batchId']),
      sourceLabel: serializer.fromJson<String>(json['sourceLabel']),
      bottleCode: serializer.fromJson<String>(json['bottleCode']),
      labelCode: serializer.fromJson<String>(json['labelCode']),
      position: serializer.fromJson<int>(json['position']),
      closedAt: serializer.fromJson<int?>(json['closedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'batchId': serializer.toJson<String>(batchId),
      'sourceLabel': serializer.toJson<String>(sourceLabel),
      'bottleCode': serializer.toJson<String>(bottleCode),
      'labelCode': serializer.toJson<String>(labelCode),
      'position': serializer.toJson<int>(position),
      'closedAt': serializer.toJson<int?>(closedAt),
    };
  }

  Sample copyWith({
    String? id,
    String? batchId,
    String? sourceLabel,
    String? bottleCode,
    String? labelCode,
    int? position,
    Value<int?> closedAt = const Value.absent(),
  }) => Sample(
    id: id ?? this.id,
    batchId: batchId ?? this.batchId,
    sourceLabel: sourceLabel ?? this.sourceLabel,
    bottleCode: bottleCode ?? this.bottleCode,
    labelCode: labelCode ?? this.labelCode,
    position: position ?? this.position,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
  );
  Sample copyWithCompanion(SamplesCompanion data) {
    return Sample(
      id: data.id.present ? data.id.value : this.id,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      sourceLabel: data.sourceLabel.present
          ? data.sourceLabel.value
          : this.sourceLabel,
      bottleCode: data.bottleCode.present
          ? data.bottleCode.value
          : this.bottleCode,
      labelCode: data.labelCode.present ? data.labelCode.value : this.labelCode,
      position: data.position.present ? data.position.value : this.position,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sample(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('sourceLabel: $sourceLabel, ')
          ..write('bottleCode: $bottleCode, ')
          ..write('labelCode: $labelCode, ')
          ..write('position: $position, ')
          ..write('closedAt: $closedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    batchId,
    sourceLabel,
    bottleCode,
    labelCode,
    position,
    closedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sample &&
          other.id == this.id &&
          other.batchId == this.batchId &&
          other.sourceLabel == this.sourceLabel &&
          other.bottleCode == this.bottleCode &&
          other.labelCode == this.labelCode &&
          other.position == this.position &&
          other.closedAt == this.closedAt);
}

class SamplesCompanion extends UpdateCompanion<Sample> {
  final Value<String> id;
  final Value<String> batchId;
  final Value<String> sourceLabel;
  final Value<String> bottleCode;
  final Value<String> labelCode;
  final Value<int> position;
  final Value<int?> closedAt;
  final Value<int> rowid;
  const SamplesCompanion({
    this.id = const Value.absent(),
    this.batchId = const Value.absent(),
    this.sourceLabel = const Value.absent(),
    this.bottleCode = const Value.absent(),
    this.labelCode = const Value.absent(),
    this.position = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SamplesCompanion.insert({
    required String id,
    required String batchId,
    required String sourceLabel,
    required String bottleCode,
    required String labelCode,
    required int position,
    this.closedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       batchId = Value(batchId),
       sourceLabel = Value(sourceLabel),
       bottleCode = Value(bottleCode),
       labelCode = Value(labelCode),
       position = Value(position);
  static Insertable<Sample> custom({
    Expression<String>? id,
    Expression<String>? batchId,
    Expression<String>? sourceLabel,
    Expression<String>? bottleCode,
    Expression<String>? labelCode,
    Expression<int>? position,
    Expression<int>? closedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (batchId != null) 'batch_id': batchId,
      if (sourceLabel != null) 'source_label': sourceLabel,
      if (bottleCode != null) 'bottle_code': bottleCode,
      if (labelCode != null) 'label_code': labelCode,
      if (position != null) 'position': position,
      if (closedAt != null) 'closed_at': closedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SamplesCompanion copyWith({
    Value<String>? id,
    Value<String>? batchId,
    Value<String>? sourceLabel,
    Value<String>? bottleCode,
    Value<String>? labelCode,
    Value<int>? position,
    Value<int?>? closedAt,
    Value<int>? rowid,
  }) {
    return SamplesCompanion(
      id: id ?? this.id,
      batchId: batchId ?? this.batchId,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      bottleCode: bottleCode ?? this.bottleCode,
      labelCode: labelCode ?? this.labelCode,
      position: position ?? this.position,
      closedAt: closedAt ?? this.closedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (sourceLabel.present) {
      map['source_label'] = Variable<String>(sourceLabel.value);
    }
    if (bottleCode.present) {
      map['bottle_code'] = Variable<String>(bottleCode.value);
    }
    if (labelCode.present) {
      map['label_code'] = Variable<String>(labelCode.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<int>(closedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SamplesCompanion(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('sourceLabel: $sourceLabel, ')
          ..write('bottleCode: $bottleCode, ')
          ..write('labelCode: $labelCode, ')
          ..write('position: $position, ')
          ..write('closedAt: $closedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CapturesTable extends Captures with TableInfo<$CapturesTable, Capture> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CapturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sampleIdMeta = const VerificationMeta(
    'sampleId',
  );
  @override
  late final GeneratedColumn<String> sampleId = GeneratedColumn<String>(
    'sample_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES samples (id)',
    ),
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  @override
  late final GeneratedColumn<String> phase = GeneratedColumn<String>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoSha256Meta = const VerificationMeta(
    'photoSha256',
  );
  @override
  late final GeneratedColumn<String> photoSha256 = GeneratedColumn<String>(
    'photo_sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sharpnessMeta = const VerificationMeta(
    'sharpness',
  );
  @override
  late final GeneratedColumn<double> sharpness = GeneratedColumn<double>(
    'sharpness',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gateClassMeta = const VerificationMeta(
    'gateClass',
  );
  @override
  late final GeneratedColumn<String> gateClass = GeneratedColumn<String>(
    'gate_class',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gateConfidenceMeta = const VerificationMeta(
    'gateConfidence',
  );
  @override
  late final GeneratedColumn<double> gateConfidence = GeneratedColumn<double>(
    'gate_confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gateReasonMeta = const VerificationMeta(
    'gateReason',
  );
  @override
  late final GeneratedColumn<String> gateReason = GeneratedColumn<String>(
    'gate_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<int> takenAt = GeneratedColumn<int>(
    'taken_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supersededByMeta = const VerificationMeta(
    'supersededBy',
  );
  @override
  late final GeneratedColumn<String> supersededBy = GeneratedColumn<String>(
    'superseded_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sampleId,
    phase,
    photoPath,
    photoSha256,
    width,
    height,
    sharpness,
    gateClass,
    gateConfidence,
    gateReason,
    takenAt,
    supersededBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'captures';
  @override
  VerificationContext validateIntegrity(
    Insertable<Capture> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sample_id')) {
      context.handle(
        _sampleIdMeta,
        sampleId.isAcceptableOrUnknown(data['sample_id']!, _sampleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sampleIdMeta);
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    } else if (isInserting) {
      context.missing(_phaseMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_photoPathMeta);
    }
    if (data.containsKey('photo_sha256')) {
      context.handle(
        _photoSha256Meta,
        photoSha256.isAcceptableOrUnknown(
          data['photo_sha256']!,
          _photoSha256Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_photoSha256Meta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('sharpness')) {
      context.handle(
        _sharpnessMeta,
        sharpness.isAcceptableOrUnknown(data['sharpness']!, _sharpnessMeta),
      );
    } else if (isInserting) {
      context.missing(_sharpnessMeta);
    }
    if (data.containsKey('gate_class')) {
      context.handle(
        _gateClassMeta,
        gateClass.isAcceptableOrUnknown(data['gate_class']!, _gateClassMeta),
      );
    } else if (isInserting) {
      context.missing(_gateClassMeta);
    }
    if (data.containsKey('gate_confidence')) {
      context.handle(
        _gateConfidenceMeta,
        gateConfidence.isAcceptableOrUnknown(
          data['gate_confidence']!,
          _gateConfidenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gateConfidenceMeta);
    }
    if (data.containsKey('gate_reason')) {
      context.handle(
        _gateReasonMeta,
        gateReason.isAcceptableOrUnknown(data['gate_reason']!, _gateReasonMeta),
      );
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    if (data.containsKey('superseded_by')) {
      context.handle(
        _supersededByMeta,
        supersededBy.isAcceptableOrUnknown(
          data['superseded_by']!,
          _supersededByMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Capture map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Capture(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sampleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sample_id'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      )!,
      photoSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_sha256'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      sharpness: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sharpness'],
      )!,
      gateClass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gate_class'],
      )!,
      gateConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gate_confidence'],
      )!,
      gateReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gate_reason'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}taken_at'],
      )!,
      supersededBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}superseded_by'],
      ),
    );
  }

  @override
  $CapturesTable createAlias(String alias) {
    return $CapturesTable(attachedDatabase, alias);
  }
}

class Capture extends DataClass implements Insertable<Capture> {
  final String id;
  final String sampleId;
  final String phase;
  final String photoPath;
  final String photoSha256;
  final int width;
  final int height;
  final double sharpness;
  final String gateClass;
  final double gateConfidence;
  final String gateReason;
  final int takenAt;
  final String? supersededBy;
  const Capture({
    required this.id,
    required this.sampleId,
    required this.phase,
    required this.photoPath,
    required this.photoSha256,
    required this.width,
    required this.height,
    required this.sharpness,
    required this.gateClass,
    required this.gateConfidence,
    required this.gateReason,
    required this.takenAt,
    this.supersededBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sample_id'] = Variable<String>(sampleId);
    map['phase'] = Variable<String>(phase);
    map['photo_path'] = Variable<String>(photoPath);
    map['photo_sha256'] = Variable<String>(photoSha256);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['sharpness'] = Variable<double>(sharpness);
    map['gate_class'] = Variable<String>(gateClass);
    map['gate_confidence'] = Variable<double>(gateConfidence);
    map['gate_reason'] = Variable<String>(gateReason);
    map['taken_at'] = Variable<int>(takenAt);
    if (!nullToAbsent || supersededBy != null) {
      map['superseded_by'] = Variable<String>(supersededBy);
    }
    return map;
  }

  CapturesCompanion toCompanion(bool nullToAbsent) {
    return CapturesCompanion(
      id: Value(id),
      sampleId: Value(sampleId),
      phase: Value(phase),
      photoPath: Value(photoPath),
      photoSha256: Value(photoSha256),
      width: Value(width),
      height: Value(height),
      sharpness: Value(sharpness),
      gateClass: Value(gateClass),
      gateConfidence: Value(gateConfidence),
      gateReason: Value(gateReason),
      takenAt: Value(takenAt),
      supersededBy: supersededBy == null && nullToAbsent
          ? const Value.absent()
          : Value(supersededBy),
    );
  }

  factory Capture.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Capture(
      id: serializer.fromJson<String>(json['id']),
      sampleId: serializer.fromJson<String>(json['sampleId']),
      phase: serializer.fromJson<String>(json['phase']),
      photoPath: serializer.fromJson<String>(json['photoPath']),
      photoSha256: serializer.fromJson<String>(json['photoSha256']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      sharpness: serializer.fromJson<double>(json['sharpness']),
      gateClass: serializer.fromJson<String>(json['gateClass']),
      gateConfidence: serializer.fromJson<double>(json['gateConfidence']),
      gateReason: serializer.fromJson<String>(json['gateReason']),
      takenAt: serializer.fromJson<int>(json['takenAt']),
      supersededBy: serializer.fromJson<String?>(json['supersededBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sampleId': serializer.toJson<String>(sampleId),
      'phase': serializer.toJson<String>(phase),
      'photoPath': serializer.toJson<String>(photoPath),
      'photoSha256': serializer.toJson<String>(photoSha256),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'sharpness': serializer.toJson<double>(sharpness),
      'gateClass': serializer.toJson<String>(gateClass),
      'gateConfidence': serializer.toJson<double>(gateConfidence),
      'gateReason': serializer.toJson<String>(gateReason),
      'takenAt': serializer.toJson<int>(takenAt),
      'supersededBy': serializer.toJson<String?>(supersededBy),
    };
  }

  Capture copyWith({
    String? id,
    String? sampleId,
    String? phase,
    String? photoPath,
    String? photoSha256,
    int? width,
    int? height,
    double? sharpness,
    String? gateClass,
    double? gateConfidence,
    String? gateReason,
    int? takenAt,
    Value<String?> supersededBy = const Value.absent(),
  }) => Capture(
    id: id ?? this.id,
    sampleId: sampleId ?? this.sampleId,
    phase: phase ?? this.phase,
    photoPath: photoPath ?? this.photoPath,
    photoSha256: photoSha256 ?? this.photoSha256,
    width: width ?? this.width,
    height: height ?? this.height,
    sharpness: sharpness ?? this.sharpness,
    gateClass: gateClass ?? this.gateClass,
    gateConfidence: gateConfidence ?? this.gateConfidence,
    gateReason: gateReason ?? this.gateReason,
    takenAt: takenAt ?? this.takenAt,
    supersededBy: supersededBy.present ? supersededBy.value : this.supersededBy,
  );
  Capture copyWithCompanion(CapturesCompanion data) {
    return Capture(
      id: data.id.present ? data.id.value : this.id,
      sampleId: data.sampleId.present ? data.sampleId.value : this.sampleId,
      phase: data.phase.present ? data.phase.value : this.phase,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      photoSha256: data.photoSha256.present
          ? data.photoSha256.value
          : this.photoSha256,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      sharpness: data.sharpness.present ? data.sharpness.value : this.sharpness,
      gateClass: data.gateClass.present ? data.gateClass.value : this.gateClass,
      gateConfidence: data.gateConfidence.present
          ? data.gateConfidence.value
          : this.gateConfidence,
      gateReason: data.gateReason.present
          ? data.gateReason.value
          : this.gateReason,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      supersededBy: data.supersededBy.present
          ? data.supersededBy.value
          : this.supersededBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Capture(')
          ..write('id: $id, ')
          ..write('sampleId: $sampleId, ')
          ..write('phase: $phase, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoSha256: $photoSha256, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sharpness: $sharpness, ')
          ..write('gateClass: $gateClass, ')
          ..write('gateConfidence: $gateConfidence, ')
          ..write('gateReason: $gateReason, ')
          ..write('takenAt: $takenAt, ')
          ..write('supersededBy: $supersededBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sampleId,
    phase,
    photoPath,
    photoSha256,
    width,
    height,
    sharpness,
    gateClass,
    gateConfidence,
    gateReason,
    takenAt,
    supersededBy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Capture &&
          other.id == this.id &&
          other.sampleId == this.sampleId &&
          other.phase == this.phase &&
          other.photoPath == this.photoPath &&
          other.photoSha256 == this.photoSha256 &&
          other.width == this.width &&
          other.height == this.height &&
          other.sharpness == this.sharpness &&
          other.gateClass == this.gateClass &&
          other.gateConfidence == this.gateConfidence &&
          other.gateReason == this.gateReason &&
          other.takenAt == this.takenAt &&
          other.supersededBy == this.supersededBy);
}

class CapturesCompanion extends UpdateCompanion<Capture> {
  final Value<String> id;
  final Value<String> sampleId;
  final Value<String> phase;
  final Value<String> photoPath;
  final Value<String> photoSha256;
  final Value<int> width;
  final Value<int> height;
  final Value<double> sharpness;
  final Value<String> gateClass;
  final Value<double> gateConfidence;
  final Value<String> gateReason;
  final Value<int> takenAt;
  final Value<String?> supersededBy;
  final Value<int> rowid;
  const CapturesCompanion({
    this.id = const Value.absent(),
    this.sampleId = const Value.absent(),
    this.phase = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.photoSha256 = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.sharpness = const Value.absent(),
    this.gateClass = const Value.absent(),
    this.gateConfidence = const Value.absent(),
    this.gateReason = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.supersededBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CapturesCompanion.insert({
    required String id,
    required String sampleId,
    required String phase,
    required String photoPath,
    required String photoSha256,
    required int width,
    required int height,
    required double sharpness,
    required String gateClass,
    required double gateConfidence,
    this.gateReason = const Value.absent(),
    required int takenAt,
    this.supersededBy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sampleId = Value(sampleId),
       phase = Value(phase),
       photoPath = Value(photoPath),
       photoSha256 = Value(photoSha256),
       width = Value(width),
       height = Value(height),
       sharpness = Value(sharpness),
       gateClass = Value(gateClass),
       gateConfidence = Value(gateConfidence),
       takenAt = Value(takenAt);
  static Insertable<Capture> custom({
    Expression<String>? id,
    Expression<String>? sampleId,
    Expression<String>? phase,
    Expression<String>? photoPath,
    Expression<String>? photoSha256,
    Expression<int>? width,
    Expression<int>? height,
    Expression<double>? sharpness,
    Expression<String>? gateClass,
    Expression<double>? gateConfidence,
    Expression<String>? gateReason,
    Expression<int>? takenAt,
    Expression<String>? supersededBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sampleId != null) 'sample_id': sampleId,
      if (phase != null) 'phase': phase,
      if (photoPath != null) 'photo_path': photoPath,
      if (photoSha256 != null) 'photo_sha256': photoSha256,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (sharpness != null) 'sharpness': sharpness,
      if (gateClass != null) 'gate_class': gateClass,
      if (gateConfidence != null) 'gate_confidence': gateConfidence,
      if (gateReason != null) 'gate_reason': gateReason,
      if (takenAt != null) 'taken_at': takenAt,
      if (supersededBy != null) 'superseded_by': supersededBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CapturesCompanion copyWith({
    Value<String>? id,
    Value<String>? sampleId,
    Value<String>? phase,
    Value<String>? photoPath,
    Value<String>? photoSha256,
    Value<int>? width,
    Value<int>? height,
    Value<double>? sharpness,
    Value<String>? gateClass,
    Value<double>? gateConfidence,
    Value<String>? gateReason,
    Value<int>? takenAt,
    Value<String?>? supersededBy,
    Value<int>? rowid,
  }) {
    return CapturesCompanion(
      id: id ?? this.id,
      sampleId: sampleId ?? this.sampleId,
      phase: phase ?? this.phase,
      photoPath: photoPath ?? this.photoPath,
      photoSha256: photoSha256 ?? this.photoSha256,
      width: width ?? this.width,
      height: height ?? this.height,
      sharpness: sharpness ?? this.sharpness,
      gateClass: gateClass ?? this.gateClass,
      gateConfidence: gateConfidence ?? this.gateConfidence,
      gateReason: gateReason ?? this.gateReason,
      takenAt: takenAt ?? this.takenAt,
      supersededBy: supersededBy ?? this.supersededBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sampleId.present) {
      map['sample_id'] = Variable<String>(sampleId.value);
    }
    if (phase.present) {
      map['phase'] = Variable<String>(phase.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (photoSha256.present) {
      map['photo_sha256'] = Variable<String>(photoSha256.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (sharpness.present) {
      map['sharpness'] = Variable<double>(sharpness.value);
    }
    if (gateClass.present) {
      map['gate_class'] = Variable<String>(gateClass.value);
    }
    if (gateConfidence.present) {
      map['gate_confidence'] = Variable<double>(gateConfidence.value);
    }
    if (gateReason.present) {
      map['gate_reason'] = Variable<String>(gateReason.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<int>(takenAt.value);
    }
    if (supersededBy.present) {
      map['superseded_by'] = Variable<String>(supersededBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CapturesCompanion(')
          ..write('id: $id, ')
          ..write('sampleId: $sampleId, ')
          ..write('phase: $phase, ')
          ..write('photoPath: $photoPath, ')
          ..write('photoSha256: $photoSha256, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sharpness: $sharpness, ')
          ..write('gateClass: $gateClass, ')
          ..write('gateConfidence: $gateConfidence, ')
          ..write('gateReason: $gateReason, ')
          ..write('takenAt: $takenAt, ')
          ..write('supersededBy: $supersededBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingsTable extends Readings with TableInfo<$ReadingsTable, Reading> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _captureIdMeta = const VerificationMeta(
    'captureId',
  );
  @override
  late final GeneratedColumn<String> captureId = GeneratedColumn<String>(
    'capture_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES captures (id)',
    ),
  );
  static const VerificationMeta _engineMeta = const VerificationMeta('engine');
  @override
  late final GeneratedColumn<String> engine = GeneratedColumn<String>(
    'engine',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineVersionMeta = const VerificationMeta(
    'engineVersion',
  );
  @override
  late final GeneratedColumn<String> engineVersion = GeneratedColumn<String>(
    'engine_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bottleCodeMeta = const VerificationMeta(
    'bottleCode',
  );
  @override
  late final GeneratedColumn<String> bottleCode = GeneratedColumn<String>(
    'bottle_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelCodeMeta = const VerificationMeta(
    'labelCode',
  );
  @override
  late final GeneratedColumn<String> labelCode = GeneratedColumn<String>(
    'label_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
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
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    captureId,
    engine,
    engineVersion,
    rawText,
    bottleCode,
    labelCode,
    confidence,
    durationMs,
    error,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'readings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reading> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('capture_id')) {
      context.handle(
        _captureIdMeta,
        captureId.isAcceptableOrUnknown(data['capture_id']!, _captureIdMeta),
      );
    } else if (isInserting) {
      context.missing(_captureIdMeta);
    }
    if (data.containsKey('engine')) {
      context.handle(
        _engineMeta,
        engine.isAcceptableOrUnknown(data['engine']!, _engineMeta),
      );
    } else if (isInserting) {
      context.missing(_engineMeta);
    }
    if (data.containsKey('engine_version')) {
      context.handle(
        _engineVersionMeta,
        engineVersion.isAcceptableOrUnknown(
          data['engine_version']!,
          _engineVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_engineVersionMeta);
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    } else if (isInserting) {
      context.missing(_rawTextMeta);
    }
    if (data.containsKey('bottle_code')) {
      context.handle(
        _bottleCodeMeta,
        bottleCode.isAcceptableOrUnknown(data['bottle_code']!, _bottleCodeMeta),
      );
    }
    if (data.containsKey('label_code')) {
      context.handle(
        _labelCodeMeta,
        labelCode.isAcceptableOrUnknown(data['label_code']!, _labelCodeMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reading map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reading(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      captureId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}capture_id'],
      )!,
      engine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine'],
      )!,
      engineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine_version'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      )!,
      bottleCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bottle_code'],
      ),
      labelCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_code'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
    );
  }

  @override
  $ReadingsTable createAlias(String alias) {
    return $ReadingsTable(attachedDatabase, alias);
  }
}

class Reading extends DataClass implements Insertable<Reading> {
  final String id;
  final String captureId;
  final String engine;
  final String engineVersion;
  final String rawText;
  final String? bottleCode;
  final String? labelCode;
  final double confidence;
  final int durationMs;
  final String? error;
  const Reading({
    required this.id,
    required this.captureId,
    required this.engine,
    required this.engineVersion,
    required this.rawText,
    this.bottleCode,
    this.labelCode,
    required this.confidence,
    required this.durationMs,
    this.error,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['capture_id'] = Variable<String>(captureId);
    map['engine'] = Variable<String>(engine);
    map['engine_version'] = Variable<String>(engineVersion);
    map['raw_text'] = Variable<String>(rawText);
    if (!nullToAbsent || bottleCode != null) {
      map['bottle_code'] = Variable<String>(bottleCode);
    }
    if (!nullToAbsent || labelCode != null) {
      map['label_code'] = Variable<String>(labelCode);
    }
    map['confidence'] = Variable<double>(confidence);
    map['duration_ms'] = Variable<int>(durationMs);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    return map;
  }

  ReadingsCompanion toCompanion(bool nullToAbsent) {
    return ReadingsCompanion(
      id: Value(id),
      captureId: Value(captureId),
      engine: Value(engine),
      engineVersion: Value(engineVersion),
      rawText: Value(rawText),
      bottleCode: bottleCode == null && nullToAbsent
          ? const Value.absent()
          : Value(bottleCode),
      labelCode: labelCode == null && nullToAbsent
          ? const Value.absent()
          : Value(labelCode),
      confidence: Value(confidence),
      durationMs: Value(durationMs),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
    );
  }

  factory Reading.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reading(
      id: serializer.fromJson<String>(json['id']),
      captureId: serializer.fromJson<String>(json['captureId']),
      engine: serializer.fromJson<String>(json['engine']),
      engineVersion: serializer.fromJson<String>(json['engineVersion']),
      rawText: serializer.fromJson<String>(json['rawText']),
      bottleCode: serializer.fromJson<String?>(json['bottleCode']),
      labelCode: serializer.fromJson<String?>(json['labelCode']),
      confidence: serializer.fromJson<double>(json['confidence']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      error: serializer.fromJson<String?>(json['error']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'captureId': serializer.toJson<String>(captureId),
      'engine': serializer.toJson<String>(engine),
      'engineVersion': serializer.toJson<String>(engineVersion),
      'rawText': serializer.toJson<String>(rawText),
      'bottleCode': serializer.toJson<String?>(bottleCode),
      'labelCode': serializer.toJson<String?>(labelCode),
      'confidence': serializer.toJson<double>(confidence),
      'durationMs': serializer.toJson<int>(durationMs),
      'error': serializer.toJson<String?>(error),
    };
  }

  Reading copyWith({
    String? id,
    String? captureId,
    String? engine,
    String? engineVersion,
    String? rawText,
    Value<String?> bottleCode = const Value.absent(),
    Value<String?> labelCode = const Value.absent(),
    double? confidence,
    int? durationMs,
    Value<String?> error = const Value.absent(),
  }) => Reading(
    id: id ?? this.id,
    captureId: captureId ?? this.captureId,
    engine: engine ?? this.engine,
    engineVersion: engineVersion ?? this.engineVersion,
    rawText: rawText ?? this.rawText,
    bottleCode: bottleCode.present ? bottleCode.value : this.bottleCode,
    labelCode: labelCode.present ? labelCode.value : this.labelCode,
    confidence: confidence ?? this.confidence,
    durationMs: durationMs ?? this.durationMs,
    error: error.present ? error.value : this.error,
  );
  Reading copyWithCompanion(ReadingsCompanion data) {
    return Reading(
      id: data.id.present ? data.id.value : this.id,
      captureId: data.captureId.present ? data.captureId.value : this.captureId,
      engine: data.engine.present ? data.engine.value : this.engine,
      engineVersion: data.engineVersion.present
          ? data.engineVersion.value
          : this.engineVersion,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      bottleCode: data.bottleCode.present
          ? data.bottleCode.value
          : this.bottleCode,
      labelCode: data.labelCode.present ? data.labelCode.value : this.labelCode,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      error: data.error.present ? data.error.value : this.error,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reading(')
          ..write('id: $id, ')
          ..write('captureId: $captureId, ')
          ..write('engine: $engine, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('rawText: $rawText, ')
          ..write('bottleCode: $bottleCode, ')
          ..write('labelCode: $labelCode, ')
          ..write('confidence: $confidence, ')
          ..write('durationMs: $durationMs, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    captureId,
    engine,
    engineVersion,
    rawText,
    bottleCode,
    labelCode,
    confidence,
    durationMs,
    error,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reading &&
          other.id == this.id &&
          other.captureId == this.captureId &&
          other.engine == this.engine &&
          other.engineVersion == this.engineVersion &&
          other.rawText == this.rawText &&
          other.bottleCode == this.bottleCode &&
          other.labelCode == this.labelCode &&
          other.confidence == this.confidence &&
          other.durationMs == this.durationMs &&
          other.error == this.error);
}

class ReadingsCompanion extends UpdateCompanion<Reading> {
  final Value<String> id;
  final Value<String> captureId;
  final Value<String> engine;
  final Value<String> engineVersion;
  final Value<String> rawText;
  final Value<String?> bottleCode;
  final Value<String?> labelCode;
  final Value<double> confidence;
  final Value<int> durationMs;
  final Value<String?> error;
  final Value<int> rowid;
  const ReadingsCompanion({
    this.id = const Value.absent(),
    this.captureId = const Value.absent(),
    this.engine = const Value.absent(),
    this.engineVersion = const Value.absent(),
    this.rawText = const Value.absent(),
    this.bottleCode = const Value.absent(),
    this.labelCode = const Value.absent(),
    this.confidence = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingsCompanion.insert({
    required String id,
    required String captureId,
    required String engine,
    required String engineVersion,
    required String rawText,
    this.bottleCode = const Value.absent(),
    this.labelCode = const Value.absent(),
    required double confidence,
    required int durationMs,
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       captureId = Value(captureId),
       engine = Value(engine),
       engineVersion = Value(engineVersion),
       rawText = Value(rawText),
       confidence = Value(confidence),
       durationMs = Value(durationMs);
  static Insertable<Reading> custom({
    Expression<String>? id,
    Expression<String>? captureId,
    Expression<String>? engine,
    Expression<String>? engineVersion,
    Expression<String>? rawText,
    Expression<String>? bottleCode,
    Expression<String>? labelCode,
    Expression<double>? confidence,
    Expression<int>? durationMs,
    Expression<String>? error,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (captureId != null) 'capture_id': captureId,
      if (engine != null) 'engine': engine,
      if (engineVersion != null) 'engine_version': engineVersion,
      if (rawText != null) 'raw_text': rawText,
      if (bottleCode != null) 'bottle_code': bottleCode,
      if (labelCode != null) 'label_code': labelCode,
      if (confidence != null) 'confidence': confidence,
      if (durationMs != null) 'duration_ms': durationMs,
      if (error != null) 'error': error,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingsCompanion copyWith({
    Value<String>? id,
    Value<String>? captureId,
    Value<String>? engine,
    Value<String>? engineVersion,
    Value<String>? rawText,
    Value<String?>? bottleCode,
    Value<String?>? labelCode,
    Value<double>? confidence,
    Value<int>? durationMs,
    Value<String?>? error,
    Value<int>? rowid,
  }) {
    return ReadingsCompanion(
      id: id ?? this.id,
      captureId: captureId ?? this.captureId,
      engine: engine ?? this.engine,
      engineVersion: engineVersion ?? this.engineVersion,
      rawText: rawText ?? this.rawText,
      bottleCode: bottleCode ?? this.bottleCode,
      labelCode: labelCode ?? this.labelCode,
      confidence: confidence ?? this.confidence,
      durationMs: durationMs ?? this.durationMs,
      error: error ?? this.error,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (captureId.present) {
      map['capture_id'] = Variable<String>(captureId.value);
    }
    if (engine.present) {
      map['engine'] = Variable<String>(engine.value);
    }
    if (engineVersion.present) {
      map['engine_version'] = Variable<String>(engineVersion.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (bottleCode.present) {
      map['bottle_code'] = Variable<String>(bottleCode.value);
    }
    if (labelCode.present) {
      map['label_code'] = Variable<String>(labelCode.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingsCompanion(')
          ..write('id: $id, ')
          ..write('captureId: $captureId, ')
          ..write('engine: $engine, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('rawText: $rawText, ')
          ..write('bottleCode: $bottleCode, ')
          ..write('labelCode: $labelCode, ')
          ..write('confidence: $confidence, ')
          ..write('durationMs: $durationMs, ')
          ..write('error: $error, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChecksTable extends Checks with TableInfo<$ChecksTable, Check> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sampleIdMeta = const VerificationMeta(
    'sampleId',
  );
  @override
  late final GeneratedColumn<String> sampleId = GeneratedColumn<String>(
    'sample_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES samples (id)',
    ),
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  @override
  late final GeneratedColumn<String> phase = GeneratedColumn<String>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedBottleMeta = const VerificationMeta(
    'expectedBottle',
  );
  @override
  late final GeneratedColumn<String> expectedBottle = GeneratedColumn<String>(
    'expected_bottle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedLabelMeta = const VerificationMeta(
    'expectedLabel',
  );
  @override
  late final GeneratedColumn<String> expectedLabel = GeneratedColumn<String>(
    'expected_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seenBottleMeta = const VerificationMeta(
    'seenBottle',
  );
  @override
  late final GeneratedColumn<String> seenBottle = GeneratedColumn<String>(
    'seen_bottle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seenLabelMeta = const VerificationMeta(
    'seenLabel',
  );
  @override
  late final GeneratedColumn<String> seenLabel = GeneratedColumn<String>(
    'seen_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingIdMeta = const VerificationMeta(
    'readingId',
  );
  @override
  late final GeneratedColumn<String> readingId = GeneratedColumn<String>(
    'reading_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES readings (id)',
    ),
  );
  static const VerificationMeta _captureIdMeta = const VerificationMeta(
    'captureId',
  );
  @override
  late final GeneratedColumn<String> captureId = GeneratedColumn<String>(
    'capture_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES captures (id)',
    ),
  );
  static const VerificationMeta _ruleVersionMeta = const VerificationMeta(
    'ruleVersion',
  );
  @override
  late final GeneratedColumn<String> ruleVersion = GeneratedColumn<String>(
    'rule_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supersededByMeta = const VerificationMeta(
    'supersededBy',
  );
  @override
  late final GeneratedColumn<String> supersededBy = GeneratedColumn<String>(
    'superseded_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sampleId,
    phase,
    expectedBottle,
    expectedLabel,
    seenBottle,
    seenLabel,
    result,
    readingId,
    captureId,
    ruleVersion,
    createdAt,
    supersededBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Check> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sample_id')) {
      context.handle(
        _sampleIdMeta,
        sampleId.isAcceptableOrUnknown(data['sample_id']!, _sampleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sampleIdMeta);
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    } else if (isInserting) {
      context.missing(_phaseMeta);
    }
    if (data.containsKey('expected_bottle')) {
      context.handle(
        _expectedBottleMeta,
        expectedBottle.isAcceptableOrUnknown(
          data['expected_bottle']!,
          _expectedBottleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedBottleMeta);
    }
    if (data.containsKey('expected_label')) {
      context.handle(
        _expectedLabelMeta,
        expectedLabel.isAcceptableOrUnknown(
          data['expected_label']!,
          _expectedLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedLabelMeta);
    }
    if (data.containsKey('seen_bottle')) {
      context.handle(
        _seenBottleMeta,
        seenBottle.isAcceptableOrUnknown(data['seen_bottle']!, _seenBottleMeta),
      );
    }
    if (data.containsKey('seen_label')) {
      context.handle(
        _seenLabelMeta,
        seenLabel.isAcceptableOrUnknown(data['seen_label']!, _seenLabelMeta),
      );
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('reading_id')) {
      context.handle(
        _readingIdMeta,
        readingId.isAcceptableOrUnknown(data['reading_id']!, _readingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_readingIdMeta);
    }
    if (data.containsKey('capture_id')) {
      context.handle(
        _captureIdMeta,
        captureId.isAcceptableOrUnknown(data['capture_id']!, _captureIdMeta),
      );
    } else if (isInserting) {
      context.missing(_captureIdMeta);
    }
    if (data.containsKey('rule_version')) {
      context.handle(
        _ruleVersionMeta,
        ruleVersion.isAcceptableOrUnknown(
          data['rule_version']!,
          _ruleVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ruleVersionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('superseded_by')) {
      context.handle(
        _supersededByMeta,
        supersededBy.isAcceptableOrUnknown(
          data['superseded_by']!,
          _supersededByMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Check map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Check(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sampleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sample_id'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase'],
      )!,
      expectedBottle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expected_bottle'],
      )!,
      expectedLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expected_label'],
      )!,
      seenBottle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seen_bottle'],
      ),
      seenLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seen_label'],
      ),
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      readingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading_id'],
      )!,
      captureId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}capture_id'],
      )!,
      ruleVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      supersededBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}superseded_by'],
      ),
    );
  }

  @override
  $ChecksTable createAlias(String alias) {
    return $ChecksTable(attachedDatabase, alias);
  }
}

class Check extends DataClass implements Insertable<Check> {
  final String id;
  final String sampleId;
  final String phase;
  final String expectedBottle;
  final String expectedLabel;
  final String? seenBottle;
  final String? seenLabel;
  final String result;
  final String readingId;
  final String captureId;
  final String ruleVersion;
  final int createdAt;
  final String? supersededBy;
  const Check({
    required this.id,
    required this.sampleId,
    required this.phase,
    required this.expectedBottle,
    required this.expectedLabel,
    this.seenBottle,
    this.seenLabel,
    required this.result,
    required this.readingId,
    required this.captureId,
    required this.ruleVersion,
    required this.createdAt,
    this.supersededBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sample_id'] = Variable<String>(sampleId);
    map['phase'] = Variable<String>(phase);
    map['expected_bottle'] = Variable<String>(expectedBottle);
    map['expected_label'] = Variable<String>(expectedLabel);
    if (!nullToAbsent || seenBottle != null) {
      map['seen_bottle'] = Variable<String>(seenBottle);
    }
    if (!nullToAbsent || seenLabel != null) {
      map['seen_label'] = Variable<String>(seenLabel);
    }
    map['result'] = Variable<String>(result);
    map['reading_id'] = Variable<String>(readingId);
    map['capture_id'] = Variable<String>(captureId);
    map['rule_version'] = Variable<String>(ruleVersion);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || supersededBy != null) {
      map['superseded_by'] = Variable<String>(supersededBy);
    }
    return map;
  }

  ChecksCompanion toCompanion(bool nullToAbsent) {
    return ChecksCompanion(
      id: Value(id),
      sampleId: Value(sampleId),
      phase: Value(phase),
      expectedBottle: Value(expectedBottle),
      expectedLabel: Value(expectedLabel),
      seenBottle: seenBottle == null && nullToAbsent
          ? const Value.absent()
          : Value(seenBottle),
      seenLabel: seenLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(seenLabel),
      result: Value(result),
      readingId: Value(readingId),
      captureId: Value(captureId),
      ruleVersion: Value(ruleVersion),
      createdAt: Value(createdAt),
      supersededBy: supersededBy == null && nullToAbsent
          ? const Value.absent()
          : Value(supersededBy),
    );
  }

  factory Check.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Check(
      id: serializer.fromJson<String>(json['id']),
      sampleId: serializer.fromJson<String>(json['sampleId']),
      phase: serializer.fromJson<String>(json['phase']),
      expectedBottle: serializer.fromJson<String>(json['expectedBottle']),
      expectedLabel: serializer.fromJson<String>(json['expectedLabel']),
      seenBottle: serializer.fromJson<String?>(json['seenBottle']),
      seenLabel: serializer.fromJson<String?>(json['seenLabel']),
      result: serializer.fromJson<String>(json['result']),
      readingId: serializer.fromJson<String>(json['readingId']),
      captureId: serializer.fromJson<String>(json['captureId']),
      ruleVersion: serializer.fromJson<String>(json['ruleVersion']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      supersededBy: serializer.fromJson<String?>(json['supersededBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sampleId': serializer.toJson<String>(sampleId),
      'phase': serializer.toJson<String>(phase),
      'expectedBottle': serializer.toJson<String>(expectedBottle),
      'expectedLabel': serializer.toJson<String>(expectedLabel),
      'seenBottle': serializer.toJson<String?>(seenBottle),
      'seenLabel': serializer.toJson<String?>(seenLabel),
      'result': serializer.toJson<String>(result),
      'readingId': serializer.toJson<String>(readingId),
      'captureId': serializer.toJson<String>(captureId),
      'ruleVersion': serializer.toJson<String>(ruleVersion),
      'createdAt': serializer.toJson<int>(createdAt),
      'supersededBy': serializer.toJson<String?>(supersededBy),
    };
  }

  Check copyWith({
    String? id,
    String? sampleId,
    String? phase,
    String? expectedBottle,
    String? expectedLabel,
    Value<String?> seenBottle = const Value.absent(),
    Value<String?> seenLabel = const Value.absent(),
    String? result,
    String? readingId,
    String? captureId,
    String? ruleVersion,
    int? createdAt,
    Value<String?> supersededBy = const Value.absent(),
  }) => Check(
    id: id ?? this.id,
    sampleId: sampleId ?? this.sampleId,
    phase: phase ?? this.phase,
    expectedBottle: expectedBottle ?? this.expectedBottle,
    expectedLabel: expectedLabel ?? this.expectedLabel,
    seenBottle: seenBottle.present ? seenBottle.value : this.seenBottle,
    seenLabel: seenLabel.present ? seenLabel.value : this.seenLabel,
    result: result ?? this.result,
    readingId: readingId ?? this.readingId,
    captureId: captureId ?? this.captureId,
    ruleVersion: ruleVersion ?? this.ruleVersion,
    createdAt: createdAt ?? this.createdAt,
    supersededBy: supersededBy.present ? supersededBy.value : this.supersededBy,
  );
  Check copyWithCompanion(ChecksCompanion data) {
    return Check(
      id: data.id.present ? data.id.value : this.id,
      sampleId: data.sampleId.present ? data.sampleId.value : this.sampleId,
      phase: data.phase.present ? data.phase.value : this.phase,
      expectedBottle: data.expectedBottle.present
          ? data.expectedBottle.value
          : this.expectedBottle,
      expectedLabel: data.expectedLabel.present
          ? data.expectedLabel.value
          : this.expectedLabel,
      seenBottle: data.seenBottle.present
          ? data.seenBottle.value
          : this.seenBottle,
      seenLabel: data.seenLabel.present ? data.seenLabel.value : this.seenLabel,
      result: data.result.present ? data.result.value : this.result,
      readingId: data.readingId.present ? data.readingId.value : this.readingId,
      captureId: data.captureId.present ? data.captureId.value : this.captureId,
      ruleVersion: data.ruleVersion.present
          ? data.ruleVersion.value
          : this.ruleVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      supersededBy: data.supersededBy.present
          ? data.supersededBy.value
          : this.supersededBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Check(')
          ..write('id: $id, ')
          ..write('sampleId: $sampleId, ')
          ..write('phase: $phase, ')
          ..write('expectedBottle: $expectedBottle, ')
          ..write('expectedLabel: $expectedLabel, ')
          ..write('seenBottle: $seenBottle, ')
          ..write('seenLabel: $seenLabel, ')
          ..write('result: $result, ')
          ..write('readingId: $readingId, ')
          ..write('captureId: $captureId, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('supersededBy: $supersededBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sampleId,
    phase,
    expectedBottle,
    expectedLabel,
    seenBottle,
    seenLabel,
    result,
    readingId,
    captureId,
    ruleVersion,
    createdAt,
    supersededBy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Check &&
          other.id == this.id &&
          other.sampleId == this.sampleId &&
          other.phase == this.phase &&
          other.expectedBottle == this.expectedBottle &&
          other.expectedLabel == this.expectedLabel &&
          other.seenBottle == this.seenBottle &&
          other.seenLabel == this.seenLabel &&
          other.result == this.result &&
          other.readingId == this.readingId &&
          other.captureId == this.captureId &&
          other.ruleVersion == this.ruleVersion &&
          other.createdAt == this.createdAt &&
          other.supersededBy == this.supersededBy);
}

class ChecksCompanion extends UpdateCompanion<Check> {
  final Value<String> id;
  final Value<String> sampleId;
  final Value<String> phase;
  final Value<String> expectedBottle;
  final Value<String> expectedLabel;
  final Value<String?> seenBottle;
  final Value<String?> seenLabel;
  final Value<String> result;
  final Value<String> readingId;
  final Value<String> captureId;
  final Value<String> ruleVersion;
  final Value<int> createdAt;
  final Value<String?> supersededBy;
  final Value<int> rowid;
  const ChecksCompanion({
    this.id = const Value.absent(),
    this.sampleId = const Value.absent(),
    this.phase = const Value.absent(),
    this.expectedBottle = const Value.absent(),
    this.expectedLabel = const Value.absent(),
    this.seenBottle = const Value.absent(),
    this.seenLabel = const Value.absent(),
    this.result = const Value.absent(),
    this.readingId = const Value.absent(),
    this.captureId = const Value.absent(),
    this.ruleVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.supersededBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChecksCompanion.insert({
    required String id,
    required String sampleId,
    required String phase,
    required String expectedBottle,
    required String expectedLabel,
    this.seenBottle = const Value.absent(),
    this.seenLabel = const Value.absent(),
    required String result,
    required String readingId,
    required String captureId,
    required String ruleVersion,
    required int createdAt,
    this.supersededBy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sampleId = Value(sampleId),
       phase = Value(phase),
       expectedBottle = Value(expectedBottle),
       expectedLabel = Value(expectedLabel),
       result = Value(result),
       readingId = Value(readingId),
       captureId = Value(captureId),
       ruleVersion = Value(ruleVersion),
       createdAt = Value(createdAt);
  static Insertable<Check> custom({
    Expression<String>? id,
    Expression<String>? sampleId,
    Expression<String>? phase,
    Expression<String>? expectedBottle,
    Expression<String>? expectedLabel,
    Expression<String>? seenBottle,
    Expression<String>? seenLabel,
    Expression<String>? result,
    Expression<String>? readingId,
    Expression<String>? captureId,
    Expression<String>? ruleVersion,
    Expression<int>? createdAt,
    Expression<String>? supersededBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sampleId != null) 'sample_id': sampleId,
      if (phase != null) 'phase': phase,
      if (expectedBottle != null) 'expected_bottle': expectedBottle,
      if (expectedLabel != null) 'expected_label': expectedLabel,
      if (seenBottle != null) 'seen_bottle': seenBottle,
      if (seenLabel != null) 'seen_label': seenLabel,
      if (result != null) 'result': result,
      if (readingId != null) 'reading_id': readingId,
      if (captureId != null) 'capture_id': captureId,
      if (ruleVersion != null) 'rule_version': ruleVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (supersededBy != null) 'superseded_by': supersededBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChecksCompanion copyWith({
    Value<String>? id,
    Value<String>? sampleId,
    Value<String>? phase,
    Value<String>? expectedBottle,
    Value<String>? expectedLabel,
    Value<String?>? seenBottle,
    Value<String?>? seenLabel,
    Value<String>? result,
    Value<String>? readingId,
    Value<String>? captureId,
    Value<String>? ruleVersion,
    Value<int>? createdAt,
    Value<String?>? supersededBy,
    Value<int>? rowid,
  }) {
    return ChecksCompanion(
      id: id ?? this.id,
      sampleId: sampleId ?? this.sampleId,
      phase: phase ?? this.phase,
      expectedBottle: expectedBottle ?? this.expectedBottle,
      expectedLabel: expectedLabel ?? this.expectedLabel,
      seenBottle: seenBottle ?? this.seenBottle,
      seenLabel: seenLabel ?? this.seenLabel,
      result: result ?? this.result,
      readingId: readingId ?? this.readingId,
      captureId: captureId ?? this.captureId,
      ruleVersion: ruleVersion ?? this.ruleVersion,
      createdAt: createdAt ?? this.createdAt,
      supersededBy: supersededBy ?? this.supersededBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sampleId.present) {
      map['sample_id'] = Variable<String>(sampleId.value);
    }
    if (phase.present) {
      map['phase'] = Variable<String>(phase.value);
    }
    if (expectedBottle.present) {
      map['expected_bottle'] = Variable<String>(expectedBottle.value);
    }
    if (expectedLabel.present) {
      map['expected_label'] = Variable<String>(expectedLabel.value);
    }
    if (seenBottle.present) {
      map['seen_bottle'] = Variable<String>(seenBottle.value);
    }
    if (seenLabel.present) {
      map['seen_label'] = Variable<String>(seenLabel.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (readingId.present) {
      map['reading_id'] = Variable<String>(readingId.value);
    }
    if (captureId.present) {
      map['capture_id'] = Variable<String>(captureId.value);
    }
    if (ruleVersion.present) {
      map['rule_version'] = Variable<String>(ruleVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (supersededBy.present) {
      map['superseded_by'] = Variable<String>(supersededBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChecksCompanion(')
          ..write('id: $id, ')
          ..write('sampleId: $sampleId, ')
          ..write('phase: $phase, ')
          ..write('expectedBottle: $expectedBottle, ')
          ..write('expectedLabel: $expectedLabel, ')
          ..write('seenBottle: $seenBottle, ')
          ..write('seenLabel: $seenLabel, ')
          ..write('result: $result, ')
          ..write('readingId: $readingId, ')
          ..write('captureId: $captureId, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('supersededBy: $supersededBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DecisionsTable extends Decisions
    with TableInfo<$DecisionsTable, Decision> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DecisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES batches (id)',
    ),
  );
  static const VerificationMeta _sampleIdMeta = const VerificationMeta(
    'sampleId',
  );
  @override
  late final GeneratedColumn<String> sampleId = GeneratedColumn<String>(
    'sample_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES samples (id)',
    ),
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
  static const VerificationMeta _actorMeta = const VerificationMeta('actor');
  @override
  late final GeneratedColumn<String> actor = GeneratedColumn<String>(
    'actor',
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
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supersedesIdMeta = const VerificationMeta(
    'supersedesId',
  );
  @override
  late final GeneratedColumn<String> supersedesId = GeneratedColumn<String>(
    'supersedes_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scope,
    batchId,
    sampleId,
    kind,
    actor,
    reason,
    createdAt,
    supersedesId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'decisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Decision> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_batchIdMeta);
    }
    if (data.containsKey('sample_id')) {
      context.handle(
        _sampleIdMeta,
        sampleId.isAcceptableOrUnknown(data['sample_id']!, _sampleIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('actor')) {
      context.handle(
        _actorMeta,
        actor.isAcceptableOrUnknown(data['actor']!, _actorMeta),
      );
    } else if (isInserting) {
      context.missing(_actorMeta);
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
    if (data.containsKey('supersedes_id')) {
      context.handle(
        _supersedesIdMeta,
        supersedesId.isAcceptableOrUnknown(
          data['supersedes_id']!,
          _supersedesIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Decision map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Decision(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      )!,
      sampleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sample_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      actor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      supersedesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supersedes_id'],
      ),
    );
  }

  @override
  $DecisionsTable createAlias(String alias) {
    return $DecisionsTable(attachedDatabase, alias);
  }
}

class Decision extends DataClass implements Insertable<Decision> {
  final String id;
  final String scope;
  final String batchId;
  final String? sampleId;
  final String kind;
  final String actor;
  final String reason;
  final int createdAt;
  final String? supersedesId;
  const Decision({
    required this.id,
    required this.scope,
    required this.batchId,
    this.sampleId,
    required this.kind,
    required this.actor,
    required this.reason,
    required this.createdAt,
    this.supersedesId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['scope'] = Variable<String>(scope);
    map['batch_id'] = Variable<String>(batchId);
    if (!nullToAbsent || sampleId != null) {
      map['sample_id'] = Variable<String>(sampleId);
    }
    map['kind'] = Variable<String>(kind);
    map['actor'] = Variable<String>(actor);
    map['reason'] = Variable<String>(reason);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || supersedesId != null) {
      map['supersedes_id'] = Variable<String>(supersedesId);
    }
    return map;
  }

  DecisionsCompanion toCompanion(bool nullToAbsent) {
    return DecisionsCompanion(
      id: Value(id),
      scope: Value(scope),
      batchId: Value(batchId),
      sampleId: sampleId == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleId),
      kind: Value(kind),
      actor: Value(actor),
      reason: Value(reason),
      createdAt: Value(createdAt),
      supersedesId: supersedesId == null && nullToAbsent
          ? const Value.absent()
          : Value(supersedesId),
    );
  }

  factory Decision.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Decision(
      id: serializer.fromJson<String>(json['id']),
      scope: serializer.fromJson<String>(json['scope']),
      batchId: serializer.fromJson<String>(json['batchId']),
      sampleId: serializer.fromJson<String?>(json['sampleId']),
      kind: serializer.fromJson<String>(json['kind']),
      actor: serializer.fromJson<String>(json['actor']),
      reason: serializer.fromJson<String>(json['reason']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      supersedesId: serializer.fromJson<String?>(json['supersedesId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scope': serializer.toJson<String>(scope),
      'batchId': serializer.toJson<String>(batchId),
      'sampleId': serializer.toJson<String?>(sampleId),
      'kind': serializer.toJson<String>(kind),
      'actor': serializer.toJson<String>(actor),
      'reason': serializer.toJson<String>(reason),
      'createdAt': serializer.toJson<int>(createdAt),
      'supersedesId': serializer.toJson<String?>(supersedesId),
    };
  }

  Decision copyWith({
    String? id,
    String? scope,
    String? batchId,
    Value<String?> sampleId = const Value.absent(),
    String? kind,
    String? actor,
    String? reason,
    int? createdAt,
    Value<String?> supersedesId = const Value.absent(),
  }) => Decision(
    id: id ?? this.id,
    scope: scope ?? this.scope,
    batchId: batchId ?? this.batchId,
    sampleId: sampleId.present ? sampleId.value : this.sampleId,
    kind: kind ?? this.kind,
    actor: actor ?? this.actor,
    reason: reason ?? this.reason,
    createdAt: createdAt ?? this.createdAt,
    supersedesId: supersedesId.present ? supersedesId.value : this.supersedesId,
  );
  Decision copyWithCompanion(DecisionsCompanion data) {
    return Decision(
      id: data.id.present ? data.id.value : this.id,
      scope: data.scope.present ? data.scope.value : this.scope,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      sampleId: data.sampleId.present ? data.sampleId.value : this.sampleId,
      kind: data.kind.present ? data.kind.value : this.kind,
      actor: data.actor.present ? data.actor.value : this.actor,
      reason: data.reason.present ? data.reason.value : this.reason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      supersedesId: data.supersedesId.present
          ? data.supersedesId.value
          : this.supersedesId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Decision(')
          ..write('id: $id, ')
          ..write('scope: $scope, ')
          ..write('batchId: $batchId, ')
          ..write('sampleId: $sampleId, ')
          ..write('kind: $kind, ')
          ..write('actor: $actor, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt, ')
          ..write('supersedesId: $supersedesId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scope,
    batchId,
    sampleId,
    kind,
    actor,
    reason,
    createdAt,
    supersedesId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Decision &&
          other.id == this.id &&
          other.scope == this.scope &&
          other.batchId == this.batchId &&
          other.sampleId == this.sampleId &&
          other.kind == this.kind &&
          other.actor == this.actor &&
          other.reason == this.reason &&
          other.createdAt == this.createdAt &&
          other.supersedesId == this.supersedesId);
}

class DecisionsCompanion extends UpdateCompanion<Decision> {
  final Value<String> id;
  final Value<String> scope;
  final Value<String> batchId;
  final Value<String?> sampleId;
  final Value<String> kind;
  final Value<String> actor;
  final Value<String> reason;
  final Value<int> createdAt;
  final Value<String?> supersedesId;
  final Value<int> rowid;
  const DecisionsCompanion({
    this.id = const Value.absent(),
    this.scope = const Value.absent(),
    this.batchId = const Value.absent(),
    this.sampleId = const Value.absent(),
    this.kind = const Value.absent(),
    this.actor = const Value.absent(),
    this.reason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.supersedesId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DecisionsCompanion.insert({
    required String id,
    required String scope,
    required String batchId,
    this.sampleId = const Value.absent(),
    required String kind,
    required String actor,
    required String reason,
    required int createdAt,
    this.supersedesId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       scope = Value(scope),
       batchId = Value(batchId),
       kind = Value(kind),
       actor = Value(actor),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<Decision> custom({
    Expression<String>? id,
    Expression<String>? scope,
    Expression<String>? batchId,
    Expression<String>? sampleId,
    Expression<String>? kind,
    Expression<String>? actor,
    Expression<String>? reason,
    Expression<int>? createdAt,
    Expression<String>? supersedesId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scope != null) 'scope': scope,
      if (batchId != null) 'batch_id': batchId,
      if (sampleId != null) 'sample_id': sampleId,
      if (kind != null) 'kind': kind,
      if (actor != null) 'actor': actor,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt,
      if (supersedesId != null) 'supersedes_id': supersedesId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DecisionsCompanion copyWith({
    Value<String>? id,
    Value<String>? scope,
    Value<String>? batchId,
    Value<String?>? sampleId,
    Value<String>? kind,
    Value<String>? actor,
    Value<String>? reason,
    Value<int>? createdAt,
    Value<String?>? supersedesId,
    Value<int>? rowid,
  }) {
    return DecisionsCompanion(
      id: id ?? this.id,
      scope: scope ?? this.scope,
      batchId: batchId ?? this.batchId,
      sampleId: sampleId ?? this.sampleId,
      kind: kind ?? this.kind,
      actor: actor ?? this.actor,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
      supersedesId: supersedesId ?? this.supersedesId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (sampleId.present) {
      map['sample_id'] = Variable<String>(sampleId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (actor.present) {
      map['actor'] = Variable<String>(actor.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (supersedesId.present) {
      map['supersedes_id'] = Variable<String>(supersedesId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecisionsCompanion(')
          ..write('id: $id, ')
          ..write('scope: $scope, ')
          ..write('batchId: $batchId, ')
          ..write('sampleId: $sampleId, ')
          ..write('kind: $kind, ')
          ..write('actor: $actor, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt, ')
          ..write('supersedesId: $supersedesId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventsTable extends Events with TableInfo<$EventsTable, Event> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES batches (id)',
    ),
  );
  static const VerificationMeta _sampleIdMeta = const VerificationMeta(
    'sampleId',
  );
  @override
  late final GeneratedColumn<String> sampleId = GeneratedColumn<String>(
    'sample_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES samples (id)',
    ),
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
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    batchId,
    sampleId,
    kind,
    payloadJson,
    at,
    durationMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<Event> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_batchIdMeta);
    }
    if (data.containsKey('sample_id')) {
      context.handle(
        _sampleIdMeta,
        sampleId.isAcceptableOrUnknown(data['sample_id']!, _sampleIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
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
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Event map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Event(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      )!,
      sampleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sample_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }
}

class Event extends DataClass implements Insertable<Event> {
  final String id;
  final String batchId;
  final String? sampleId;
  final String kind;
  final String payloadJson;
  final int at;
  final int? durationMs;
  const Event({
    required this.id,
    required this.batchId,
    this.sampleId,
    required this.kind,
    required this.payloadJson,
    required this.at,
    this.durationMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['batch_id'] = Variable<String>(batchId);
    if (!nullToAbsent || sampleId != null) {
      map['sample_id'] = Variable<String>(sampleId);
    }
    map['kind'] = Variable<String>(kind);
    map['payload_json'] = Variable<String>(payloadJson);
    map['at'] = Variable<int>(at);
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      batchId: Value(batchId),
      sampleId: sampleId == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleId),
      kind: Value(kind),
      payloadJson: Value(payloadJson),
      at: Value(at),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
    );
  }

  factory Event.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Event(
      id: serializer.fromJson<String>(json['id']),
      batchId: serializer.fromJson<String>(json['batchId']),
      sampleId: serializer.fromJson<String?>(json['sampleId']),
      kind: serializer.fromJson<String>(json['kind']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      at: serializer.fromJson<int>(json['at']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'batchId': serializer.toJson<String>(batchId),
      'sampleId': serializer.toJson<String?>(sampleId),
      'kind': serializer.toJson<String>(kind),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'at': serializer.toJson<int>(at),
      'durationMs': serializer.toJson<int?>(durationMs),
    };
  }

  Event copyWith({
    String? id,
    String? batchId,
    Value<String?> sampleId = const Value.absent(),
    String? kind,
    String? payloadJson,
    int? at,
    Value<int?> durationMs = const Value.absent(),
  }) => Event(
    id: id ?? this.id,
    batchId: batchId ?? this.batchId,
    sampleId: sampleId.present ? sampleId.value : this.sampleId,
    kind: kind ?? this.kind,
    payloadJson: payloadJson ?? this.payloadJson,
    at: at ?? this.at,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
  );
  Event copyWithCompanion(EventsCompanion data) {
    return Event(
      id: data.id.present ? data.id.value : this.id,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      sampleId: data.sampleId.present ? data.sampleId.value : this.sampleId,
      kind: data.kind.present ? data.kind.value : this.kind,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      at: data.at.present ? data.at.value : this.at,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Event(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('sampleId: $sampleId, ')
          ..write('kind: $kind, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('at: $at, ')
          ..write('durationMs: $durationMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, batchId, sampleId, kind, payloadJson, at, durationMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Event &&
          other.id == this.id &&
          other.batchId == this.batchId &&
          other.sampleId == this.sampleId &&
          other.kind == this.kind &&
          other.payloadJson == this.payloadJson &&
          other.at == this.at &&
          other.durationMs == this.durationMs);
}

class EventsCompanion extends UpdateCompanion<Event> {
  final Value<String> id;
  final Value<String> batchId;
  final Value<String?> sampleId;
  final Value<String> kind;
  final Value<String> payloadJson;
  final Value<int> at;
  final Value<int?> durationMs;
  final Value<int> rowid;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.batchId = const Value.absent(),
    this.sampleId = const Value.absent(),
    this.kind = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.at = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventsCompanion.insert({
    required String id,
    required String batchId,
    this.sampleId = const Value.absent(),
    required String kind,
    required String payloadJson,
    required int at,
    this.durationMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       batchId = Value(batchId),
       kind = Value(kind),
       payloadJson = Value(payloadJson),
       at = Value(at);
  static Insertable<Event> custom({
    Expression<String>? id,
    Expression<String>? batchId,
    Expression<String>? sampleId,
    Expression<String>? kind,
    Expression<String>? payloadJson,
    Expression<int>? at,
    Expression<int>? durationMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (batchId != null) 'batch_id': batchId,
      if (sampleId != null) 'sample_id': sampleId,
      if (kind != null) 'kind': kind,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (at != null) 'at': at,
      if (durationMs != null) 'duration_ms': durationMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventsCompanion copyWith({
    Value<String>? id,
    Value<String>? batchId,
    Value<String?>? sampleId,
    Value<String>? kind,
    Value<String>? payloadJson,
    Value<int>? at,
    Value<int?>? durationMs,
    Value<int>? rowid,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      batchId: batchId ?? this.batchId,
      sampleId: sampleId ?? this.sampleId,
      kind: kind ?? this.kind,
      payloadJson: payloadJson ?? this.payloadJson,
      at: at ?? this.at,
      durationMs: durationMs ?? this.durationMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (sampleId.present) {
      map['sample_id'] = Variable<String>(sampleId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('sampleId: $sampleId, ')
          ..write('kind: $kind, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('at: $at, ')
          ..write('durationMs: $durationMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BatchesTable batches = $BatchesTable(this);
  late final $SamplesTable samples = $SamplesTable(this);
  late final $CapturesTable captures = $CapturesTable(this);
  late final $ReadingsTable readings = $ReadingsTable(this);
  late final $ChecksTable checks = $ChecksTable(this);
  late final $DecisionsTable decisions = $DecisionsTable(this);
  late final $EventsTable events = $EventsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    batches,
    samples,
    captures,
    readings,
    checks,
    decisions,
    events,
  ];
}

typedef $$BatchesTableCreateCompanionBuilder = BatchesCompanion Function({
  required String id,
  required String name,
  required String code,
  required String protocolId,
  Value<int> protocolVersion,
  required int createdAt,
  Value<int?> lockedAt,
  Value<bool> demo,
  required String deviceId,
  Value<int> rowid,
});
typedef $$BatchesTableUpdateCompanionBuilder = BatchesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> code,
  Value<String> protocolId,
  Value<int> protocolVersion,
  Value<int> createdAt,
  Value<int?> lockedAt,
  Value<bool> demo,
  Value<String> deviceId,
  Value<int> rowid,
});

final class $$BatchesTableReferences
    extends BaseReferences<_$AppDatabase, $BatchesTable, BatchRow> {
  $$BatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SamplesTable, List<Sample>> _samplesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.samples,
    aliasName: 'batches__id__samples__batch_id',
  );

  $$SamplesTableProcessedTableManager get samplesRefs {
    final manager = $$SamplesTableTableManager(
      $_db,
      $_db.samples,
    ).filter((f) => f.batchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_samplesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DecisionsTable, List<Decision>>
  _decisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.decisions,
    aliasName: 'batches__id__decisions__batch_id',
  );

  $$DecisionsTableProcessedTableManager get decisionsRefs {
    final manager = $$DecisionsTableTableManager(
      $_db,
      $_db.decisions,
    ).filter((f) => f.batchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_decisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EventsTable, List<Event>> _eventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.events,
    aliasName: 'batches__id__events__batch_id',
  );

  $$EventsTableProcessedTableManager get eventsRefs {
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.batchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BatchesTableFilterComposer
    extends Composer<_$AppDatabase, $BatchesTable> {
  $$BatchesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get protocolId => $composableBuilder(
    column: $table.protocolId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lockedAt => $composableBuilder(
    column: $table.lockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> samplesRefs(
    Expression<bool> Function($$SamplesTableFilterComposer f) f,
  ) {
    final $$SamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableFilterComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> decisionsRefs(
    Expression<bool> Function($$DecisionsTableFilterComposer f) f,
  ) {
    final $$DecisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decisions,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionsTableFilterComposer(
            $db: $db,
            $table: $db.decisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventsRefs(
    Expression<bool> Function($$EventsTableFilterComposer f) f,
  ) {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $BatchesTable> {
  $$BatchesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get protocolId => $composableBuilder(
    column: $table.protocolId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lockedAt => $composableBuilder(
    column: $table.lockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get demo => $composableBuilder(
    column: $table.demo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BatchesTable> {
  $$BatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get protocolId => $composableBuilder(
    column: $table.protocolId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get lockedAt =>
      $composableBuilder(column: $table.lockedAt, builder: (column) => column);

  GeneratedColumn<bool> get demo =>
      $composableBuilder(column: $table.demo, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  Expression<T> samplesRefs<T extends Object>(
    Expression<T> Function($$SamplesTableAnnotationComposer a) f,
  ) {
    final $$SamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> decisionsRefs<T extends Object>(
    Expression<T> Function($$DecisionsTableAnnotationComposer a) f,
  ) {
    final $$DecisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decisions,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.decisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventsRefs<T extends Object>(
    Expression<T> Function($$EventsTableAnnotationComposer a) f,
  ) {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BatchesTable,
          BatchRow,
          $$BatchesTableFilterComposer,
          $$BatchesTableOrderingComposer,
          $$BatchesTableAnnotationComposer,
          $$BatchesTableCreateCompanionBuilder,
          $$BatchesTableUpdateCompanionBuilder,
          (BatchRow, $$BatchesTableReferences),
          BatchRow,
          PrefetchHooks Function({
            bool samplesRefs,
            bool decisionsRefs,
            bool eventsRefs,
          })
        > {
  $$BatchesTableTableManager(_$AppDatabase db, $BatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> protocolId = const Value.absent(),
                Value<int> protocolVersion = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> lockedAt = const Value.absent(),
                Value<bool> demo = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BatchesCompanion(
                id: id,
                name: name,
                code: code,
                protocolId: protocolId,
                protocolVersion: protocolVersion,
                createdAt: createdAt,
                lockedAt: lockedAt,
                demo: demo,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String code,
                required String protocolId,
                Value<int> protocolVersion = const Value.absent(),
                required int createdAt,
                Value<int?> lockedAt = const Value.absent(),
                Value<bool> demo = const Value.absent(),
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => BatchesCompanion.insert(
                id: id,
                name: name,
                code: code,
                protocolId: protocolId,
                protocolVersion: protocolVersion,
                createdAt: createdAt,
                lockedAt: lockedAt,
                demo: demo,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BatchesTable, BatchRow>(table),
                  $$BatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                samplesRefs = false,
                decisionsRefs = false,
                eventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (samplesRefs) db.samples,
                    if (decisionsRefs) db.decisions,
                    if (eventsRefs) db.events,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (samplesRefs)
                        await $_getPrefetchedDataByColumns<
                          BatchRow,
                          $BatchesTable,
                          Sample,
                          $SamplesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BatchesTableReferences
                              ._samplesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).samplesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'batch_id',
                          typedResults: items,
                        ),
                      if (decisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          BatchRow,
                          $BatchesTable,
                          Decision,
                          $DecisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BatchesTableReferences
                              ._decisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).decisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'batch_id',
                          typedResults: items,
                        ),
                      if (eventsRefs)
                        await $_getPrefetchedDataByColumns<
                          BatchRow,
                          $BatchesTable,
                          Event,
                          $EventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BatchesTableReferences
                              ._eventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).eventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'batch_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BatchesTable,
      BatchRow,
      $$BatchesTableFilterComposer,
      $$BatchesTableOrderingComposer,
      $$BatchesTableAnnotationComposer,
      $$BatchesTableCreateCompanionBuilder,
      $$BatchesTableUpdateCompanionBuilder,
      (BatchRow, $$BatchesTableReferences),
      BatchRow,
      PrefetchHooks Function({
        bool samplesRefs,
        bool decisionsRefs,
        bool eventsRefs,
      })
    >;
typedef $$SamplesTableCreateCompanionBuilder = SamplesCompanion Function({
  required String id,
  required String batchId,
  required String sourceLabel,
  required String bottleCode,
  required String labelCode,
  required int position,
  Value<int?> closedAt,
  Value<int> rowid,
});
typedef $$SamplesTableUpdateCompanionBuilder = SamplesCompanion Function({
  Value<String> id,
  Value<String> batchId,
  Value<String> sourceLabel,
  Value<String> bottleCode,
  Value<String> labelCode,
  Value<int> position,
  Value<int?> closedAt,
  Value<int> rowid,
});

final class $$SamplesTableReferences
    extends BaseReferences<_$AppDatabase, $SamplesTable, Sample> {
  $$SamplesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BatchesTable _batchIdTable(_$AppDatabase db) =>
      db.batches.createAlias('samples__batch_id__batches__id');

  $$BatchesTableProcessedTableManager get batchId {
    final $_column = $_itemColumn<String>('batch_id')!;

    final manager = $$BatchesTableTableManager(
      $_db,
      $_db.batches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_batchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CapturesTable, List<Capture>> _capturesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.captures,
    aliasName: 'samples__id__captures__sample_id',
  );

  $$CapturesTableProcessedTableManager get capturesRefs {
    final manager = $$CapturesTableTableManager(
      $_db,
      $_db.captures,
    ).filter((f) => f.sampleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_capturesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChecksTable, List<Check>> _checksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.checks,
    aliasName: 'samples__id__checks__sample_id',
  );

  $$ChecksTableProcessedTableManager get checksRefs {
    final manager = $$ChecksTableTableManager(
      $_db,
      $_db.checks,
    ).filter((f) => f.sampleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_checksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DecisionsTable, List<Decision>>
  _decisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.decisions,
    aliasName: 'samples__id__decisions__sample_id',
  );

  $$DecisionsTableProcessedTableManager get decisionsRefs {
    final manager = $$DecisionsTableTableManager(
      $_db,
      $_db.decisions,
    ).filter((f) => f.sampleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_decisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EventsTable, List<Event>> _eventsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.events,
    aliasName: 'samples__id__events__sample_id',
  );

  $$EventsTableProcessedTableManager get eventsRefs {
    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.sampleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SamplesTableFilterComposer
    extends Composer<_$AppDatabase, $SamplesTable> {
  $$SamplesTableFilterComposer({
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

  ColumnFilters<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bottleCode => $composableBuilder(
    column: $table.bottleCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelCode => $composableBuilder(
    column: $table.labelCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BatchesTableFilterComposer get batchId {
    final $$BatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.batches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BatchesTableFilterComposer(
            $db: $db,
            $table: $db.batches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> capturesRefs(
    Expression<bool> Function($$CapturesTableFilterComposer f) f,
  ) {
    final $$CapturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.captures,
      getReferencedColumn: (t) => t.sampleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CapturesTableFilterComposer(
            $db: $db,
            $table: $db.captures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> checksRefs(
    Expression<bool> Function($$ChecksTableFilterComposer f) f,
  ) {
    final $$ChecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checks,
      getReferencedColumn: (t) => t.sampleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecksTableFilterComposer(
            $db: $db,
            $table: $db.checks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> decisionsRefs(
    Expression<bool> Function($$DecisionsTableFilterComposer f) f,
  ) {
    final $$DecisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decisions,
      getReferencedColumn: (t) => t.sampleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionsTableFilterComposer(
            $db: $db,
            $table: $db.decisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventsRefs(
    Expression<bool> Function($$EventsTableFilterComposer f) f,
  ) {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.sampleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $SamplesTable> {
  $$SamplesTableOrderingComposer({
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

  ColumnOrderings<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bottleCode => $composableBuilder(
    column: $table.bottleCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelCode => $composableBuilder(
    column: $table.labelCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BatchesTableOrderingComposer get batchId {
    final $$BatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.batches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BatchesTableOrderingComposer(
            $db: $db,
            $table: $db.batches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SamplesTable> {
  $$SamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceLabel => $composableBuilder(
    column: $table.sourceLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bottleCode => $composableBuilder(
    column: $table.bottleCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get labelCode =>
      $composableBuilder(column: $table.labelCode, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  $$BatchesTableAnnotationComposer get batchId {
    final $$BatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.batches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.batches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> capturesRefs<T extends Object>(
    Expression<T> Function($$CapturesTableAnnotationComposer a) f,
  ) {
    final $$CapturesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.captures,
      getReferencedColumn: (t) => t.sampleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CapturesTableAnnotationComposer(
            $db: $db,
            $table: $db.captures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> checksRefs<T extends Object>(
    Expression<T> Function($$ChecksTableAnnotationComposer a) f,
  ) {
    final $$ChecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checks,
      getReferencedColumn: (t) => t.sampleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecksTableAnnotationComposer(
            $db: $db,
            $table: $db.checks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> decisionsRefs<T extends Object>(
    Expression<T> Function($$DecisionsTableAnnotationComposer a) f,
  ) {
    final $$DecisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decisions,
      getReferencedColumn: (t) => t.sampleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.decisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventsRefs<T extends Object>(
    Expression<T> Function($$EventsTableAnnotationComposer a) f,
  ) {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.sampleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SamplesTable,
          Sample,
          $$SamplesTableFilterComposer,
          $$SamplesTableOrderingComposer,
          $$SamplesTableAnnotationComposer,
          $$SamplesTableCreateCompanionBuilder,
          $$SamplesTableUpdateCompanionBuilder,
          (Sample, $$SamplesTableReferences),
          Sample,
          PrefetchHooks Function({
            bool batchId,
            bool capturesRefs,
            bool checksRefs,
            bool decisionsRefs,
            bool eventsRefs,
          })
        > {
  $$SamplesTableTableManager(_$AppDatabase db, $SamplesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> batchId = const Value.absent(),
                Value<String> sourceLabel = const Value.absent(),
                Value<String> bottleCode = const Value.absent(),
                Value<String> labelCode = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> closedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SamplesCompanion(
                id: id,
                batchId: batchId,
                sourceLabel: sourceLabel,
                bottleCode: bottleCode,
                labelCode: labelCode,
                position: position,
                closedAt: closedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String batchId,
                required String sourceLabel,
                required String bottleCode,
                required String labelCode,
                required int position,
                Value<int?> closedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SamplesCompanion.insert(
                id: id,
                batchId: batchId,
                sourceLabel: sourceLabel,
                bottleCode: bottleCode,
                labelCode: labelCode,
                position: position,
                closedAt: closedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SamplesTable, Sample>(table),
                  $$SamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                batchId = false,
                capturesRefs = false,
                checksRefs = false,
                decisionsRefs = false,
                eventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (capturesRefs) db.captures,
                    if (checksRefs) db.checks,
                    if (decisionsRefs) db.decisions,
                    if (eventsRefs) db.events,
                  ],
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
                        if (batchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.batchId,
                            referencedTable: $$SamplesTableReferences
                                ._batchIdTable(db),
                            referencedColumn: $$SamplesTableReferences
                                ._batchIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (capturesRefs)
                        await $_getPrefetchedDataByColumns<
                          Sample,
                          $SamplesTable,
                          Capture,
                          $CapturesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SamplesTableReferences
                              ._capturesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SamplesTableReferences(
                                db,
                                table,
                                p0,
                              ).capturesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sample_id',
                          typedResults: items,
                        ),
                      if (checksRefs)
                        await $_getPrefetchedDataByColumns<
                          Sample,
                          $SamplesTable,
                          Check,
                          $ChecksTable
                        >(
                          currentTable: table,
                          referencedTable: $$SamplesTableReferences
                              ._checksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SamplesTableReferences(
                                db,
                                table,
                                p0,
                              ).checksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sample_id',
                          typedResults: items,
                        ),
                      if (decisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Sample,
                          $SamplesTable,
                          Decision,
                          $DecisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SamplesTableReferences
                              ._decisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SamplesTableReferences(
                                db,
                                table,
                                p0,
                              ).decisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sample_id',
                          typedResults: items,
                        ),
                      if (eventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Sample,
                          $SamplesTable,
                          Event,
                          $EventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SamplesTableReferences
                              ._eventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SamplesTableReferences(
                                db,
                                table,
                                p0,
                              ).eventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sample_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SamplesTable,
      Sample,
      $$SamplesTableFilterComposer,
      $$SamplesTableOrderingComposer,
      $$SamplesTableAnnotationComposer,
      $$SamplesTableCreateCompanionBuilder,
      $$SamplesTableUpdateCompanionBuilder,
      (Sample, $$SamplesTableReferences),
      Sample,
      PrefetchHooks Function({
        bool batchId,
        bool capturesRefs,
        bool checksRefs,
        bool decisionsRefs,
        bool eventsRefs,
      })
    >;
typedef $$CapturesTableCreateCompanionBuilder = CapturesCompanion Function({
  required String id,
  required String sampleId,
  required String phase,
  required String photoPath,
  required String photoSha256,
  required int width,
  required int height,
  required double sharpness,
  required String gateClass,
  required double gateConfidence,
  Value<String> gateReason,
  required int takenAt,
  Value<String?> supersededBy,
  Value<int> rowid,
});
typedef $$CapturesTableUpdateCompanionBuilder = CapturesCompanion Function({
  Value<String> id,
  Value<String> sampleId,
  Value<String> phase,
  Value<String> photoPath,
  Value<String> photoSha256,
  Value<int> width,
  Value<int> height,
  Value<double> sharpness,
  Value<String> gateClass,
  Value<double> gateConfidence,
  Value<String> gateReason,
  Value<int> takenAt,
  Value<String?> supersededBy,
  Value<int> rowid,
});

final class $$CapturesTableReferences
    extends BaseReferences<_$AppDatabase, $CapturesTable, Capture> {
  $$CapturesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SamplesTable _sampleIdTable(_$AppDatabase db) =>
      db.samples.createAlias('captures__sample_id__samples__id');

  $$SamplesTableProcessedTableManager get sampleId {
    final $_column = $_itemColumn<String>('sample_id')!;

    final manager = $$SamplesTableTableManager(
      $_db,
      $_db.samples,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sampleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ReadingsTable, List<Reading>> _readingsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.readings,
    aliasName: 'captures__id__readings__capture_id',
  );

  $$ReadingsTableProcessedTableManager get readingsRefs {
    final manager = $$ReadingsTableTableManager(
      $_db,
      $_db.readings,
    ).filter((f) => f.captureId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_readingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChecksTable, List<Check>> _checksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.checks,
    aliasName: 'captures__id__checks__capture_id',
  );

  $$ChecksTableProcessedTableManager get checksRefs {
    final manager = $$ChecksTableTableManager(
      $_db,
      $_db.checks,
    ).filter((f) => f.captureId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_checksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CapturesTableFilterComposer
    extends Composer<_$AppDatabase, $CapturesTable> {
  $$CapturesTableFilterComposer({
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

  ColumnFilters<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoSha256 => $composableBuilder(
    column: $table.photoSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sharpness => $composableBuilder(
    column: $table.sharpness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gateClass => $composableBuilder(
    column: $table.gateClass,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gateConfidence => $composableBuilder(
    column: $table.gateConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gateReason => $composableBuilder(
    column: $table.gateReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supersededBy => $composableBuilder(
    column: $table.supersededBy,
    builder: (column) => ColumnFilters(column),
  );

  $$SamplesTableFilterComposer get sampleId {
    final $$SamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableFilterComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> readingsRefs(
    Expression<bool> Function($$ReadingsTableFilterComposer f) f,
  ) {
    final $$ReadingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readings,
      getReferencedColumn: (t) => t.captureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingsTableFilterComposer(
            $db: $db,
            $table: $db.readings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> checksRefs(
    Expression<bool> Function($$ChecksTableFilterComposer f) f,
  ) {
    final $$ChecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checks,
      getReferencedColumn: (t) => t.captureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecksTableFilterComposer(
            $db: $db,
            $table: $db.checks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CapturesTableOrderingComposer
    extends Composer<_$AppDatabase, $CapturesTable> {
  $$CapturesTableOrderingComposer({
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

  ColumnOrderings<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoSha256 => $composableBuilder(
    column: $table.photoSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sharpness => $composableBuilder(
    column: $table.sharpness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gateClass => $composableBuilder(
    column: $table.gateClass,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gateConfidence => $composableBuilder(
    column: $table.gateConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gateReason => $composableBuilder(
    column: $table.gateReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supersededBy => $composableBuilder(
    column: $table.supersededBy,
    builder: (column) => ColumnOrderings(column),
  );

  $$SamplesTableOrderingComposer get sampleId {
    final $$SamplesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableOrderingComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CapturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CapturesTable> {
  $$CapturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get photoSha256 => $composableBuilder(
    column: $table.photoSha256,
    builder: (column) => column,
  );

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<double> get sharpness =>
      $composableBuilder(column: $table.sharpness, builder: (column) => column);

  GeneratedColumn<String> get gateClass =>
      $composableBuilder(column: $table.gateClass, builder: (column) => column);

  GeneratedColumn<double> get gateConfidence => $composableBuilder(
    column: $table.gateConfidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gateReason => $composableBuilder(
    column: $table.gateReason,
    builder: (column) => column,
  );

  GeneratedColumn<int> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<String> get supersededBy => $composableBuilder(
    column: $table.supersededBy,
    builder: (column) => column,
  );

  $$SamplesTableAnnotationComposer get sampleId {
    final $$SamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> readingsRefs<T extends Object>(
    Expression<T> Function($$ReadingsTableAnnotationComposer a) f,
  ) {
    final $$ReadingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readings,
      getReferencedColumn: (t) => t.captureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingsTableAnnotationComposer(
            $db: $db,
            $table: $db.readings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> checksRefs<T extends Object>(
    Expression<T> Function($$ChecksTableAnnotationComposer a) f,
  ) {
    final $$ChecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checks,
      getReferencedColumn: (t) => t.captureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecksTableAnnotationComposer(
            $db: $db,
            $table: $db.checks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CapturesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CapturesTable,
          Capture,
          $$CapturesTableFilterComposer,
          $$CapturesTableOrderingComposer,
          $$CapturesTableAnnotationComposer,
          $$CapturesTableCreateCompanionBuilder,
          $$CapturesTableUpdateCompanionBuilder,
          (Capture, $$CapturesTableReferences),
          Capture,
          PrefetchHooks Function({
            bool sampleId,
            bool readingsRefs,
            bool checksRefs,
          })
        > {
  $$CapturesTableTableManager(_$AppDatabase db, $CapturesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CapturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CapturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CapturesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sampleId = const Value.absent(),
                Value<String> phase = const Value.absent(),
                Value<String> photoPath = const Value.absent(),
                Value<String> photoSha256 = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<double> sharpness = const Value.absent(),
                Value<String> gateClass = const Value.absent(),
                Value<double> gateConfidence = const Value.absent(),
                Value<String> gateReason = const Value.absent(),
                Value<int> takenAt = const Value.absent(),
                Value<String?> supersededBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CapturesCompanion(
                id: id,
                sampleId: sampleId,
                phase: phase,
                photoPath: photoPath,
                photoSha256: photoSha256,
                width: width,
                height: height,
                sharpness: sharpness,
                gateClass: gateClass,
                gateConfidence: gateConfidence,
                gateReason: gateReason,
                takenAt: takenAt,
                supersededBy: supersededBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sampleId,
                required String phase,
                required String photoPath,
                required String photoSha256,
                required int width,
                required int height,
                required double sharpness,
                required String gateClass,
                required double gateConfidence,
                Value<String> gateReason = const Value.absent(),
                required int takenAt,
                Value<String?> supersededBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CapturesCompanion.insert(
                id: id,
                sampleId: sampleId,
                phase: phase,
                photoPath: photoPath,
                photoSha256: photoSha256,
                width: width,
                height: height,
                sharpness: sharpness,
                gateClass: gateClass,
                gateConfidence: gateConfidence,
                gateReason: gateReason,
                takenAt: takenAt,
                supersededBy: supersededBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CapturesTable, Capture>(table),
                  $$CapturesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sampleId = false, readingsRefs = false, checksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (readingsRefs) db.readings,
                    if (checksRefs) db.checks,
                  ],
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
                        if (sampleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sampleId,
                            referencedTable: $$CapturesTableReferences
                                ._sampleIdTable(db),
                            referencedColumn: $$CapturesTableReferences
                                ._sampleIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (readingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Capture,
                          $CapturesTable,
                          Reading,
                          $ReadingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CapturesTableReferences
                              ._readingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CapturesTableReferences(
                                db,
                                table,
                                p0,
                              ).readingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'capture_id',
                          typedResults: items,
                        ),
                      if (checksRefs)
                        await $_getPrefetchedDataByColumns<
                          Capture,
                          $CapturesTable,
                          Check,
                          $ChecksTable
                        >(
                          currentTable: table,
                          referencedTable: $$CapturesTableReferences
                              ._checksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CapturesTableReferences(
                                db,
                                table,
                                p0,
                              ).checksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'capture_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CapturesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CapturesTable,
      Capture,
      $$CapturesTableFilterComposer,
      $$CapturesTableOrderingComposer,
      $$CapturesTableAnnotationComposer,
      $$CapturesTableCreateCompanionBuilder,
      $$CapturesTableUpdateCompanionBuilder,
      (Capture, $$CapturesTableReferences),
      Capture,
      PrefetchHooks Function({
        bool sampleId,
        bool readingsRefs,
        bool checksRefs,
      })
    >;
typedef $$ReadingsTableCreateCompanionBuilder = ReadingsCompanion Function({
  required String id,
  required String captureId,
  required String engine,
  required String engineVersion,
  required String rawText,
  Value<String?> bottleCode,
  Value<String?> labelCode,
  required double confidence,
  required int durationMs,
  Value<String?> error,
  Value<int> rowid,
});
typedef $$ReadingsTableUpdateCompanionBuilder = ReadingsCompanion Function({
  Value<String> id,
  Value<String> captureId,
  Value<String> engine,
  Value<String> engineVersion,
  Value<String> rawText,
  Value<String?> bottleCode,
  Value<String?> labelCode,
  Value<double> confidence,
  Value<int> durationMs,
  Value<String?> error,
  Value<int> rowid,
});

final class $$ReadingsTableReferences
    extends BaseReferences<_$AppDatabase, $ReadingsTable, Reading> {
  $$ReadingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CapturesTable _captureIdTable(_$AppDatabase db) =>
      db.captures.createAlias('readings__capture_id__captures__id');

  $$CapturesTableProcessedTableManager get captureId {
    final $_column = $_itemColumn<String>('capture_id')!;

    final manager = $$CapturesTableTableManager(
      $_db,
      $_db.captures,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_captureIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ChecksTable, List<Check>> _checksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.checks,
    aliasName: 'readings__id__checks__reading_id',
  );

  $$ChecksTableProcessedTableManager get checksRefs {
    final manager = $$ChecksTableTableManager(
      $_db,
      $_db.checks,
    ).filter((f) => f.readingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_checksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReadingsTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingsTable> {
  $$ReadingsTableFilterComposer({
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

  ColumnFilters<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bottleCode => $composableBuilder(
    column: $table.bottleCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelCode => $composableBuilder(
    column: $table.labelCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  $$CapturesTableFilterComposer get captureId {
    final $$CapturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.captureId,
      referencedTable: $db.captures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CapturesTableFilterComposer(
            $db: $db,
            $table: $db.captures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> checksRefs(
    Expression<bool> Function($$ChecksTableFilterComposer f) f,
  ) {
    final $$ChecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checks,
      getReferencedColumn: (t) => t.readingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecksTableFilterComposer(
            $db: $db,
            $table: $db.checks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReadingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingsTable> {
  $$ReadingsTableOrderingComposer({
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

  ColumnOrderings<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bottleCode => $composableBuilder(
    column: $table.bottleCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelCode => $composableBuilder(
    column: $table.labelCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  $$CapturesTableOrderingComposer get captureId {
    final $$CapturesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.captureId,
      referencedTable: $db.captures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CapturesTableOrderingComposer(
            $db: $db,
            $table: $db.captures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingsTable> {
  $$ReadingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get engine =>
      $composableBuilder(column: $table.engine, builder: (column) => column);

  GeneratedColumn<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<String> get bottleCode => $composableBuilder(
    column: $table.bottleCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get labelCode =>
      $composableBuilder(column: $table.labelCode, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  $$CapturesTableAnnotationComposer get captureId {
    final $$CapturesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.captureId,
      referencedTable: $db.captures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CapturesTableAnnotationComposer(
            $db: $db,
            $table: $db.captures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> checksRefs<T extends Object>(
    Expression<T> Function($$ChecksTableAnnotationComposer a) f,
  ) {
    final $$ChecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checks,
      getReferencedColumn: (t) => t.readingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecksTableAnnotationComposer(
            $db: $db,
            $table: $db.checks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReadingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingsTable,
          Reading,
          $$ReadingsTableFilterComposer,
          $$ReadingsTableOrderingComposer,
          $$ReadingsTableAnnotationComposer,
          $$ReadingsTableCreateCompanionBuilder,
          $$ReadingsTableUpdateCompanionBuilder,
          (Reading, $$ReadingsTableReferences),
          Reading,
          PrefetchHooks Function({bool captureId, bool checksRefs})
        > {
  $$ReadingsTableTableManager(_$AppDatabase db, $ReadingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> captureId = const Value.absent(),
                Value<String> engine = const Value.absent(),
                Value<String> engineVersion = const Value.absent(),
                Value<String> rawText = const Value.absent(),
                Value<String?> bottleCode = const Value.absent(),
                Value<String?> labelCode = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingsCompanion(
                id: id,
                captureId: captureId,
                engine: engine,
                engineVersion: engineVersion,
                rawText: rawText,
                bottleCode: bottleCode,
                labelCode: labelCode,
                confidence: confidence,
                durationMs: durationMs,
                error: error,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String captureId,
                required String engine,
                required String engineVersion,
                required String rawText,
                Value<String?> bottleCode = const Value.absent(),
                Value<String?> labelCode = const Value.absent(),
                required double confidence,
                required int durationMs,
                Value<String?> error = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingsCompanion.insert(
                id: id,
                captureId: captureId,
                engine: engine,
                engineVersion: engineVersion,
                rawText: rawText,
                bottleCode: bottleCode,
                labelCode: labelCode,
                confidence: confidence,
                durationMs: durationMs,
                error: error,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingsTable, Reading>(table),
                  $$ReadingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({captureId = false, checksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (checksRefs) db.checks],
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
                    if (captureId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.captureId,
                        referencedTable: $$ReadingsTableReferences
                            ._captureIdTable(db),
                        referencedColumn: $$ReadingsTableReferences
                            ._captureIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (checksRefs)
                    await $_getPrefetchedDataByColumns<
                      Reading,
                      $ReadingsTable,
                      Check,
                      $ChecksTable
                    >(
                      currentTable: table,
                      referencedTable: $$ReadingsTableReferences
                          ._checksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ReadingsTableReferences(db, table, p0).checksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'reading_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ReadingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingsTable,
      Reading,
      $$ReadingsTableFilterComposer,
      $$ReadingsTableOrderingComposer,
      $$ReadingsTableAnnotationComposer,
      $$ReadingsTableCreateCompanionBuilder,
      $$ReadingsTableUpdateCompanionBuilder,
      (Reading, $$ReadingsTableReferences),
      Reading,
      PrefetchHooks Function({bool captureId, bool checksRefs})
    >;
typedef $$ChecksTableCreateCompanionBuilder = ChecksCompanion Function({
  required String id,
  required String sampleId,
  required String phase,
  required String expectedBottle,
  required String expectedLabel,
  Value<String?> seenBottle,
  Value<String?> seenLabel,
  required String result,
  required String readingId,
  required String captureId,
  required String ruleVersion,
  required int createdAt,
  Value<String?> supersededBy,
  Value<int> rowid,
});
typedef $$ChecksTableUpdateCompanionBuilder = ChecksCompanion Function({
  Value<String> id,
  Value<String> sampleId,
  Value<String> phase,
  Value<String> expectedBottle,
  Value<String> expectedLabel,
  Value<String?> seenBottle,
  Value<String?> seenLabel,
  Value<String> result,
  Value<String> readingId,
  Value<String> captureId,
  Value<String> ruleVersion,
  Value<int> createdAt,
  Value<String?> supersededBy,
  Value<int> rowid,
});

final class $$ChecksTableReferences
    extends BaseReferences<_$AppDatabase, $ChecksTable, Check> {
  $$ChecksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SamplesTable _sampleIdTable(_$AppDatabase db) =>
      db.samples.createAlias('checks__sample_id__samples__id');

  $$SamplesTableProcessedTableManager get sampleId {
    final $_column = $_itemColumn<String>('sample_id')!;

    final manager = $$SamplesTableTableManager(
      $_db,
      $_db.samples,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sampleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ReadingsTable _readingIdTable(_$AppDatabase db) =>
      db.readings.createAlias('checks__reading_id__readings__id');

  $$ReadingsTableProcessedTableManager get readingId {
    final $_column = $_itemColumn<String>('reading_id')!;

    final manager = $$ReadingsTableTableManager(
      $_db,
      $_db.readings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_readingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CapturesTable _captureIdTable(_$AppDatabase db) =>
      db.captures.createAlias('checks__capture_id__captures__id');

  $$CapturesTableProcessedTableManager get captureId {
    final $_column = $_itemColumn<String>('capture_id')!;

    final manager = $$CapturesTableTableManager(
      $_db,
      $_db.captures,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_captureIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChecksTableFilterComposer
    extends Composer<_$AppDatabase, $ChecksTable> {
  $$ChecksTableFilterComposer({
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

  ColumnFilters<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expectedBottle => $composableBuilder(
    column: $table.expectedBottle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expectedLabel => $composableBuilder(
    column: $table.expectedLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seenBottle => $composableBuilder(
    column: $table.seenBottle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seenLabel => $composableBuilder(
    column: $table.seenLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supersededBy => $composableBuilder(
    column: $table.supersededBy,
    builder: (column) => ColumnFilters(column),
  );

  $$SamplesTableFilterComposer get sampleId {
    final $$SamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableFilterComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ReadingsTableFilterComposer get readingId {
    final $$ReadingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.readingId,
      referencedTable: $db.readings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingsTableFilterComposer(
            $db: $db,
            $table: $db.readings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CapturesTableFilterComposer get captureId {
    final $$CapturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.captureId,
      referencedTable: $db.captures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CapturesTableFilterComposer(
            $db: $db,
            $table: $db.captures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecksTableOrderingComposer
    extends Composer<_$AppDatabase, $ChecksTable> {
  $$ChecksTableOrderingComposer({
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

  ColumnOrderings<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expectedBottle => $composableBuilder(
    column: $table.expectedBottle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expectedLabel => $composableBuilder(
    column: $table.expectedLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seenBottle => $composableBuilder(
    column: $table.seenBottle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seenLabel => $composableBuilder(
    column: $table.seenLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supersededBy => $composableBuilder(
    column: $table.supersededBy,
    builder: (column) => ColumnOrderings(column),
  );

  $$SamplesTableOrderingComposer get sampleId {
    final $$SamplesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableOrderingComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ReadingsTableOrderingComposer get readingId {
    final $$ReadingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.readingId,
      referencedTable: $db.readings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingsTableOrderingComposer(
            $db: $db,
            $table: $db.readings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CapturesTableOrderingComposer get captureId {
    final $$CapturesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.captureId,
      referencedTable: $db.captures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CapturesTableOrderingComposer(
            $db: $db,
            $table: $db.captures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChecksTable> {
  $$ChecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<String> get expectedBottle => $composableBuilder(
    column: $table.expectedBottle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expectedLabel => $composableBuilder(
    column: $table.expectedLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get seenBottle => $composableBuilder(
    column: $table.seenBottle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get seenLabel =>
      $composableBuilder(column: $table.seenLabel, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<String> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get supersededBy => $composableBuilder(
    column: $table.supersededBy,
    builder: (column) => column,
  );

  $$SamplesTableAnnotationComposer get sampleId {
    final $$SamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ReadingsTableAnnotationComposer get readingId {
    final $$ReadingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.readingId,
      referencedTable: $db.readings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingsTableAnnotationComposer(
            $db: $db,
            $table: $db.readings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CapturesTableAnnotationComposer get captureId {
    final $$CapturesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.captureId,
      referencedTable: $db.captures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CapturesTableAnnotationComposer(
            $db: $db,
            $table: $db.captures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChecksTable,
          Check,
          $$ChecksTableFilterComposer,
          $$ChecksTableOrderingComposer,
          $$ChecksTableAnnotationComposer,
          $$ChecksTableCreateCompanionBuilder,
          $$ChecksTableUpdateCompanionBuilder,
          (Check, $$ChecksTableReferences),
          Check,
          PrefetchHooks Function({
            bool sampleId,
            bool readingId,
            bool captureId,
          })
        > {
  $$ChecksTableTableManager(_$AppDatabase db, $ChecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sampleId = const Value.absent(),
                Value<String> phase = const Value.absent(),
                Value<String> expectedBottle = const Value.absent(),
                Value<String> expectedLabel = const Value.absent(),
                Value<String?> seenBottle = const Value.absent(),
                Value<String?> seenLabel = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<String> readingId = const Value.absent(),
                Value<String> captureId = const Value.absent(),
                Value<String> ruleVersion = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> supersededBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecksCompanion(
                id: id,
                sampleId: sampleId,
                phase: phase,
                expectedBottle: expectedBottle,
                expectedLabel: expectedLabel,
                seenBottle: seenBottle,
                seenLabel: seenLabel,
                result: result,
                readingId: readingId,
                captureId: captureId,
                ruleVersion: ruleVersion,
                createdAt: createdAt,
                supersededBy: supersededBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sampleId,
                required String phase,
                required String expectedBottle,
                required String expectedLabel,
                Value<String?> seenBottle = const Value.absent(),
                Value<String?> seenLabel = const Value.absent(),
                required String result,
                required String readingId,
                required String captureId,
                required String ruleVersion,
                required int createdAt,
                Value<String?> supersededBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecksCompanion.insert(
                id: id,
                sampleId: sampleId,
                phase: phase,
                expectedBottle: expectedBottle,
                expectedLabel: expectedLabel,
                seenBottle: seenBottle,
                seenLabel: seenLabel,
                result: result,
                readingId: readingId,
                captureId: captureId,
                ruleVersion: ruleVersion,
                createdAt: createdAt,
                supersededBy: supersededBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChecksTable, Check>(table),
                  $$ChecksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sampleId = false, readingId = false, captureId = false}) {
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
                        if (sampleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sampleId,
                            referencedTable: $$ChecksTableReferences
                                ._sampleIdTable(db),
                            referencedColumn: $$ChecksTableReferences
                                ._sampleIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (readingId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.readingId,
                            referencedTable: $$ChecksTableReferences
                                ._readingIdTable(db),
                            referencedColumn: $$ChecksTableReferences
                                ._readingIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (captureId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.captureId,
                            referencedTable: $$ChecksTableReferences
                                ._captureIdTable(db),
                            referencedColumn: $$ChecksTableReferences
                                ._captureIdTable(db)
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

typedef $$ChecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChecksTable,
      Check,
      $$ChecksTableFilterComposer,
      $$ChecksTableOrderingComposer,
      $$ChecksTableAnnotationComposer,
      $$ChecksTableCreateCompanionBuilder,
      $$ChecksTableUpdateCompanionBuilder,
      (Check, $$ChecksTableReferences),
      Check,
      PrefetchHooks Function({bool sampleId, bool readingId, bool captureId})
    >;
typedef $$DecisionsTableCreateCompanionBuilder = DecisionsCompanion Function({
  required String id,
  required String scope,
  required String batchId,
  Value<String?> sampleId,
  required String kind,
  required String actor,
  required String reason,
  required int createdAt,
  Value<String?> supersedesId,
  Value<int> rowid,
});
typedef $$DecisionsTableUpdateCompanionBuilder = DecisionsCompanion Function({
  Value<String> id,
  Value<String> scope,
  Value<String> batchId,
  Value<String?> sampleId,
  Value<String> kind,
  Value<String> actor,
  Value<String> reason,
  Value<int> createdAt,
  Value<String?> supersedesId,
  Value<int> rowid,
});

final class $$DecisionsTableReferences
    extends BaseReferences<_$AppDatabase, $DecisionsTable, Decision> {
  $$DecisionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BatchesTable _batchIdTable(_$AppDatabase db) =>
      db.batches.createAlias('decisions__batch_id__batches__id');

  $$BatchesTableProcessedTableManager get batchId {
    final $_column = $_itemColumn<String>('batch_id')!;

    final manager = $$BatchesTableTableManager(
      $_db,
      $_db.batches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_batchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SamplesTable _sampleIdTable(_$AppDatabase db) =>
      db.samples.createAlias('decisions__sample_id__samples__id');

  $$SamplesTableProcessedTableManager? get sampleId {
    final $_column = $_itemColumn<String>('sample_id');
    if ($_column == null) return null;
    final manager = $$SamplesTableTableManager(
      $_db,
      $_db.samples,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sampleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DecisionsTableFilterComposer
    extends Composer<_$AppDatabase, $DecisionsTable> {
  $$DecisionsTableFilterComposer({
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

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actor => $composableBuilder(
    column: $table.actor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supersedesId => $composableBuilder(
    column: $table.supersedesId,
    builder: (column) => ColumnFilters(column),
  );

  $$BatchesTableFilterComposer get batchId {
    final $$BatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.batches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BatchesTableFilterComposer(
            $db: $db,
            $table: $db.batches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SamplesTableFilterComposer get sampleId {
    final $$SamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableFilterComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DecisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DecisionsTable> {
  $$DecisionsTableOrderingComposer({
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

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actor => $composableBuilder(
    column: $table.actor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supersedesId => $composableBuilder(
    column: $table.supersedesId,
    builder: (column) => ColumnOrderings(column),
  );

  $$BatchesTableOrderingComposer get batchId {
    final $$BatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.batches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BatchesTableOrderingComposer(
            $db: $db,
            $table: $db.batches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SamplesTableOrderingComposer get sampleId {
    final $$SamplesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableOrderingComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DecisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DecisionsTable> {
  $$DecisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get actor =>
      $composableBuilder(column: $table.actor, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get supersedesId => $composableBuilder(
    column: $table.supersedesId,
    builder: (column) => column,
  );

  $$BatchesTableAnnotationComposer get batchId {
    final $$BatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.batches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.batches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SamplesTableAnnotationComposer get sampleId {
    final $$SamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DecisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DecisionsTable,
          Decision,
          $$DecisionsTableFilterComposer,
          $$DecisionsTableOrderingComposer,
          $$DecisionsTableAnnotationComposer,
          $$DecisionsTableCreateCompanionBuilder,
          $$DecisionsTableUpdateCompanionBuilder,
          (Decision, $$DecisionsTableReferences),
          Decision,
          PrefetchHooks Function({bool batchId, bool sampleId})
        > {
  $$DecisionsTableTableManager(_$AppDatabase db, $DecisionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DecisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DecisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DecisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<String> batchId = const Value.absent(),
                Value<String?> sampleId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> actor = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> supersedesId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DecisionsCompanion(
                id: id,
                scope: scope,
                batchId: batchId,
                sampleId: sampleId,
                kind: kind,
                actor: actor,
                reason: reason,
                createdAt: createdAt,
                supersedesId: supersedesId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String scope,
                required String batchId,
                Value<String?> sampleId = const Value.absent(),
                required String kind,
                required String actor,
                required String reason,
                required int createdAt,
                Value<String?> supersedesId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DecisionsCompanion.insert(
                id: id,
                scope: scope,
                batchId: batchId,
                sampleId: sampleId,
                kind: kind,
                actor: actor,
                reason: reason,
                createdAt: createdAt,
                supersedesId: supersedesId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DecisionsTable, Decision>(table),
                  $$DecisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({batchId = false, sampleId = false}) {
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
                    if (batchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.batchId,
                        referencedTable: $$DecisionsTableReferences
                            ._batchIdTable(db),
                        referencedColumn: $$DecisionsTableReferences
                            ._batchIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (sampleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sampleId,
                        referencedTable: $$DecisionsTableReferences
                            ._sampleIdTable(db),
                        referencedColumn: $$DecisionsTableReferences
                            ._sampleIdTable(db)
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

typedef $$DecisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DecisionsTable,
      Decision,
      $$DecisionsTableFilterComposer,
      $$DecisionsTableOrderingComposer,
      $$DecisionsTableAnnotationComposer,
      $$DecisionsTableCreateCompanionBuilder,
      $$DecisionsTableUpdateCompanionBuilder,
      (Decision, $$DecisionsTableReferences),
      Decision,
      PrefetchHooks Function({bool batchId, bool sampleId})
    >;
typedef $$EventsTableCreateCompanionBuilder = EventsCompanion Function({
  required String id,
  required String batchId,
  Value<String?> sampleId,
  required String kind,
  required String payloadJson,
  required int at,
  Value<int?> durationMs,
  Value<int> rowid,
});
typedef $$EventsTableUpdateCompanionBuilder = EventsCompanion Function({
  Value<String> id,
  Value<String> batchId,
  Value<String?> sampleId,
  Value<String> kind,
  Value<String> payloadJson,
  Value<int> at,
  Value<int?> durationMs,
  Value<int> rowid,
});

final class $$EventsTableReferences
    extends BaseReferences<_$AppDatabase, $EventsTable, Event> {
  $$EventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BatchesTable _batchIdTable(_$AppDatabase db) =>
      db.batches.createAlias('events__batch_id__batches__id');

  $$BatchesTableProcessedTableManager get batchId {
    final $_column = $_itemColumn<String>('batch_id')!;

    final manager = $$BatchesTableTableManager(
      $_db,
      $_db.batches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_batchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SamplesTable _sampleIdTable(_$AppDatabase db) =>
      db.samples.createAlias('events__sample_id__samples__id');

  $$SamplesTableProcessedTableManager? get sampleId {
    final $_column = $_itemColumn<String>('sample_id');
    if ($_column == null) return null;
    final manager = $$SamplesTableTableManager(
      $_db,
      $_db.samples,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sampleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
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

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  $$BatchesTableFilterComposer get batchId {
    final $$BatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.batches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BatchesTableFilterComposer(
            $db: $db,
            $table: $db.batches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SamplesTableFilterComposer get sampleId {
    final $$SamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableFilterComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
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

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$BatchesTableOrderingComposer get batchId {
    final $$BatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.batches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BatchesTableOrderingComposer(
            $db: $db,
            $table: $db.batches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SamplesTableOrderingComposer get sampleId {
    final $$SamplesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableOrderingComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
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

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  $$BatchesTableAnnotationComposer get batchId {
    final $$BatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.batches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.batches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SamplesTableAnnotationComposer get sampleId {
    final $$SamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sampleId,
      referencedTable: $db.samples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.samples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventsTable,
          Event,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (Event, $$EventsTableReferences),
          Event,
          PrefetchHooks Function({bool batchId, bool sampleId})
        > {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> batchId = const Value.absent(),
                Value<String?> sampleId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                batchId: batchId,
                sampleId: sampleId,
                kind: kind,
                payloadJson: payloadJson,
                at: at,
                durationMs: durationMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String batchId,
                Value<String?> sampleId = const Value.absent(),
                required String kind,
                required String payloadJson,
                required int at,
                Value<int?> durationMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventsCompanion.insert(
                id: id,
                batchId: batchId,
                sampleId: sampleId,
                kind: kind,
                payloadJson: payloadJson,
                at: at,
                durationMs: durationMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventsTable, Event>(table),
                  $$EventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({batchId = false, sampleId = false}) {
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
                    if (batchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.batchId,
                        referencedTable: $$EventsTableReferences._batchIdTable(
                          db,
                        ),
                        referencedColumn: $$EventsTableReferences
                            ._batchIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (sampleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sampleId,
                        referencedTable: $$EventsTableReferences._sampleIdTable(
                          db,
                        ),
                        referencedColumn: $$EventsTableReferences
                            ._sampleIdTable(db)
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

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventsTable,
      Event,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (Event, $$EventsTableReferences),
      Event,
      PrefetchHooks Function({bool batchId, bool sampleId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BatchesTableTableManager get batches =>
      $$BatchesTableTableManager(_db, _db.batches);
  $$SamplesTableTableManager get samples =>
      $$SamplesTableTableManager(_db, _db.samples);
  $$CapturesTableTableManager get captures =>
      $$CapturesTableTableManager(_db, _db.captures);
  $$ReadingsTableTableManager get readings =>
      $$ReadingsTableTableManager(_db, _db.readings);
  $$ChecksTableTableManager get checks =>
      $$ChecksTableTableManager(_db, _db.checks);
  $$DecisionsTableTableManager get decisions =>
      $$DecisionsTableTableManager(_db, _db.decisions);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
}
