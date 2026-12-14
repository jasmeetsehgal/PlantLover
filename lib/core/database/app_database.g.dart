// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PlantsTable extends Plants with TableInfo<$PlantsTable, PlantRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speciesIdMeta = const VerificationMeta(
    'speciesId',
  );
  @override
  late final GeneratedColumn<String> speciesId = GeneratedColumn<String>(
    'species_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    speciesId,
    photoPath,
    location,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plants';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlantRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('species_id')) {
      context.handle(
        _speciesIdMeta,
        speciesId.isAcceptableOrUnknown(data['species_id']!, _speciesIdMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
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
  PlantRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlantRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      speciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species_id'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlantsTable createAlias(String alias) {
    return $PlantsTable(attachedDatabase, alias);
  }
}

class PlantRow extends DataClass implements Insertable<PlantRow> {
  final String id;
  final String displayName;
  final String? speciesId;
  final String? photoPath;
  final String location;
  final String? notes;
  final int createdAt;
  final int updatedAt;
  const PlantRow({
    required this.id,
    required this.displayName,
    this.speciesId,
    this.photoPath,
    required this.location,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || speciesId != null) {
      map['species_id'] = Variable<String>(speciesId);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['location'] = Variable<String>(location);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  PlantsCompanion toCompanion(bool nullToAbsent) {
    return PlantsCompanion(
      id: Value(id),
      displayName: Value(displayName),
      speciesId: speciesId == null && nullToAbsent
          ? const Value.absent()
          : Value(speciesId),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      location: Value(location),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlantRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlantRow(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      speciesId: serializer.fromJson<String?>(json['speciesId']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      location: serializer.fromJson<String>(json['location']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'speciesId': serializer.toJson<String?>(speciesId),
      'photoPath': serializer.toJson<String?>(photoPath),
      'location': serializer.toJson<String>(location),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  PlantRow copyWith({
    String? id,
    String? displayName,
    Value<String?> speciesId = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    String? location,
    Value<String?> notes = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => PlantRow(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    speciesId: speciesId.present ? speciesId.value : this.speciesId,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    location: location ?? this.location,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlantRow copyWithCompanion(PlantsCompanion data) {
    return PlantRow(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      speciesId: data.speciesId.present ? data.speciesId.value : this.speciesId,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      location: data.location.present ? data.location.value : this.location,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlantRow(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('speciesId: $speciesId, ')
          ..write('photoPath: $photoPath, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    speciesId,
    photoPath,
    location,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlantRow &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.speciesId == this.speciesId &&
          other.photoPath == this.photoPath &&
          other.location == this.location &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PlantsCompanion extends UpdateCompanion<PlantRow> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String?> speciesId;
  final Value<String?> photoPath;
  final Value<String> location;
  final Value<String?> notes;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const PlantsCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.speciesId = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.location = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlantsCompanion.insert({
    required String id,
    required String displayName,
    this.speciesId = const Value.absent(),
    this.photoPath = const Value.absent(),
    required String location,
    this.notes = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       location = Value(location),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PlantRow> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? speciesId,
    Expression<String>? photoPath,
    Expression<String>? location,
    Expression<String>? notes,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (speciesId != null) 'species_id': speciesId,
      if (photoPath != null) 'photo_path': photoPath,
      if (location != null) 'location': location,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlantsCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String?>? speciesId,
    Value<String?>? photoPath,
    Value<String>? location,
    Value<String?>? notes,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlantsCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      speciesId: speciesId ?? this.speciesId,
      photoPath: photoPath ?? this.photoPath,
      location: location ?? this.location,
      notes: notes ?? this.notes,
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
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (speciesId.present) {
      map['species_id'] = Variable<String>(speciesId.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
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
    return (StringBuffer('PlantsCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('speciesId: $speciesId, ')
          ..write('photoPath: $photoPath, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlantPhotosTable extends PlantPhotos
    with TableInfo<$PlantPhotosTable, PlantPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlantPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plantIdMeta = const VerificationMeta(
    'plantId',
  );
  @override
  late final GeneratedColumn<String> plantId = GeneratedColumn<String>(
    'plant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plants (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _plantNameSnapshotMeta = const VerificationMeta(
    'plantNameSnapshot',
  );
  @override
  late final GeneratedColumn<String> plantNameSnapshot =
      GeneratedColumn<String>(
        'plant_name_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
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
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _capturedAtMeta = const VerificationMeta(
    'capturedAt',
  );
  @override
  late final GeneratedColumn<int> capturedAt = GeneratedColumn<int>(
    'captured_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiIdentifiedNameMeta = const VerificationMeta(
    'aiIdentifiedName',
  );
  @override
  late final GeneratedColumn<String> aiIdentifiedName = GeneratedColumn<String>(
    'ai_identified_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiConfidenceMeta = const VerificationMeta(
    'aiConfidence',
  );
  @override
  late final GeneratedColumn<String> aiConfidence = GeneratedColumn<String>(
    'ai_confidence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiHealthSummaryMeta = const VerificationMeta(
    'aiHealthSummary',
  );
  @override
  late final GeneratedColumn<String> aiHealthSummary = GeneratedColumn<String>(
    'ai_health_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiPossibleIssuesMeta = const VerificationMeta(
    'aiPossibleIssues',
  );
  @override
  late final GeneratedColumn<String> aiPossibleIssues = GeneratedColumn<String>(
    'ai_possible_issues',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiCareSuggestionsMeta = const VerificationMeta(
    'aiCareSuggestions',
  );
  @override
  late final GeneratedColumn<String> aiCareSuggestions =
      GeneratedColumn<String>(
        'ai_care_suggestions',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _aiModelMeta = const VerificationMeta(
    'aiModel',
  );
  @override
  late final GeneratedColumn<String> aiModel = GeneratedColumn<String>(
    'ai_model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _analyzedAtMeta = const VerificationMeta(
    'analyzedAt',
  );
  @override
  late final GeneratedColumn<int> analyzedAt = GeneratedColumn<int>(
    'analyzed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    plantId,
    plantNameSnapshot,
    location,
    photoPath,
    sizeBytes,
    capturedAt,
    isArchived,
    archivedAt,
    aiIdentifiedName,
    aiConfidence,
    aiHealthSummary,
    aiPossibleIssues,
    aiCareSuggestions,
    aiModel,
    analyzedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plant_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlantPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plant_id')) {
      context.handle(
        _plantIdMeta,
        plantId.isAcceptableOrUnknown(data['plant_id']!, _plantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_plantIdMeta);
    }
    if (data.containsKey('plant_name_snapshot')) {
      context.handle(
        _plantNameSnapshotMeta,
        plantNameSnapshot.isAcceptableOrUnknown(
          data['plant_name_snapshot']!,
          _plantNameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plantNameSnapshotMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_photoPathMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('captured_at')) {
      context.handle(
        _capturedAtMeta,
        capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('ai_identified_name')) {
      context.handle(
        _aiIdentifiedNameMeta,
        aiIdentifiedName.isAcceptableOrUnknown(
          data['ai_identified_name']!,
          _aiIdentifiedNameMeta,
        ),
      );
    }
    if (data.containsKey('ai_confidence')) {
      context.handle(
        _aiConfidenceMeta,
        aiConfidence.isAcceptableOrUnknown(
          data['ai_confidence']!,
          _aiConfidenceMeta,
        ),
      );
    }
    if (data.containsKey('ai_health_summary')) {
      context.handle(
        _aiHealthSummaryMeta,
        aiHealthSummary.isAcceptableOrUnknown(
          data['ai_health_summary']!,
          _aiHealthSummaryMeta,
        ),
      );
    }
    if (data.containsKey('ai_possible_issues')) {
      context.handle(
        _aiPossibleIssuesMeta,
        aiPossibleIssues.isAcceptableOrUnknown(
          data['ai_possible_issues']!,
          _aiPossibleIssuesMeta,
        ),
      );
    }
    if (data.containsKey('ai_care_suggestions')) {
      context.handle(
        _aiCareSuggestionsMeta,
        aiCareSuggestions.isAcceptableOrUnknown(
          data['ai_care_suggestions']!,
          _aiCareSuggestionsMeta,
        ),
      );
    }
    if (data.containsKey('ai_model')) {
      context.handle(
        _aiModelMeta,
        aiModel.isAcceptableOrUnknown(data['ai_model']!, _aiModelMeta),
      );
    }
    if (data.containsKey('analyzed_at')) {
      context.handle(
        _analyzedAtMeta,
        analyzedAt.isAcceptableOrUnknown(data['analyzed_at']!, _analyzedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlantPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlantPhotoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      plantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plant_id'],
      )!,
      plantNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plant_name_snapshot'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      capturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}captured_at'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
      aiIdentifiedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_identified_name'],
      ),
      aiConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_confidence'],
      ),
      aiHealthSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_health_summary'],
      ),
      aiPossibleIssues: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_possible_issues'],
      ),
      aiCareSuggestions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_care_suggestions'],
      ),
      aiModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_model'],
      ),
      analyzedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}analyzed_at'],
      ),
    );
  }

  @override
  $PlantPhotosTable createAlias(String alias) {
    return $PlantPhotosTable(attachedDatabase, alias);
  }
}

class PlantPhotoRow extends DataClass implements Insertable<PlantPhotoRow> {
  final String id;
  final String plantId;
  final String plantNameSnapshot;
  final String location;
  final String photoPath;
  final int sizeBytes;
  final int capturedAt;
  final bool isArchived;
  final int? archivedAt;
  final String? aiIdentifiedName;
  final String? aiConfidence;
  final String? aiHealthSummary;
  final String? aiPossibleIssues;
  final String? aiCareSuggestions;
  final String? aiModel;
  final int? analyzedAt;
  const PlantPhotoRow({
    required this.id,
    required this.plantId,
    required this.plantNameSnapshot,
    required this.location,
    required this.photoPath,
    required this.sizeBytes,
    required this.capturedAt,
    required this.isArchived,
    this.archivedAt,
    this.aiIdentifiedName,
    this.aiConfidence,
    this.aiHealthSummary,
    this.aiPossibleIssues,
    this.aiCareSuggestions,
    this.aiModel,
    this.analyzedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plant_id'] = Variable<String>(plantId);
    map['plant_name_snapshot'] = Variable<String>(plantNameSnapshot);
    map['location'] = Variable<String>(location);
    map['photo_path'] = Variable<String>(photoPath);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['captured_at'] = Variable<int>(capturedAt);
    map['is_archived'] = Variable<bool>(isArchived);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    if (!nullToAbsent || aiIdentifiedName != null) {
      map['ai_identified_name'] = Variable<String>(aiIdentifiedName);
    }
    if (!nullToAbsent || aiConfidence != null) {
      map['ai_confidence'] = Variable<String>(aiConfidence);
    }
    if (!nullToAbsent || aiHealthSummary != null) {
      map['ai_health_summary'] = Variable<String>(aiHealthSummary);
    }
    if (!nullToAbsent || aiPossibleIssues != null) {
      map['ai_possible_issues'] = Variable<String>(aiPossibleIssues);
    }
    if (!nullToAbsent || aiCareSuggestions != null) {
      map['ai_care_suggestions'] = Variable<String>(aiCareSuggestions);
    }
    if (!nullToAbsent || aiModel != null) {
      map['ai_model'] = Variable<String>(aiModel);
    }
    if (!nullToAbsent || analyzedAt != null) {
      map['analyzed_at'] = Variable<int>(analyzedAt);
    }
    return map;
  }

  PlantPhotosCompanion toCompanion(bool nullToAbsent) {
    return PlantPhotosCompanion(
      id: Value(id),
      plantId: Value(plantId),
      plantNameSnapshot: Value(plantNameSnapshot),
      location: Value(location),
      photoPath: Value(photoPath),
      sizeBytes: Value(sizeBytes),
      capturedAt: Value(capturedAt),
      isArchived: Value(isArchived),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      aiIdentifiedName: aiIdentifiedName == null && nullToAbsent
          ? const Value.absent()
          : Value(aiIdentifiedName),
      aiConfidence: aiConfidence == null && nullToAbsent
          ? const Value.absent()
          : Value(aiConfidence),
      aiHealthSummary: aiHealthSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(aiHealthSummary),
      aiPossibleIssues: aiPossibleIssues == null && nullToAbsent
          ? const Value.absent()
          : Value(aiPossibleIssues),
      aiCareSuggestions: aiCareSuggestions == null && nullToAbsent
          ? const Value.absent()
          : Value(aiCareSuggestions),
      aiModel: aiModel == null && nullToAbsent
          ? const Value.absent()
          : Value(aiModel),
      analyzedAt: analyzedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(analyzedAt),
    );
  }

  factory PlantPhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlantPhotoRow(
      id: serializer.fromJson<String>(json['id']),
      plantId: serializer.fromJson<String>(json['plantId']),
      plantNameSnapshot: serializer.fromJson<String>(json['plantNameSnapshot']),
      location: serializer.fromJson<String>(json['location']),
      photoPath: serializer.fromJson<String>(json['photoPath']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      capturedAt: serializer.fromJson<int>(json['capturedAt']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      archivedAt: serializer.fromJson<int?>(json['archivedAt']),
      aiIdentifiedName: serializer.fromJson<String?>(json['aiIdentifiedName']),
      aiConfidence: serializer.fromJson<String?>(json['aiConfidence']),
      aiHealthSummary: serializer.fromJson<String?>(json['aiHealthSummary']),
      aiPossibleIssues: serializer.fromJson<String?>(json['aiPossibleIssues']),
      aiCareSuggestions: serializer.fromJson<String?>(
        json['aiCareSuggestions'],
      ),
      aiModel: serializer.fromJson<String?>(json['aiModel']),
      analyzedAt: serializer.fromJson<int?>(json['analyzedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'plantId': serializer.toJson<String>(plantId),
      'plantNameSnapshot': serializer.toJson<String>(plantNameSnapshot),
      'location': serializer.toJson<String>(location),
      'photoPath': serializer.toJson<String>(photoPath),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'capturedAt': serializer.toJson<int>(capturedAt),
      'isArchived': serializer.toJson<bool>(isArchived),
      'archivedAt': serializer.toJson<int?>(archivedAt),
      'aiIdentifiedName': serializer.toJson<String?>(aiIdentifiedName),
      'aiConfidence': serializer.toJson<String?>(aiConfidence),
      'aiHealthSummary': serializer.toJson<String?>(aiHealthSummary),
      'aiPossibleIssues': serializer.toJson<String?>(aiPossibleIssues),
      'aiCareSuggestions': serializer.toJson<String?>(aiCareSuggestions),
      'aiModel': serializer.toJson<String?>(aiModel),
      'analyzedAt': serializer.toJson<int?>(analyzedAt),
    };
  }

  PlantPhotoRow copyWith({
    String? id,
    String? plantId,
    String? plantNameSnapshot,
    String? location,
    String? photoPath,
    int? sizeBytes,
    int? capturedAt,
    bool? isArchived,
    Value<int?> archivedAt = const Value.absent(),
    Value<String?> aiIdentifiedName = const Value.absent(),
    Value<String?> aiConfidence = const Value.absent(),
    Value<String?> aiHealthSummary = const Value.absent(),
    Value<String?> aiPossibleIssues = const Value.absent(),
    Value<String?> aiCareSuggestions = const Value.absent(),
    Value<String?> aiModel = const Value.absent(),
    Value<int?> analyzedAt = const Value.absent(),
  }) => PlantPhotoRow(
    id: id ?? this.id,
    plantId: plantId ?? this.plantId,
    plantNameSnapshot: plantNameSnapshot ?? this.plantNameSnapshot,
    location: location ?? this.location,
    photoPath: photoPath ?? this.photoPath,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    capturedAt: capturedAt ?? this.capturedAt,
    isArchived: isArchived ?? this.isArchived,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    aiIdentifiedName: aiIdentifiedName.present
        ? aiIdentifiedName.value
        : this.aiIdentifiedName,
    aiConfidence: aiConfidence.present ? aiConfidence.value : this.aiConfidence,
    aiHealthSummary: aiHealthSummary.present
        ? aiHealthSummary.value
        : this.aiHealthSummary,
    aiPossibleIssues: aiPossibleIssues.present
        ? aiPossibleIssues.value
        : this.aiPossibleIssues,
    aiCareSuggestions: aiCareSuggestions.present
        ? aiCareSuggestions.value
        : this.aiCareSuggestions,
    aiModel: aiModel.present ? aiModel.value : this.aiModel,
    analyzedAt: analyzedAt.present ? analyzedAt.value : this.analyzedAt,
  );
  PlantPhotoRow copyWithCompanion(PlantPhotosCompanion data) {
    return PlantPhotoRow(
      id: data.id.present ? data.id.value : this.id,
      plantId: data.plantId.present ? data.plantId.value : this.plantId,
      plantNameSnapshot: data.plantNameSnapshot.present
          ? data.plantNameSnapshot.value
          : this.plantNameSnapshot,
      location: data.location.present ? data.location.value : this.location,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      aiIdentifiedName: data.aiIdentifiedName.present
          ? data.aiIdentifiedName.value
          : this.aiIdentifiedName,
      aiConfidence: data.aiConfidence.present
          ? data.aiConfidence.value
          : this.aiConfidence,
      aiHealthSummary: data.aiHealthSummary.present
          ? data.aiHealthSummary.value
          : this.aiHealthSummary,
      aiPossibleIssues: data.aiPossibleIssues.present
          ? data.aiPossibleIssues.value
          : this.aiPossibleIssues,
      aiCareSuggestions: data.aiCareSuggestions.present
          ? data.aiCareSuggestions.value
          : this.aiCareSuggestions,
      aiModel: data.aiModel.present ? data.aiModel.value : this.aiModel,
      analyzedAt: data.analyzedAt.present
          ? data.analyzedAt.value
          : this.analyzedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlantPhotoRow(')
          ..write('id: $id, ')
          ..write('plantId: $plantId, ')
          ..write('plantNameSnapshot: $plantNameSnapshot, ')
          ..write('location: $location, ')
          ..write('photoPath: $photoPath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('isArchived: $isArchived, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('aiIdentifiedName: $aiIdentifiedName, ')
          ..write('aiConfidence: $aiConfidence, ')
          ..write('aiHealthSummary: $aiHealthSummary, ')
          ..write('aiPossibleIssues: $aiPossibleIssues, ')
          ..write('aiCareSuggestions: $aiCareSuggestions, ')
          ..write('aiModel: $aiModel, ')
          ..write('analyzedAt: $analyzedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    plantId,
    plantNameSnapshot,
    location,
    photoPath,
    sizeBytes,
    capturedAt,
    isArchived,
    archivedAt,
    aiIdentifiedName,
    aiConfidence,
    aiHealthSummary,
    aiPossibleIssues,
    aiCareSuggestions,
    aiModel,
    analyzedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlantPhotoRow &&
          other.id == this.id &&
          other.plantId == this.plantId &&
          other.plantNameSnapshot == this.plantNameSnapshot &&
          other.location == this.location &&
          other.photoPath == this.photoPath &&
          other.sizeBytes == this.sizeBytes &&
          other.capturedAt == this.capturedAt &&
          other.isArchived == this.isArchived &&
          other.archivedAt == this.archivedAt &&
          other.aiIdentifiedName == this.aiIdentifiedName &&
          other.aiConfidence == this.aiConfidence &&
          other.aiHealthSummary == this.aiHealthSummary &&
          other.aiPossibleIssues == this.aiPossibleIssues &&
          other.aiCareSuggestions == this.aiCareSuggestions &&
          other.aiModel == this.aiModel &&
          other.analyzedAt == this.analyzedAt);
}

class PlantPhotosCompanion extends UpdateCompanion<PlantPhotoRow> {
  final Value<String> id;
  final Value<String> plantId;
  final Value<String> plantNameSnapshot;
  final Value<String> location;
  final Value<String> photoPath;
  final Value<int> sizeBytes;
  final Value<int> capturedAt;
  final Value<bool> isArchived;
  final Value<int?> archivedAt;
  final Value<String?> aiIdentifiedName;
  final Value<String?> aiConfidence;
  final Value<String?> aiHealthSummary;
  final Value<String?> aiPossibleIssues;
  final Value<String?> aiCareSuggestions;
  final Value<String?> aiModel;
  final Value<int?> analyzedAt;
  final Value<int> rowid;
  const PlantPhotosCompanion({
    this.id = const Value.absent(),
    this.plantId = const Value.absent(),
    this.plantNameSnapshot = const Value.absent(),
    this.location = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.aiIdentifiedName = const Value.absent(),
    this.aiConfidence = const Value.absent(),
    this.aiHealthSummary = const Value.absent(),
    this.aiPossibleIssues = const Value.absent(),
    this.aiCareSuggestions = const Value.absent(),
    this.aiModel = const Value.absent(),
    this.analyzedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlantPhotosCompanion.insert({
    required String id,
    required String plantId,
    required String plantNameSnapshot,
    required String location,
    required String photoPath,
    this.sizeBytes = const Value.absent(),
    required int capturedAt,
    this.isArchived = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.aiIdentifiedName = const Value.absent(),
    this.aiConfidence = const Value.absent(),
    this.aiHealthSummary = const Value.absent(),
    this.aiPossibleIssues = const Value.absent(),
    this.aiCareSuggestions = const Value.absent(),
    this.aiModel = const Value.absent(),
    this.analyzedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       plantId = Value(plantId),
       plantNameSnapshot = Value(plantNameSnapshot),
       location = Value(location),
       photoPath = Value(photoPath),
       capturedAt = Value(capturedAt);
  static Insertable<PlantPhotoRow> custom({
    Expression<String>? id,
    Expression<String>? plantId,
    Expression<String>? plantNameSnapshot,
    Expression<String>? location,
    Expression<String>? photoPath,
    Expression<int>? sizeBytes,
    Expression<int>? capturedAt,
    Expression<bool>? isArchived,
    Expression<int>? archivedAt,
    Expression<String>? aiIdentifiedName,
    Expression<String>? aiConfidence,
    Expression<String>? aiHealthSummary,
    Expression<String>? aiPossibleIssues,
    Expression<String>? aiCareSuggestions,
    Expression<String>? aiModel,
    Expression<int>? analyzedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (plantId != null) 'plant_id': plantId,
      if (plantNameSnapshot != null) 'plant_name_snapshot': plantNameSnapshot,
      if (location != null) 'location': location,
      if (photoPath != null) 'photo_path': photoPath,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (isArchived != null) 'is_archived': isArchived,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (aiIdentifiedName != null) 'ai_identified_name': aiIdentifiedName,
      if (aiConfidence != null) 'ai_confidence': aiConfidence,
      if (aiHealthSummary != null) 'ai_health_summary': aiHealthSummary,
      if (aiPossibleIssues != null) 'ai_possible_issues': aiPossibleIssues,
      if (aiCareSuggestions != null) 'ai_care_suggestions': aiCareSuggestions,
      if (aiModel != null) 'ai_model': aiModel,
      if (analyzedAt != null) 'analyzed_at': analyzedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlantPhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? plantId,
    Value<String>? plantNameSnapshot,
    Value<String>? location,
    Value<String>? photoPath,
    Value<int>? sizeBytes,
    Value<int>? capturedAt,
    Value<bool>? isArchived,
    Value<int?>? archivedAt,
    Value<String?>? aiIdentifiedName,
    Value<String?>? aiConfidence,
    Value<String?>? aiHealthSummary,
    Value<String?>? aiPossibleIssues,
    Value<String?>? aiCareSuggestions,
    Value<String?>? aiModel,
    Value<int?>? analyzedAt,
    Value<int>? rowid,
  }) {
    return PlantPhotosCompanion(
      id: id ?? this.id,
      plantId: plantId ?? this.plantId,
      plantNameSnapshot: plantNameSnapshot ?? this.plantNameSnapshot,
      location: location ?? this.location,
      photoPath: photoPath ?? this.photoPath,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      capturedAt: capturedAt ?? this.capturedAt,
      isArchived: isArchived ?? this.isArchived,
      archivedAt: archivedAt ?? this.archivedAt,
      aiIdentifiedName: aiIdentifiedName ?? this.aiIdentifiedName,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      aiHealthSummary: aiHealthSummary ?? this.aiHealthSummary,
      aiPossibleIssues: aiPossibleIssues ?? this.aiPossibleIssues,
      aiCareSuggestions: aiCareSuggestions ?? this.aiCareSuggestions,
      aiModel: aiModel ?? this.aiModel,
      analyzedAt: analyzedAt ?? this.analyzedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (plantId.present) {
      map['plant_id'] = Variable<String>(plantId.value);
    }
    if (plantNameSnapshot.present) {
      map['plant_name_snapshot'] = Variable<String>(plantNameSnapshot.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<int>(capturedAt.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (aiIdentifiedName.present) {
      map['ai_identified_name'] = Variable<String>(aiIdentifiedName.value);
    }
    if (aiConfidence.present) {
      map['ai_confidence'] = Variable<String>(aiConfidence.value);
    }
    if (aiHealthSummary.present) {
      map['ai_health_summary'] = Variable<String>(aiHealthSummary.value);
    }
    if (aiPossibleIssues.present) {
      map['ai_possible_issues'] = Variable<String>(aiPossibleIssues.value);
    }
    if (aiCareSuggestions.present) {
      map['ai_care_suggestions'] = Variable<String>(aiCareSuggestions.value);
    }
    if (aiModel.present) {
      map['ai_model'] = Variable<String>(aiModel.value);
    }
    if (analyzedAt.present) {
      map['analyzed_at'] = Variable<int>(analyzedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlantPhotosCompanion(')
          ..write('id: $id, ')
          ..write('plantId: $plantId, ')
          ..write('plantNameSnapshot: $plantNameSnapshot, ')
          ..write('location: $location, ')
          ..write('photoPath: $photoPath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('isArchived: $isArchived, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('aiIdentifiedName: $aiIdentifiedName, ')
          ..write('aiConfidence: $aiConfidence, ')
          ..write('aiHealthSummary: $aiHealthSummary, ')
          ..write('aiPossibleIssues: $aiPossibleIssues, ')
          ..write('aiCareSuggestions: $aiCareSuggestions, ')
          ..write('aiModel: $aiModel, ')
          ..write('analyzedAt: $analyzedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CareTasksTable extends CareTasks
    with TableInfo<$CareTasksTable, CareTaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CareTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plantIdMeta = const VerificationMeta(
    'plantId',
  );
  @override
  late final GeneratedColumn<String> plantId = GeneratedColumn<String>(
    'plant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plants (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskTypeMeta = const VerificationMeta(
    'taskType',
  );
  @override
  late final GeneratedColumn<String> taskType = GeneratedColumn<String>(
    'task_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextDueAtMeta = const VerificationMeta(
    'nextDueAt',
  );
  @override
  late final GeneratedColumn<int> nextDueAt = GeneratedColumn<int>(
    'next_due_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    plantId,
    title,
    taskType,
    instructions,
    intervalDays,
    nextDueAt,
    reminderEnabled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'care_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<CareTaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plant_id')) {
      context.handle(
        _plantIdMeta,
        plantId.isAcceptableOrUnknown(data['plant_id']!, _plantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_plantIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('task_type')) {
      context.handle(
        _taskTypeMeta,
        taskType.isAcceptableOrUnknown(data['task_type']!, _taskTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_taskTypeMeta);
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('next_due_at')) {
      context.handle(
        _nextDueAtMeta,
        nextDueAt.isAcceptableOrUnknown(data['next_due_at']!, _nextDueAtMeta),
      );
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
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
  CareTaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CareTaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      plantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plant_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      taskType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_type'],
      )!,
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      ),
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      ),
      nextDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_due_at'],
      ),
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CareTasksTable createAlias(String alias) {
    return $CareTasksTable(attachedDatabase, alias);
  }
}

class CareTaskRow extends DataClass implements Insertable<CareTaskRow> {
  final String id;
  final String plantId;
  final String title;
  final String taskType;
  final String? instructions;
  final int? intervalDays;
  final int? nextDueAt;
  final bool reminderEnabled;
  final int createdAt;
  final int updatedAt;
  const CareTaskRow({
    required this.id,
    required this.plantId,
    required this.title,
    required this.taskType,
    this.instructions,
    this.intervalDays,
    this.nextDueAt,
    required this.reminderEnabled,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plant_id'] = Variable<String>(plantId);
    map['title'] = Variable<String>(title);
    map['task_type'] = Variable<String>(taskType);
    if (!nullToAbsent || instructions != null) {
      map['instructions'] = Variable<String>(instructions);
    }
    if (!nullToAbsent || intervalDays != null) {
      map['interval_days'] = Variable<int>(intervalDays);
    }
    if (!nullToAbsent || nextDueAt != null) {
      map['next_due_at'] = Variable<int>(nextDueAt);
    }
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CareTasksCompanion toCompanion(bool nullToAbsent) {
    return CareTasksCompanion(
      id: Value(id),
      plantId: Value(plantId),
      title: Value(title),
      taskType: Value(taskType),
      instructions: instructions == null && nullToAbsent
          ? const Value.absent()
          : Value(instructions),
      intervalDays: intervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalDays),
      nextDueAt: nextDueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDueAt),
      reminderEnabled: Value(reminderEnabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CareTaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CareTaskRow(
      id: serializer.fromJson<String>(json['id']),
      plantId: serializer.fromJson<String>(json['plantId']),
      title: serializer.fromJson<String>(json['title']),
      taskType: serializer.fromJson<String>(json['taskType']),
      instructions: serializer.fromJson<String?>(json['instructions']),
      intervalDays: serializer.fromJson<int?>(json['intervalDays']),
      nextDueAt: serializer.fromJson<int?>(json['nextDueAt']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'plantId': serializer.toJson<String>(plantId),
      'title': serializer.toJson<String>(title),
      'taskType': serializer.toJson<String>(taskType),
      'instructions': serializer.toJson<String?>(instructions),
      'intervalDays': serializer.toJson<int?>(intervalDays),
      'nextDueAt': serializer.toJson<int?>(nextDueAt),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  CareTaskRow copyWith({
    String? id,
    String? plantId,
    String? title,
    String? taskType,
    Value<String?> instructions = const Value.absent(),
    Value<int?> intervalDays = const Value.absent(),
    Value<int?> nextDueAt = const Value.absent(),
    bool? reminderEnabled,
    int? createdAt,
    int? updatedAt,
  }) => CareTaskRow(
    id: id ?? this.id,
    plantId: plantId ?? this.plantId,
    title: title ?? this.title,
    taskType: taskType ?? this.taskType,
    instructions: instructions.present ? instructions.value : this.instructions,
    intervalDays: intervalDays.present ? intervalDays.value : this.intervalDays,
    nextDueAt: nextDueAt.present ? nextDueAt.value : this.nextDueAt,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CareTaskRow copyWithCompanion(CareTasksCompanion data) {
    return CareTaskRow(
      id: data.id.present ? data.id.value : this.id,
      plantId: data.plantId.present ? data.plantId.value : this.plantId,
      title: data.title.present ? data.title.value : this.title,
      taskType: data.taskType.present ? data.taskType.value : this.taskType,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      nextDueAt: data.nextDueAt.present ? data.nextDueAt.value : this.nextDueAt,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CareTaskRow(')
          ..write('id: $id, ')
          ..write('plantId: $plantId, ')
          ..write('title: $title, ')
          ..write('taskType: $taskType, ')
          ..write('instructions: $instructions, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    plantId,
    title,
    taskType,
    instructions,
    intervalDays,
    nextDueAt,
    reminderEnabled,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CareTaskRow &&
          other.id == this.id &&
          other.plantId == this.plantId &&
          other.title == this.title &&
          other.taskType == this.taskType &&
          other.instructions == this.instructions &&
          other.intervalDays == this.intervalDays &&
          other.nextDueAt == this.nextDueAt &&
          other.reminderEnabled == this.reminderEnabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CareTasksCompanion extends UpdateCompanion<CareTaskRow> {
  final Value<String> id;
  final Value<String> plantId;
  final Value<String> title;
  final Value<String> taskType;
  final Value<String?> instructions;
  final Value<int?> intervalDays;
  final Value<int?> nextDueAt;
  final Value<bool> reminderEnabled;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const CareTasksCompanion({
    this.id = const Value.absent(),
    this.plantId = const Value.absent(),
    this.title = const Value.absent(),
    this.taskType = const Value.absent(),
    this.instructions = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.nextDueAt = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CareTasksCompanion.insert({
    required String id,
    required String plantId,
    required String title,
    required String taskType,
    this.instructions = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.nextDueAt = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       plantId = Value(plantId),
       title = Value(title),
       taskType = Value(taskType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CareTaskRow> custom({
    Expression<String>? id,
    Expression<String>? plantId,
    Expression<String>? title,
    Expression<String>? taskType,
    Expression<String>? instructions,
    Expression<int>? intervalDays,
    Expression<int>? nextDueAt,
    Expression<bool>? reminderEnabled,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (plantId != null) 'plant_id': plantId,
      if (title != null) 'title': title,
      if (taskType != null) 'task_type': taskType,
      if (instructions != null) 'instructions': instructions,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (nextDueAt != null) 'next_due_at': nextDueAt,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CareTasksCompanion copyWith({
    Value<String>? id,
    Value<String>? plantId,
    Value<String>? title,
    Value<String>? taskType,
    Value<String?>? instructions,
    Value<int?>? intervalDays,
    Value<int?>? nextDueAt,
    Value<bool>? reminderEnabled,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return CareTasksCompanion(
      id: id ?? this.id,
      plantId: plantId ?? this.plantId,
      title: title ?? this.title,
      taskType: taskType ?? this.taskType,
      instructions: instructions ?? this.instructions,
      intervalDays: intervalDays ?? this.intervalDays,
      nextDueAt: nextDueAt ?? this.nextDueAt,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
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
    if (plantId.present) {
      map['plant_id'] = Variable<String>(plantId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (taskType.present) {
      map['task_type'] = Variable<String>(taskType.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (nextDueAt.present) {
      map['next_due_at'] = Variable<int>(nextDueAt.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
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
    return (StringBuffer('CareTasksCompanion(')
          ..write('id: $id, ')
          ..write('plantId: $plantId, ')
          ..write('title: $title, ')
          ..write('taskType: $taskType, ')
          ..write('instructions: $instructions, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CareCompletionsTable extends CareCompletions
    with TableInfo<$CareCompletionsTable, CareCompletionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CareCompletionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES care_tasks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [id, taskId, completedAt, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'care_completions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CareCompletionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CareCompletionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CareCompletionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $CareCompletionsTable createAlias(String alias) {
    return $CareCompletionsTable(attachedDatabase, alias);
  }
}

class CareCompletionRow extends DataClass
    implements Insertable<CareCompletionRow> {
  final String id;
  final String taskId;
  final int completedAt;
  final String? note;
  const CareCompletionRow({
    required this.id,
    required this.taskId,
    required this.completedAt,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['task_id'] = Variable<String>(taskId);
    map['completed_at'] = Variable<int>(completedAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  CareCompletionsCompanion toCompanion(bool nullToAbsent) {
    return CareCompletionsCompanion(
      id: Value(id),
      taskId: Value(taskId),
      completedAt: Value(completedAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory CareCompletionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CareCompletionRow(
      id: serializer.fromJson<String>(json['id']),
      taskId: serializer.fromJson<String>(json['taskId']),
      completedAt: serializer.fromJson<int>(json['completedAt']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'taskId': serializer.toJson<String>(taskId),
      'completedAt': serializer.toJson<int>(completedAt),
      'note': serializer.toJson<String?>(note),
    };
  }

  CareCompletionRow copyWith({
    String? id,
    String? taskId,
    int? completedAt,
    Value<String?> note = const Value.absent(),
  }) => CareCompletionRow(
    id: id ?? this.id,
    taskId: taskId ?? this.taskId,
    completedAt: completedAt ?? this.completedAt,
    note: note.present ? note.value : this.note,
  );
  CareCompletionRow copyWithCompanion(CareCompletionsCompanion data) {
    return CareCompletionRow(
      id: data.id.present ? data.id.value : this.id,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CareCompletionRow(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('completedAt: $completedAt, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, taskId, completedAt, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CareCompletionRow &&
          other.id == this.id &&
          other.taskId == this.taskId &&
          other.completedAt == this.completedAt &&
          other.note == this.note);
}

class CareCompletionsCompanion extends UpdateCompanion<CareCompletionRow> {
  final Value<String> id;
  final Value<String> taskId;
  final Value<int> completedAt;
  final Value<String?> note;
  final Value<int> rowid;
  const CareCompletionsCompanion({
    this.id = const Value.absent(),
    this.taskId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CareCompletionsCompanion.insert({
    required String id,
    required String taskId,
    required int completedAt,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       taskId = Value(taskId),
       completedAt = Value(completedAt);
  static Insertable<CareCompletionRow> custom({
    Expression<String>? id,
    Expression<String>? taskId,
    Expression<int>? completedAt,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskId != null) 'task_id': taskId,
      if (completedAt != null) 'completed_at': completedAt,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CareCompletionsCompanion copyWith({
    Value<String>? id,
    Value<String>? taskId,
    Value<int>? completedAt,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return CareCompletionsCompanion(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      completedAt: completedAt ?? this.completedAt,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CareCompletionsCompanion(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('completedAt: $completedAt, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnlockedAchievementsTable extends UnlockedAchievements
    with TableInfo<$UnlockedAchievementsTable, UnlockedAchievementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnlockedAchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _achievementIdMeta = const VerificationMeta(
    'achievementId',
  );
  @override
  late final GeneratedColumn<String> achievementId = GeneratedColumn<String>(
    'achievement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<int> unlockedAt = GeneratedColumn<int>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [achievementId, unlockedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unlocked_achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnlockedAchievementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('achievement_id')) {
      context.handle(
        _achievementIdMeta,
        achievementId.isAcceptableOrUnknown(
          data['achievement_id']!,
          _achievementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {achievementId};
  @override
  UnlockedAchievementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnlockedAchievementRow(
      achievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achievement_id'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlocked_at'],
      )!,
    );
  }

  @override
  $UnlockedAchievementsTable createAlias(String alias) {
    return $UnlockedAchievementsTable(attachedDatabase, alias);
  }
}

class UnlockedAchievementRow extends DataClass
    implements Insertable<UnlockedAchievementRow> {
  final String achievementId;
  final int unlockedAt;
  const UnlockedAchievementRow({
    required this.achievementId,
    required this.unlockedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['achievement_id'] = Variable<String>(achievementId);
    map['unlocked_at'] = Variable<int>(unlockedAt);
    return map;
  }

  UnlockedAchievementsCompanion toCompanion(bool nullToAbsent) {
    return UnlockedAchievementsCompanion(
      achievementId: Value(achievementId),
      unlockedAt: Value(unlockedAt),
    );
  }

  factory UnlockedAchievementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnlockedAchievementRow(
      achievementId: serializer.fromJson<String>(json['achievementId']),
      unlockedAt: serializer.fromJson<int>(json['unlockedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'achievementId': serializer.toJson<String>(achievementId),
      'unlockedAt': serializer.toJson<int>(unlockedAt),
    };
  }

  UnlockedAchievementRow copyWith({String? achievementId, int? unlockedAt}) =>
      UnlockedAchievementRow(
        achievementId: achievementId ?? this.achievementId,
        unlockedAt: unlockedAt ?? this.unlockedAt,
      );
  UnlockedAchievementRow copyWithCompanion(UnlockedAchievementsCompanion data) {
    return UnlockedAchievementRow(
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnlockedAchievementRow(')
          ..write('achievementId: $achievementId, ')
          ..write('unlockedAt: $unlockedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(achievementId, unlockedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnlockedAchievementRow &&
          other.achievementId == this.achievementId &&
          other.unlockedAt == this.unlockedAt);
}

class UnlockedAchievementsCompanion
    extends UpdateCompanion<UnlockedAchievementRow> {
  final Value<String> achievementId;
  final Value<int> unlockedAt;
  final Value<int> rowid;
  const UnlockedAchievementsCompanion({
    this.achievementId = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnlockedAchievementsCompanion.insert({
    required String achievementId,
    required int unlockedAt,
    this.rowid = const Value.absent(),
  }) : achievementId = Value(achievementId),
       unlockedAt = Value(unlockedAt);
  static Insertable<UnlockedAchievementRow> custom({
    Expression<String>? achievementId,
    Expression<int>? unlockedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (achievementId != null) 'achievement_id': achievementId,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnlockedAchievementsCompanion copyWith({
    Value<String>? achievementId,
    Value<int>? unlockedAt,
    Value<int>? rowid,
  }) {
    return UnlockedAchievementsCompanion(
      achievementId: achievementId ?? this.achievementId,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (achievementId.present) {
      map['achievement_id'] = Variable<String>(achievementId.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<int>(unlockedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnlockedAchievementsCompanion(')
          ..write('achievementId: $achievementId, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindersEnabledMeta = const VerificationMeta(
    'remindersEnabled',
  );
  @override
  late final GeneratedColumn<bool> remindersEnabled = GeneratedColumn<bool>(
    'reminders_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminders_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    defaultValue: const Constant(9),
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
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _storageLimitMbMeta = const VerificationMeta(
    'storageLimitMb',
  );
  @override
  late final GeneratedColumn<int> storageLimitMb = GeneratedColumn<int>(
    'storage_limit_mb',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(500),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remindersEnabled,
    reminderHour,
    reminderMinute,
    storageLimitMb,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('reminders_enabled')) {
      context.handle(
        _remindersEnabledMeta,
        remindersEnabled.isAcceptableOrUnknown(
          data['reminders_enabled']!,
          _remindersEnabledMeta,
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
    if (data.containsKey('storage_limit_mb')) {
      context.handle(
        _storageLimitMbMeta,
        storageLimitMb.isAcceptableOrUnknown(
          data['storage_limit_mb']!,
          _storageLimitMbMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remindersEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminders_enabled'],
      )!,
      reminderHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_hour'],
      )!,
      reminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minute'],
      )!,
      storageLimitMb: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}storage_limit_mb'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;
  final int storageLimitMb;
  const AppSettingsRow({
    required this.id,
    required this.remindersEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    required this.storageLimitMb,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['reminders_enabled'] = Variable<bool>(remindersEnabled);
    map['reminder_hour'] = Variable<int>(reminderHour);
    map['reminder_minute'] = Variable<int>(reminderMinute);
    map['storage_limit_mb'] = Variable<int>(storageLimitMb);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      id: Value(id),
      remindersEnabled: Value(remindersEnabled),
      reminderHour: Value(reminderHour),
      reminderMinute: Value(reminderMinute),
      storageLimitMb: Value(storageLimitMb),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      remindersEnabled: serializer.fromJson<bool>(json['remindersEnabled']),
      reminderHour: serializer.fromJson<int>(json['reminderHour']),
      reminderMinute: serializer.fromJson<int>(json['reminderMinute']),
      storageLimitMb: serializer.fromJson<int>(json['storageLimitMb']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remindersEnabled': serializer.toJson<bool>(remindersEnabled),
      'reminderHour': serializer.toJson<int>(reminderHour),
      'reminderMinute': serializer.toJson<int>(reminderMinute),
      'storageLimitMb': serializer.toJson<int>(storageLimitMb),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    int? storageLimitMb,
  }) => AppSettingsRow(
    id: id ?? this.id,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    storageLimitMb: storageLimitMb ?? this.storageLimitMb,
  );
  AppSettingsRow copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      remindersEnabled: data.remindersEnabled.present
          ? data.remindersEnabled.value
          : this.remindersEnabled,
      reminderHour: data.reminderHour.present
          ? data.reminderHour.value
          : this.reminderHour,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
      storageLimitMb: data.storageLimitMb.present
          ? data.storageLimitMb.value
          : this.storageLimitMb,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('storageLimitMb: $storageLimitMb')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remindersEnabled,
    reminderHour,
    reminderMinute,
    storageLimitMb,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.remindersEnabled == this.remindersEnabled &&
          other.reminderHour == this.reminderHour &&
          other.reminderMinute == this.reminderMinute &&
          other.storageLimitMb == this.storageLimitMb);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<bool> remindersEnabled;
  final Value<int> reminderHour;
  final Value<int> reminderMinute;
  final Value<int> storageLimitMb;
  const AppSettingsTableCompanion({
    this.id = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.storageLimitMb = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.storageLimitMb = const Value.absent(),
  });
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<bool>? remindersEnabled,
    Expression<int>? reminderHour,
    Expression<int>? reminderMinute,
    Expression<int>? storageLimitMb,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remindersEnabled != null) 'reminders_enabled': remindersEnabled,
      if (reminderHour != null) 'reminder_hour': reminderHour,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
      if (storageLimitMb != null) 'storage_limit_mb': storageLimitMb,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<bool>? remindersEnabled,
    Value<int>? reminderHour,
    Value<int>? reminderMinute,
    Value<int>? storageLimitMb,
  }) {
    return AppSettingsTableCompanion(
      id: id ?? this.id,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      storageLimitMb: storageLimitMb ?? this.storageLimitMb,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remindersEnabled.present) {
      map['reminders_enabled'] = Variable<bool>(remindersEnabled.value);
    }
    if (reminderHour.present) {
      map['reminder_hour'] = Variable<int>(reminderHour.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    if (storageLimitMb.present) {
      map['storage_limit_mb'] = Variable<int>(storageLimitMb.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('storageLimitMb: $storageLimitMb')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PlantsTable plants = $PlantsTable(this);
  late final $PlantPhotosTable plantPhotos = $PlantPhotosTable(this);
  late final $CareTasksTable careTasks = $CareTasksTable(this);
  late final $CareCompletionsTable careCompletions = $CareCompletionsTable(
    this,
  );
  late final $UnlockedAchievementsTable unlockedAchievements =
      $UnlockedAchievementsTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final Index idxPlantPhotosPlantCaptured = Index(
    'idx_plant_photos_plant_captured',
    'CREATE INDEX idx_plant_photos_plant_captured ON plant_photos (plant_id, captured_at)',
  );
  late final Index idxPlantPhotosPlantLocation = Index(
    'idx_plant_photos_plant_location',
    'CREATE INDEX idx_plant_photos_plant_location ON plant_photos (plant_id, location)',
  );
  late final Index idxCareTasksPlantId = Index(
    'idx_care_tasks_plant_id',
    'CREATE INDEX idx_care_tasks_plant_id ON care_tasks (plant_id)',
  );
  late final Index idxCareTasksNextDueAt = Index(
    'idx_care_tasks_next_due_at',
    'CREATE INDEX idx_care_tasks_next_due_at ON care_tasks (next_due_at)',
  );
  late final Index idxCareCompletionsTaskCompleted = Index(
    'idx_care_completions_task_completed',
    'CREATE INDEX idx_care_completions_task_completed ON care_completions (task_id, completed_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    plants,
    plantPhotos,
    careTasks,
    careCompletions,
    unlockedAchievements,
    appSettingsTable,
    idxPlantPhotosPlantCaptured,
    idxPlantPhotosPlantLocation,
    idxCareTasksPlantId,
    idxCareTasksNextDueAt,
    idxCareCompletionsTaskCompleted,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plants',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plant_photos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plants',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('care_tasks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'care_tasks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('care_completions', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PlantsTableCreateCompanionBuilder = PlantsCompanion Function({
  required String id,
  required String displayName,
  Value<String?> speciesId,
  Value<String?> photoPath,
  required String location,
  Value<String?> notes,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$PlantsTableUpdateCompanionBuilder = PlantsCompanion Function({
  Value<String> id,
  Value<String> displayName,
  Value<String?> speciesId,
  Value<String?> photoPath,
  Value<String> location,
  Value<String?> notes,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$PlantsTableReferences
    extends BaseReferences<_$AppDatabase, $PlantsTable, PlantRow> {
  $$PlantsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlantPhotosTable, List<PlantPhotoRow>>
  _plantPhotosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.plantPhotos,
    aliasName: 'plants__id__plant_photos__plant_id',
  );

  $$PlantPhotosTableProcessedTableManager get plantPhotosRefs {
    final manager = $$PlantPhotosTableTableManager(
      $_db,
      $_db.plantPhotos,
    ).filter((f) => f.plantId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_plantPhotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CareTasksTable, List<CareTaskRow>>
  _careTasksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.careTasks,
    aliasName: 'plants__id__care_tasks__plant_id',
  );

  $$CareTasksTableProcessedTableManager get careTasksRefs {
    final manager = $$CareTasksTableTableManager(
      $_db,
      $_db.careTasks,
    ).filter((f) => f.plantId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_careTasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlantsTableFilterComposer
    extends Composer<_$AppDatabase, $PlantsTable> {
  $$PlantsTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get speciesId => $composableBuilder(
    column: $table.speciesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> plantPhotosRefs(
    Expression<bool> Function($$PlantPhotosTableFilterComposer f) f,
  ) {
    final $$PlantPhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plantPhotos,
      getReferencedColumn: (t) => t.plantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlantPhotosTableFilterComposer(
            $db: $db,
            $table: $db.plantPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> careTasksRefs(
    Expression<bool> Function($$CareTasksTableFilterComposer f) f,
  ) {
    final $$CareTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careTasks,
      getReferencedColumn: (t) => t.plantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareTasksTableFilterComposer(
            $db: $db,
            $table: $db.careTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlantsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlantsTable> {
  $$PlantsTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get speciesId => $composableBuilder(
    column: $table.speciesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlantsTable> {
  $$PlantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get speciesId =>
      $composableBuilder(column: $table.speciesId, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> plantPhotosRefs<T extends Object>(
    Expression<T> Function($$PlantPhotosTableAnnotationComposer a) f,
  ) {
    final $$PlantPhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plantPhotos,
      getReferencedColumn: (t) => t.plantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlantPhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.plantPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> careTasksRefs<T extends Object>(
    Expression<T> Function($$CareTasksTableAnnotationComposer a) f,
  ) {
    final $$CareTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careTasks,
      getReferencedColumn: (t) => t.plantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.careTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlantsTable,
          PlantRow,
          $$PlantsTableFilterComposer,
          $$PlantsTableOrderingComposer,
          $$PlantsTableAnnotationComposer,
          $$PlantsTableCreateCompanionBuilder,
          $$PlantsTableUpdateCompanionBuilder,
          (PlantRow, $$PlantsTableReferences),
          PlantRow,
          PrefetchHooks Function({bool plantPhotosRefs, bool careTasksRefs})
        > {
  $$PlantsTableTableManager(_$AppDatabase db, $PlantsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> speciesId = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlantsCompanion(
                id: id,
                displayName: displayName,
                speciesId: speciesId,
                photoPath: photoPath,
                location: location,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                Value<String?> speciesId = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                required String location,
                Value<String?> notes = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlantsCompanion.insert(
                id: id,
                displayName: displayName,
                speciesId: speciesId,
                photoPath: photoPath,
                location: location,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlantsTable, PlantRow>(table),
                  $$PlantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({plantPhotosRefs = false, careTasksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (plantPhotosRefs) db.plantPhotos,
                    if (careTasksRefs) db.careTasks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (plantPhotosRefs)
                        await $_getPrefetchedDataByColumns<
                          PlantRow,
                          $PlantsTable,
                          PlantPhotoRow,
                          $PlantPhotosTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlantsTableReferences
                              ._plantPhotosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlantsTableReferences(
                                db,
                                table,
                                p0,
                              ).plantPhotosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plant_id',
                          typedResults: items,
                        ),
                      if (careTasksRefs)
                        await $_getPrefetchedDataByColumns<
                          PlantRow,
                          $PlantsTable,
                          CareTaskRow,
                          $CareTasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlantsTableReferences
                              ._careTasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlantsTableReferences(
                                db,
                                table,
                                p0,
                              ).careTasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plant_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlantsTable,
      PlantRow,
      $$PlantsTableFilterComposer,
      $$PlantsTableOrderingComposer,
      $$PlantsTableAnnotationComposer,
      $$PlantsTableCreateCompanionBuilder,
      $$PlantsTableUpdateCompanionBuilder,
      (PlantRow, $$PlantsTableReferences),
      PlantRow,
      PrefetchHooks Function({bool plantPhotosRefs, bool careTasksRefs})
    >;
typedef $$PlantPhotosTableCreateCompanionBuilder =
    PlantPhotosCompanion Function({
      required String id,
      required String plantId,
      required String plantNameSnapshot,
      required String location,
      required String photoPath,
      Value<int> sizeBytes,
      required int capturedAt,
      Value<bool> isArchived,
      Value<int?> archivedAt,
      Value<String?> aiIdentifiedName,
      Value<String?> aiConfidence,
      Value<String?> aiHealthSummary,
      Value<String?> aiPossibleIssues,
      Value<String?> aiCareSuggestions,
      Value<String?> aiModel,
      Value<int?> analyzedAt,
      Value<int> rowid,
    });
typedef $$PlantPhotosTableUpdateCompanionBuilder =
    PlantPhotosCompanion Function({
      Value<String> id,
      Value<String> plantId,
      Value<String> plantNameSnapshot,
      Value<String> location,
      Value<String> photoPath,
      Value<int> sizeBytes,
      Value<int> capturedAt,
      Value<bool> isArchived,
      Value<int?> archivedAt,
      Value<String?> aiIdentifiedName,
      Value<String?> aiConfidence,
      Value<String?> aiHealthSummary,
      Value<String?> aiPossibleIssues,
      Value<String?> aiCareSuggestions,
      Value<String?> aiModel,
      Value<int?> analyzedAt,
      Value<int> rowid,
    });

final class $$PlantPhotosTableReferences
    extends BaseReferences<_$AppDatabase, $PlantPhotosTable, PlantPhotoRow> {
  $$PlantPhotosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlantsTable _plantIdTable(_$AppDatabase db) =>
      db.plants.createAlias('plant_photos__plant_id__plants__id');

  $$PlantsTableProcessedTableManager get plantId {
    final $_column = $_itemColumn<String>('plant_id')!;

    final manager = $$PlantsTableTableManager(
      $_db,
      $_db.plants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_plantIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlantPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $PlantPhotosTable> {
  $$PlantPhotosTableFilterComposer({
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

  ColumnFilters<String> get plantNameSnapshot => $composableBuilder(
    column: $table.plantNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiIdentifiedName => $composableBuilder(
    column: $table.aiIdentifiedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiConfidence => $composableBuilder(
    column: $table.aiConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiHealthSummary => $composableBuilder(
    column: $table.aiHealthSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiPossibleIssues => $composableBuilder(
    column: $table.aiPossibleIssues,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiCareSuggestions => $composableBuilder(
    column: $table.aiCareSuggestions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiModel => $composableBuilder(
    column: $table.aiModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get analyzedAt => $composableBuilder(
    column: $table.analyzedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlantsTableFilterComposer get plantId {
    final $$PlantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plantId,
      referencedTable: $db.plants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlantsTableFilterComposer(
            $db: $db,
            $table: $db.plants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlantPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $PlantPhotosTable> {
  $$PlantPhotosTableOrderingComposer({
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

  ColumnOrderings<String> get plantNameSnapshot => $composableBuilder(
    column: $table.plantNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiIdentifiedName => $composableBuilder(
    column: $table.aiIdentifiedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiConfidence => $composableBuilder(
    column: $table.aiConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiHealthSummary => $composableBuilder(
    column: $table.aiHealthSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiPossibleIssues => $composableBuilder(
    column: $table.aiPossibleIssues,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiCareSuggestions => $composableBuilder(
    column: $table.aiCareSuggestions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiModel => $composableBuilder(
    column: $table.aiModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get analyzedAt => $composableBuilder(
    column: $table.analyzedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlantsTableOrderingComposer get plantId {
    final $$PlantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plantId,
      referencedTable: $db.plants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlantsTableOrderingComposer(
            $db: $db,
            $table: $db.plants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlantPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlantPhotosTable> {
  $$PlantPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get plantNameSnapshot => $composableBuilder(
    column: $table.plantNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiIdentifiedName => $composableBuilder(
    column: $table.aiIdentifiedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiConfidence => $composableBuilder(
    column: $table.aiConfidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiHealthSummary => $composableBuilder(
    column: $table.aiHealthSummary,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiPossibleIssues => $composableBuilder(
    column: $table.aiPossibleIssues,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiCareSuggestions => $composableBuilder(
    column: $table.aiCareSuggestions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiModel =>
      $composableBuilder(column: $table.aiModel, builder: (column) => column);

  GeneratedColumn<int> get analyzedAt => $composableBuilder(
    column: $table.analyzedAt,
    builder: (column) => column,
  );

  $$PlantsTableAnnotationComposer get plantId {
    final $$PlantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plantId,
      referencedTable: $db.plants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlantsTableAnnotationComposer(
            $db: $db,
            $table: $db.plants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlantPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlantPhotosTable,
          PlantPhotoRow,
          $$PlantPhotosTableFilterComposer,
          $$PlantPhotosTableOrderingComposer,
          $$PlantPhotosTableAnnotationComposer,
          $$PlantPhotosTableCreateCompanionBuilder,
          $$PlantPhotosTableUpdateCompanionBuilder,
          (PlantPhotoRow, $$PlantPhotosTableReferences),
          PlantPhotoRow,
          PrefetchHooks Function({bool plantId})
        > {
  $$PlantPhotosTableTableManager(_$AppDatabase db, $PlantPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlantPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlantPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlantPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> plantId = const Value.absent(),
                Value<String> plantNameSnapshot = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> photoPath = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<int> capturedAt = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<String?> aiIdentifiedName = const Value.absent(),
                Value<String?> aiConfidence = const Value.absent(),
                Value<String?> aiHealthSummary = const Value.absent(),
                Value<String?> aiPossibleIssues = const Value.absent(),
                Value<String?> aiCareSuggestions = const Value.absent(),
                Value<String?> aiModel = const Value.absent(),
                Value<int?> analyzedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlantPhotosCompanion(
                id: id,
                plantId: plantId,
                plantNameSnapshot: plantNameSnapshot,
                location: location,
                photoPath: photoPath,
                sizeBytes: sizeBytes,
                capturedAt: capturedAt,
                isArchived: isArchived,
                archivedAt: archivedAt,
                aiIdentifiedName: aiIdentifiedName,
                aiConfidence: aiConfidence,
                aiHealthSummary: aiHealthSummary,
                aiPossibleIssues: aiPossibleIssues,
                aiCareSuggestions: aiCareSuggestions,
                aiModel: aiModel,
                analyzedAt: analyzedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String plantId,
                required String plantNameSnapshot,
                required String location,
                required String photoPath,
                Value<int> sizeBytes = const Value.absent(),
                required int capturedAt,
                Value<bool> isArchived = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<String?> aiIdentifiedName = const Value.absent(),
                Value<String?> aiConfidence = const Value.absent(),
                Value<String?> aiHealthSummary = const Value.absent(),
                Value<String?> aiPossibleIssues = const Value.absent(),
                Value<String?> aiCareSuggestions = const Value.absent(),
                Value<String?> aiModel = const Value.absent(),
                Value<int?> analyzedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlantPhotosCompanion.insert(
                id: id,
                plantId: plantId,
                plantNameSnapshot: plantNameSnapshot,
                location: location,
                photoPath: photoPath,
                sizeBytes: sizeBytes,
                capturedAt: capturedAt,
                isArchived: isArchived,
                archivedAt: archivedAt,
                aiIdentifiedName: aiIdentifiedName,
                aiConfidence: aiConfidence,
                aiHealthSummary: aiHealthSummary,
                aiPossibleIssues: aiPossibleIssues,
                aiCareSuggestions: aiCareSuggestions,
                aiModel: aiModel,
                analyzedAt: analyzedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlantPhotosTable, PlantPhotoRow>(table),
                  $$PlantPhotosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({plantId = false}) {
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
                    if (plantId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.plantId,
                        referencedTable: $$PlantPhotosTableReferences
                            ._plantIdTable(db),
                        referencedColumn: $$PlantPhotosTableReferences
                            ._plantIdTable(db)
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

typedef $$PlantPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlantPhotosTable,
      PlantPhotoRow,
      $$PlantPhotosTableFilterComposer,
      $$PlantPhotosTableOrderingComposer,
      $$PlantPhotosTableAnnotationComposer,
      $$PlantPhotosTableCreateCompanionBuilder,
      $$PlantPhotosTableUpdateCompanionBuilder,
      (PlantPhotoRow, $$PlantPhotosTableReferences),
      PlantPhotoRow,
      PrefetchHooks Function({bool plantId})
    >;
typedef $$CareTasksTableCreateCompanionBuilder = CareTasksCompanion Function({
  required String id,
  required String plantId,
  required String title,
  required String taskType,
  Value<String?> instructions,
  Value<int?> intervalDays,
  Value<int?> nextDueAt,
  Value<bool> reminderEnabled,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$CareTasksTableUpdateCompanionBuilder = CareTasksCompanion Function({
  Value<String> id,
  Value<String> plantId,
  Value<String> title,
  Value<String> taskType,
  Value<String?> instructions,
  Value<int?> intervalDays,
  Value<int?> nextDueAt,
  Value<bool> reminderEnabled,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$CareTasksTableReferences
    extends BaseReferences<_$AppDatabase, $CareTasksTable, CareTaskRow> {
  $$CareTasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlantsTable _plantIdTable(_$AppDatabase db) =>
      db.plants.createAlias('care_tasks__plant_id__plants__id');

  $$PlantsTableProcessedTableManager get plantId {
    final $_column = $_itemColumn<String>('plant_id')!;

    final manager = $$PlantsTableTableManager(
      $_db,
      $_db.plants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_plantIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CareCompletionsTable, List<CareCompletionRow>>
  _careCompletionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.careCompletions,
    aliasName: 'care_tasks__id__care_completions__task_id',
  );

  $$CareCompletionsTableProcessedTableManager get careCompletionsRefs {
    final manager = $$CareCompletionsTableTableManager(
      $_db,
      $_db.careCompletions,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _careCompletionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CareTasksTableFilterComposer
    extends Composer<_$AppDatabase, $CareTasksTable> {
  $$CareTasksTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskType => $composableBuilder(
    column: $table.taskType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlantsTableFilterComposer get plantId {
    final $$PlantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plantId,
      referencedTable: $db.plants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlantsTableFilterComposer(
            $db: $db,
            $table: $db.plants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> careCompletionsRefs(
    Expression<bool> Function($$CareCompletionsTableFilterComposer f) f,
  ) {
    final $$CareCompletionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careCompletions,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareCompletionsTableFilterComposer(
            $db: $db,
            $table: $db.careCompletions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CareTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $CareTasksTable> {
  $$CareTasksTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskType => $composableBuilder(
    column: $table.taskType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlantsTableOrderingComposer get plantId {
    final $$PlantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plantId,
      referencedTable: $db.plants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlantsTableOrderingComposer(
            $db: $db,
            $table: $db.plants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CareTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $CareTasksTable> {
  $$CareTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get taskType =>
      $composableBuilder(column: $table.taskType, builder: (column) => column);

  GeneratedColumn<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextDueAt =>
      $composableBuilder(column: $table.nextDueAt, builder: (column) => column);

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PlantsTableAnnotationComposer get plantId {
    final $$PlantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plantId,
      referencedTable: $db.plants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlantsTableAnnotationComposer(
            $db: $db,
            $table: $db.plants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> careCompletionsRefs<T extends Object>(
    Expression<T> Function($$CareCompletionsTableAnnotationComposer a) f,
  ) {
    final $$CareCompletionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careCompletions,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareCompletionsTableAnnotationComposer(
            $db: $db,
            $table: $db.careCompletions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CareTasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CareTasksTable,
          CareTaskRow,
          $$CareTasksTableFilterComposer,
          $$CareTasksTableOrderingComposer,
          $$CareTasksTableAnnotationComposer,
          $$CareTasksTableCreateCompanionBuilder,
          $$CareTasksTableUpdateCompanionBuilder,
          (CareTaskRow, $$CareTasksTableReferences),
          CareTaskRow,
          PrefetchHooks Function({bool plantId, bool careCompletionsRefs})
        > {
  $$CareTasksTableTableManager(_$AppDatabase db, $CareTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CareTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CareTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CareTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> plantId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> taskType = const Value.absent(),
                Value<String?> instructions = const Value.absent(),
                Value<int?> intervalDays = const Value.absent(),
                Value<int?> nextDueAt = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CareTasksCompanion(
                id: id,
                plantId: plantId,
                title: title,
                taskType: taskType,
                instructions: instructions,
                intervalDays: intervalDays,
                nextDueAt: nextDueAt,
                reminderEnabled: reminderEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String plantId,
                required String title,
                required String taskType,
                Value<String?> instructions = const Value.absent(),
                Value<int?> intervalDays = const Value.absent(),
                Value<int?> nextDueAt = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CareTasksCompanion.insert(
                id: id,
                plantId: plantId,
                title: title,
                taskType: taskType,
                instructions: instructions,
                intervalDays: intervalDays,
                nextDueAt: nextDueAt,
                reminderEnabled: reminderEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CareTasksTable, CareTaskRow>(table),
                  $$CareTasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({plantId = false, careCompletionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (careCompletionsRefs) db.careCompletions,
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
                        if (plantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.plantId,
                            referencedTable: $$CareTasksTableReferences
                                ._plantIdTable(db),
                            referencedColumn: $$CareTasksTableReferences
                                ._plantIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (careCompletionsRefs)
                        await $_getPrefetchedDataByColumns<
                          CareTaskRow,
                          $CareTasksTable,
                          CareCompletionRow,
                          $CareCompletionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CareTasksTableReferences
                              ._careCompletionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CareTasksTableReferences(
                                db,
                                table,
                                p0,
                              ).careCompletionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CareTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CareTasksTable,
      CareTaskRow,
      $$CareTasksTableFilterComposer,
      $$CareTasksTableOrderingComposer,
      $$CareTasksTableAnnotationComposer,
      $$CareTasksTableCreateCompanionBuilder,
      $$CareTasksTableUpdateCompanionBuilder,
      (CareTaskRow, $$CareTasksTableReferences),
      CareTaskRow,
      PrefetchHooks Function({bool plantId, bool careCompletionsRefs})
    >;
typedef $$CareCompletionsTableCreateCompanionBuilder =
    CareCompletionsCompanion Function({
      required String id,
      required String taskId,
      required int completedAt,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$CareCompletionsTableUpdateCompanionBuilder =
    CareCompletionsCompanion Function({
      Value<String> id,
      Value<String> taskId,
      Value<int> completedAt,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$CareCompletionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CareCompletionsTable,
          CareCompletionRow
        > {
  $$CareCompletionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CareTasksTable _taskIdTable(_$AppDatabase db) =>
      db.careTasks.createAlias('care_completions__task_id__care_tasks__id');

  $$CareTasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$CareTasksTableTableManager(
      $_db,
      $_db.careTasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CareCompletionsTableFilterComposer
    extends Composer<_$AppDatabase, $CareCompletionsTable> {
  $$CareCompletionsTableFilterComposer({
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

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$CareTasksTableFilterComposer get taskId {
    final $$CareTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.careTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareTasksTableFilterComposer(
            $db: $db,
            $table: $db.careTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CareCompletionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CareCompletionsTable> {
  $$CareCompletionsTableOrderingComposer({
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

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$CareTasksTableOrderingComposer get taskId {
    final $$CareTasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.careTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareTasksTableOrderingComposer(
            $db: $db,
            $table: $db.careTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CareCompletionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CareCompletionsTable> {
  $$CareCompletionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$CareTasksTableAnnotationComposer get taskId {
    final $$CareTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.careTasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.careTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CareCompletionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CareCompletionsTable,
          CareCompletionRow,
          $$CareCompletionsTableFilterComposer,
          $$CareCompletionsTableOrderingComposer,
          $$CareCompletionsTableAnnotationComposer,
          $$CareCompletionsTableCreateCompanionBuilder,
          $$CareCompletionsTableUpdateCompanionBuilder,
          (CareCompletionRow, $$CareCompletionsTableReferences),
          CareCompletionRow,
          PrefetchHooks Function({bool taskId})
        > {
  $$CareCompletionsTableTableManager(
    _$AppDatabase db,
    $CareCompletionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CareCompletionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CareCompletionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CareCompletionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<int> completedAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CareCompletionsCompanion(
                id: id,
                taskId: taskId,
                completedAt: completedAt,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String taskId,
                required int completedAt,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CareCompletionsCompanion.insert(
                id: id,
                taskId: taskId,
                completedAt: completedAt,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CareCompletionsTable, CareCompletionRow>(table),
                  $$CareCompletionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({taskId = false}) {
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
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable: $$CareCompletionsTableReferences
                            ._taskIdTable(db),
                        referencedColumn: $$CareCompletionsTableReferences
                            ._taskIdTable(db)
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

typedef $$CareCompletionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CareCompletionsTable,
      CareCompletionRow,
      $$CareCompletionsTableFilterComposer,
      $$CareCompletionsTableOrderingComposer,
      $$CareCompletionsTableAnnotationComposer,
      $$CareCompletionsTableCreateCompanionBuilder,
      $$CareCompletionsTableUpdateCompanionBuilder,
      (CareCompletionRow, $$CareCompletionsTableReferences),
      CareCompletionRow,
      PrefetchHooks Function({bool taskId})
    >;
typedef $$UnlockedAchievementsTableCreateCompanionBuilder =
    UnlockedAchievementsCompanion Function({
      required String achievementId,
      required int unlockedAt,
      Value<int> rowid,
    });
typedef $$UnlockedAchievementsTableUpdateCompanionBuilder =
    UnlockedAchievementsCompanion Function({
      Value<String> achievementId,
      Value<int> unlockedAt,
      Value<int> rowid,
    });

class $$UnlockedAchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $UnlockedAchievementsTable> {
  $$UnlockedAchievementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnlockedAchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $UnlockedAchievementsTable> {
  $$UnlockedAchievementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnlockedAchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnlockedAchievementsTable> {
  $$UnlockedAchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );
}

class $$UnlockedAchievementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UnlockedAchievementsTable,
          UnlockedAchievementRow,
          $$UnlockedAchievementsTableFilterComposer,
          $$UnlockedAchievementsTableOrderingComposer,
          $$UnlockedAchievementsTableAnnotationComposer,
          $$UnlockedAchievementsTableCreateCompanionBuilder,
          $$UnlockedAchievementsTableUpdateCompanionBuilder,
          (
            UnlockedAchievementRow,
            BaseReferences<
              _$AppDatabase,
              $UnlockedAchievementsTable,
              UnlockedAchievementRow
            >,
          ),
          UnlockedAchievementRow,
          PrefetchHooks Function()
        > {
  $$UnlockedAchievementsTableTableManager(
    _$AppDatabase db,
    $UnlockedAchievementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnlockedAchievementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnlockedAchievementsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UnlockedAchievementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> achievementId = const Value.absent(),
                Value<int> unlockedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnlockedAchievementsCompanion(
                achievementId: achievementId,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String achievementId,
                required int unlockedAt,
                Value<int> rowid = const Value.absent(),
              }) => UnlockedAchievementsCompanion.insert(
                achievementId: achievementId,
                unlockedAt: unlockedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $UnlockedAchievementsTable,
                    UnlockedAchievementRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UnlockedAchievementsTable,
                    UnlockedAchievementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UnlockedAchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UnlockedAchievementsTable,
      UnlockedAchievementRow,
      $$UnlockedAchievementsTableFilterComposer,
      $$UnlockedAchievementsTableOrderingComposer,
      $$UnlockedAchievementsTableAnnotationComposer,
      $$UnlockedAchievementsTableCreateCompanionBuilder,
      $$UnlockedAchievementsTableUpdateCompanionBuilder,
      (
        UnlockedAchievementRow,
        BaseReferences<
          _$AppDatabase,
          $UnlockedAchievementsTable,
          UnlockedAchievementRow
        >,
      ),
      UnlockedAchievementRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<bool> remindersEnabled,
      Value<int> reminderHour,
      Value<int> reminderMinute,
      Value<int> storageLimitMb,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<bool> remindersEnabled,
      Value<int> reminderHour,
      Value<int> reminderMinute,
      Value<int> storageLimitMb,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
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

  ColumnFilters<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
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

  ColumnFilters<int> get storageLimitMb => $composableBuilder(
    column: $table.storageLimitMb,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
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

  ColumnOrderings<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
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

  ColumnOrderings<int> get storageLimitMb => $composableBuilder(
    column: $table.storageLimitMb,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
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

  GeneratedColumn<int> get storageLimitMb => $composableBuilder(
    column: $table.storageLimitMb,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsRow,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsTableTable,
              AppSettingsRow
            >,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<int> storageLimitMb = const Value.absent(),
              }) => AppSettingsTableCompanion(
                id: id,
                remindersEnabled: remindersEnabled,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                storageLimitMb: storageLimitMb,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<int> storageLimitMb = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                id: id,
                remindersEnabled: remindersEnabled,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                storageLimitMb: storageLimitMb,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTableTable,
                    AppSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingsRow,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PlantsTableTableManager get plants =>
      $$PlantsTableTableManager(_db, _db.plants);
  $$PlantPhotosTableTableManager get plantPhotos =>
      $$PlantPhotosTableTableManager(_db, _db.plantPhotos);
  $$CareTasksTableTableManager get careTasks =>
      $$CareTasksTableTableManager(_db, _db.careTasks);
  $$CareCompletionsTableTableManager get careCompletions =>
      $$CareCompletionsTableTableManager(_db, _db.careCompletions);
  $$UnlockedAchievementsTableTableManager get unlockedAchievements =>
      $$UnlockedAchievementsTableTableManager(_db, _db.unlockedAchievements);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
}
