// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $OwnersTable extends Owners with TableInfo<$OwnersTable, Owner> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwnersTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Relationship, String>
  relationship = GeneratedColumn<String>(
    'relationship',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Relationship>($OwnersTable.$converterrelationship);
  static const VerificationMeta _customRelationshipMeta =
      const VerificationMeta('customRelationship');
  @override
  late final GeneratedColumn<String> customRelationship =
      GeneratedColumn<String>(
        'custom_relationship',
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
  static const VerificationMeta _contactNumberMeta = const VerificationMeta(
    'contactNumber',
  );
  @override
  late final GeneratedColumn<String> contactNumber = GeneratedColumn<String>(
    'contact_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryIsoMeta = const VerificationMeta(
    'countryIso',
  );
  @override
  late final GeneratedColumn<String> countryIso = GeneratedColumn<String>(
    'country_iso',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    name,
    relationship,
    customRelationship,
    photoPath,
    contactNumber,
    countryIso,
    notes,
    colorValue,
    isPrimary,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'owners';
  @override
  VerificationContext validateIntegrity(
    Insertable<Owner> instance, {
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
    if (data.containsKey('custom_relationship')) {
      context.handle(
        _customRelationshipMeta,
        customRelationship.isAcceptableOrUnknown(
          data['custom_relationship']!,
          _customRelationshipMeta,
        ),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('contact_number')) {
      context.handle(
        _contactNumberMeta,
        contactNumber.isAcceptableOrUnknown(
          data['contact_number']!,
          _contactNumberMeta,
        ),
      );
    }
    if (data.containsKey('country_iso')) {
      context.handle(
        _countryIsoMeta,
        countryIso.isAcceptableOrUnknown(data['country_iso']!, _countryIsoMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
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
  Owner map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Owner(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      relationship: $OwnersTable.$converterrelationship.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}relationship'],
        )!,
      ),
      customRelationship: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_relationship'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      contactNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_number'],
      ),
      countryIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_iso'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      ),
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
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
  $OwnersTable createAlias(String alias) {
    return $OwnersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Relationship, String, String>
  $converterrelationship = const EnumNameConverter<Relationship>(
    Relationship.values,
  );
}

class Owner extends DataClass implements Insertable<Owner> {
  final String id;
  final String name;
  final Relationship relationship;

  /// Free-text label used instead of [relationship] when set
  /// (e.g. "Grandmother", "Office").
  final String? customRelationship;

  /// Path to a photo copied into the app's private documents folder.
  final String? photoPath;
  final String? contactNumber;
  final String? countryIso;
  final String? notes;
  final int? colorValue;
  final bool isPrimary;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Owner({
    required this.id,
    required this.name,
    required this.relationship,
    this.customRelationship,
    this.photoPath,
    this.contactNumber,
    this.countryIso,
    this.notes,
    this.colorValue,
    required this.isPrimary,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['relationship'] = Variable<String>(
        $OwnersTable.$converterrelationship.toSql(relationship),
      );
    }
    if (!nullToAbsent || customRelationship != null) {
      map['custom_relationship'] = Variable<String>(customRelationship);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    if (!nullToAbsent || contactNumber != null) {
      map['contact_number'] = Variable<String>(contactNumber);
    }
    if (!nullToAbsent || countryIso != null) {
      map['country_iso'] = Variable<String>(countryIso);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || colorValue != null) {
      map['color_value'] = Variable<int>(colorValue);
    }
    map['is_primary'] = Variable<bool>(isPrimary);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OwnersCompanion toCompanion(bool nullToAbsent) {
    return OwnersCompanion(
      id: Value(id),
      name: Value(name),
      relationship: Value(relationship),
      customRelationship: customRelationship == null && nullToAbsent
          ? const Value.absent()
          : Value(customRelationship),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      contactNumber: contactNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(contactNumber),
      countryIso: countryIso == null && nullToAbsent
          ? const Value.absent()
          : Value(countryIso),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      colorValue: colorValue == null && nullToAbsent
          ? const Value.absent()
          : Value(colorValue),
      isPrimary: Value(isPrimary),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Owner.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Owner(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      relationship: $OwnersTable.$converterrelationship.fromJson(
        serializer.fromJson<String>(json['relationship']),
      ),
      customRelationship: serializer.fromJson<String?>(
        json['customRelationship'],
      ),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      contactNumber: serializer.fromJson<String?>(json['contactNumber']),
      countryIso: serializer.fromJson<String?>(json['countryIso']),
      notes: serializer.fromJson<String?>(json['notes']),
      colorValue: serializer.fromJson<int?>(json['colorValue']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'relationship': serializer.toJson<String>(
        $OwnersTable.$converterrelationship.toJson(relationship),
      ),
      'customRelationship': serializer.toJson<String?>(customRelationship),
      'photoPath': serializer.toJson<String?>(photoPath),
      'contactNumber': serializer.toJson<String?>(contactNumber),
      'countryIso': serializer.toJson<String?>(countryIso),
      'notes': serializer.toJson<String?>(notes),
      'colorValue': serializer.toJson<int?>(colorValue),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Owner copyWith({
    String? id,
    String? name,
    Relationship? relationship,
    Value<String?> customRelationship = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    Value<String?> contactNumber = const Value.absent(),
    Value<String?> countryIso = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<int?> colorValue = const Value.absent(),
    bool? isPrimary,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Owner(
    id: id ?? this.id,
    name: name ?? this.name,
    relationship: relationship ?? this.relationship,
    customRelationship: customRelationship.present
        ? customRelationship.value
        : this.customRelationship,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    contactNumber: contactNumber.present
        ? contactNumber.value
        : this.contactNumber,
    countryIso: countryIso.present ? countryIso.value : this.countryIso,
    notes: notes.present ? notes.value : this.notes,
    colorValue: colorValue.present ? colorValue.value : this.colorValue,
    isPrimary: isPrimary ?? this.isPrimary,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Owner copyWithCompanion(OwnersCompanion data) {
    return Owner(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      relationship: data.relationship.present
          ? data.relationship.value
          : this.relationship,
      customRelationship: data.customRelationship.present
          ? data.customRelationship.value
          : this.customRelationship,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      contactNumber: data.contactNumber.present
          ? data.contactNumber.value
          : this.contactNumber,
      countryIso: data.countryIso.present
          ? data.countryIso.value
          : this.countryIso,
      notes: data.notes.present ? data.notes.value : this.notes,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Owner(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('relationship: $relationship, ')
          ..write('customRelationship: $customRelationship, ')
          ..write('photoPath: $photoPath, ')
          ..write('contactNumber: $contactNumber, ')
          ..write('countryIso: $countryIso, ')
          ..write('notes: $notes, ')
          ..write('colorValue: $colorValue, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    relationship,
    customRelationship,
    photoPath,
    contactNumber,
    countryIso,
    notes,
    colorValue,
    isPrimary,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Owner &&
          other.id == this.id &&
          other.name == this.name &&
          other.relationship == this.relationship &&
          other.customRelationship == this.customRelationship &&
          other.photoPath == this.photoPath &&
          other.contactNumber == this.contactNumber &&
          other.countryIso == this.countryIso &&
          other.notes == this.notes &&
          other.colorValue == this.colorValue &&
          other.isPrimary == this.isPrimary &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class OwnersCompanion extends UpdateCompanion<Owner> {
  final Value<String> id;
  final Value<String> name;
  final Value<Relationship> relationship;
  final Value<String?> customRelationship;
  final Value<String?> photoPath;
  final Value<String?> contactNumber;
  final Value<String?> countryIso;
  final Value<String?> notes;
  final Value<int?> colorValue;
  final Value<bool> isPrimary;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const OwnersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.relationship = const Value.absent(),
    this.customRelationship = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.contactNumber = const Value.absent(),
    this.countryIso = const Value.absent(),
    this.notes = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OwnersCompanion.insert({
    required String id,
    required String name,
    required Relationship relationship,
    this.customRelationship = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.contactNumber = const Value.absent(),
    this.countryIso = const Value.absent(),
    this.notes = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.isPrimary = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       relationship = Value(relationship),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Owner> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? relationship,
    Expression<String>? customRelationship,
    Expression<String>? photoPath,
    Expression<String>? contactNumber,
    Expression<String>? countryIso,
    Expression<String>? notes,
    Expression<int>? colorValue,
    Expression<bool>? isPrimary,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (relationship != null) 'relationship': relationship,
      if (customRelationship != null) 'custom_relationship': customRelationship,
      if (photoPath != null) 'photo_path': photoPath,
      if (contactNumber != null) 'contact_number': contactNumber,
      if (countryIso != null) 'country_iso': countryIso,
      if (notes != null) 'notes': notes,
      if (colorValue != null) 'color_value': colorValue,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OwnersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<Relationship>? relationship,
    Value<String?>? customRelationship,
    Value<String?>? photoPath,
    Value<String?>? contactNumber,
    Value<String?>? countryIso,
    Value<String?>? notes,
    Value<int?>? colorValue,
    Value<bool>? isPrimary,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return OwnersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      customRelationship: customRelationship ?? this.customRelationship,
      photoPath: photoPath ?? this.photoPath,
      contactNumber: contactNumber ?? this.contactNumber,
      countryIso: countryIso ?? this.countryIso,
      notes: notes ?? this.notes,
      colorValue: colorValue ?? this.colorValue,
      isPrimary: isPrimary ?? this.isPrimary,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (relationship.present) {
      map['relationship'] = Variable<String>(
        $OwnersTable.$converterrelationship.toSql(relationship.value),
      );
    }
    if (customRelationship.present) {
      map['custom_relationship'] = Variable<String>(customRelationship.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (contactNumber.present) {
      map['contact_number'] = Variable<String>(contactNumber.value);
    }
    if (countryIso.present) {
      map['country_iso'] = Variable<String>(countryIso.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('relationship: $relationship, ')
          ..write('customRelationship: $customRelationship, ')
          ..write('photoPath: $photoPath, ')
          ..write('contactNumber: $contactNumber, ')
          ..write('countryIso: $countryIso, ')
          ..write('notes: $notes, ')
          ..write('colorValue: $colorValue, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DevicesTable extends Devices with TableInfo<$DevicesTable, Device> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicesTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _manufacturerMeta = const VerificationMeta(
    'manufacturer',
  );
  @override
  late final GeneratedColumn<String> manufacturer = GeneratedColumn<String>(
    'manufacturer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DevicePlatform, String> platform =
      GeneratedColumn<String>(
        'platform',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DevicePlatform>($DevicesTable.$converterplatform);
  @override
  late final GeneratedColumnWithTypeConverter<DeviceType, String> deviceType =
      GeneratedColumn<String>(
        'device_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeviceType>($DevicesTable.$converterdeviceType);
  static const VerificationMeta _osVersionMeta = const VerificationMeta(
    'osVersion',
  );
  @override
  late final GeneratedColumn<String> osVersion = GeneratedColumn<String>(
    'os_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _simSlotCountMeta = const VerificationMeta(
    'simSlotCount',
  );
  @override
  late final GeneratedColumn<int> simSlotCount = GeneratedColumn<int>(
    'sim_slot_count',
    aliasedName,
    false,
    check: () => ComparableExpr(simSlotCount).isBetweenValues(0, 8),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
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
    name,
    manufacturer,
    model,
    platform,
    deviceType,
    osVersion,
    description,
    simSlotCount,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Device> instance, {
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
    if (data.containsKey('manufacturer')) {
      context.handle(
        _manufacturerMeta,
        manufacturer.isAcceptableOrUnknown(
          data['manufacturer']!,
          _manufacturerMeta,
        ),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('os_version')) {
      context.handle(
        _osVersionMeta,
        osVersion.isAcceptableOrUnknown(data['os_version']!, _osVersionMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('sim_slot_count')) {
      context.handle(
        _simSlotCountMeta,
        simSlotCount.isAcceptableOrUnknown(
          data['sim_slot_count']!,
          _simSlotCountMeta,
        ),
      );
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
  Device map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Device(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      manufacturer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manufacturer'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      platform: $DevicesTable.$converterplatform.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}platform'],
        )!,
      ),
      deviceType: $DevicesTable.$converterdeviceType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}device_type'],
        )!,
      ),
      osVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}os_version'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      simSlotCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sim_slot_count'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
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
  $DevicesTable createAlias(String alias) {
    return $DevicesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DevicePlatform, String, String> $converterplatform =
      const EnumNameConverter<DevicePlatform>(DevicePlatform.values);
  static JsonTypeConverter2<DeviceType, String, String> $converterdeviceType =
      const EnumNameConverter<DeviceType>(DeviceType.values);
}

class Device extends DataClass implements Insertable<Device> {
  final String id;
  final String name;
  final String manufacturer;
  final String? model;
  final DevicePlatform platform;
  final DeviceType deviceType;

  /// Free-text OS, e.g. "Android 16" or "iOS 26".
  final String? osVersion;
  final String? description;
  final int simSlotCount;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Device({
    required this.id,
    required this.name,
    required this.manufacturer,
    this.model,
    required this.platform,
    required this.deviceType,
    this.osVersion,
    this.description,
    required this.simSlotCount,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['manufacturer'] = Variable<String>(manufacturer);
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    {
      map['platform'] = Variable<String>(
        $DevicesTable.$converterplatform.toSql(platform),
      );
    }
    {
      map['device_type'] = Variable<String>(
        $DevicesTable.$converterdeviceType.toSql(deviceType),
      );
    }
    if (!nullToAbsent || osVersion != null) {
      map['os_version'] = Variable<String>(osVersion);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['sim_slot_count'] = Variable<int>(simSlotCount);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DevicesCompanion toCompanion(bool nullToAbsent) {
    return DevicesCompanion(
      id: Value(id),
      name: Value(name),
      manufacturer: Value(manufacturer),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      platform: Value(platform),
      deviceType: Value(deviceType),
      osVersion: osVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(osVersion),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      simSlotCount: Value(simSlotCount),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Device.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Device(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      manufacturer: serializer.fromJson<String>(json['manufacturer']),
      model: serializer.fromJson<String?>(json['model']),
      platform: $DevicesTable.$converterplatform.fromJson(
        serializer.fromJson<String>(json['platform']),
      ),
      deviceType: $DevicesTable.$converterdeviceType.fromJson(
        serializer.fromJson<String>(json['deviceType']),
      ),
      osVersion: serializer.fromJson<String?>(json['osVersion']),
      description: serializer.fromJson<String?>(json['description']),
      simSlotCount: serializer.fromJson<int>(json['simSlotCount']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'manufacturer': serializer.toJson<String>(manufacturer),
      'model': serializer.toJson<String?>(model),
      'platform': serializer.toJson<String>(
        $DevicesTable.$converterplatform.toJson(platform),
      ),
      'deviceType': serializer.toJson<String>(
        $DevicesTable.$converterdeviceType.toJson(deviceType),
      ),
      'osVersion': serializer.toJson<String?>(osVersion),
      'description': serializer.toJson<String?>(description),
      'simSlotCount': serializer.toJson<int>(simSlotCount),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Device copyWith({
    String? id,
    String? name,
    String? manufacturer,
    Value<String?> model = const Value.absent(),
    DevicePlatform? platform,
    DeviceType? deviceType,
    Value<String?> osVersion = const Value.absent(),
    Value<String?> description = const Value.absent(),
    int? simSlotCount,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Device(
    id: id ?? this.id,
    name: name ?? this.name,
    manufacturer: manufacturer ?? this.manufacturer,
    model: model.present ? model.value : this.model,
    platform: platform ?? this.platform,
    deviceType: deviceType ?? this.deviceType,
    osVersion: osVersion.present ? osVersion.value : this.osVersion,
    description: description.present ? description.value : this.description,
    simSlotCount: simSlotCount ?? this.simSlotCount,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Device copyWithCompanion(DevicesCompanion data) {
    return Device(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      manufacturer: data.manufacturer.present
          ? data.manufacturer.value
          : this.manufacturer,
      model: data.model.present ? data.model.value : this.model,
      platform: data.platform.present ? data.platform.value : this.platform,
      deviceType: data.deviceType.present
          ? data.deviceType.value
          : this.deviceType,
      osVersion: data.osVersion.present ? data.osVersion.value : this.osVersion,
      description: data.description.present
          ? data.description.value
          : this.description,
      simSlotCount: data.simSlotCount.present
          ? data.simSlotCount.value
          : this.simSlotCount,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Device(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('model: $model, ')
          ..write('platform: $platform, ')
          ..write('deviceType: $deviceType, ')
          ..write('osVersion: $osVersion, ')
          ..write('description: $description, ')
          ..write('simSlotCount: $simSlotCount, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    manufacturer,
    model,
    platform,
    deviceType,
    osVersion,
    description,
    simSlotCount,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Device &&
          other.id == this.id &&
          other.name == this.name &&
          other.manufacturer == this.manufacturer &&
          other.model == this.model &&
          other.platform == this.platform &&
          other.deviceType == this.deviceType &&
          other.osVersion == this.osVersion &&
          other.description == this.description &&
          other.simSlotCount == this.simSlotCount &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DevicesCompanion extends UpdateCompanion<Device> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> manufacturer;
  final Value<String?> model;
  final Value<DevicePlatform> platform;
  final Value<DeviceType> deviceType;
  final Value<String?> osVersion;
  final Value<String?> description;
  final Value<int> simSlotCount;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DevicesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.manufacturer = const Value.absent(),
    this.model = const Value.absent(),
    this.platform = const Value.absent(),
    this.deviceType = const Value.absent(),
    this.osVersion = const Value.absent(),
    this.description = const Value.absent(),
    this.simSlotCount = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DevicesCompanion.insert({
    required String id,
    required String name,
    this.manufacturer = const Value.absent(),
    this.model = const Value.absent(),
    required DevicePlatform platform,
    required DeviceType deviceType,
    this.osVersion = const Value.absent(),
    this.description = const Value.absent(),
    this.simSlotCount = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       platform = Value(platform),
       deviceType = Value(deviceType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Device> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? manufacturer,
    Expression<String>? model,
    Expression<String>? platform,
    Expression<String>? deviceType,
    Expression<String>? osVersion,
    Expression<String>? description,
    Expression<int>? simSlotCount,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (manufacturer != null) 'manufacturer': manufacturer,
      if (model != null) 'model': model,
      if (platform != null) 'platform': platform,
      if (deviceType != null) 'device_type': deviceType,
      if (osVersion != null) 'os_version': osVersion,
      if (description != null) 'description': description,
      if (simSlotCount != null) 'sim_slot_count': simSlotCount,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DevicesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? manufacturer,
    Value<String?>? model,
    Value<DevicePlatform>? platform,
    Value<DeviceType>? deviceType,
    Value<String?>? osVersion,
    Value<String?>? description,
    Value<int>? simSlotCount,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DevicesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      manufacturer: manufacturer ?? this.manufacturer,
      model: model ?? this.model,
      platform: platform ?? this.platform,
      deviceType: deviceType ?? this.deviceType,
      osVersion: osVersion ?? this.osVersion,
      description: description ?? this.description,
      simSlotCount: simSlotCount ?? this.simSlotCount,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (manufacturer.present) {
      map['manufacturer'] = Variable<String>(manufacturer.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(
        $DevicesTable.$converterplatform.toSql(platform.value),
      );
    }
    if (deviceType.present) {
      map['device_type'] = Variable<String>(
        $DevicesTable.$converterdeviceType.toSql(deviceType.value),
      );
    }
    if (osVersion.present) {
      map['os_version'] = Variable<String>(osVersion.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (simSlotCount.present) {
      map['sim_slot_count'] = Variable<int>(simSlotCount.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('model: $model, ')
          ..write('platform: $platform, ')
          ..write('deviceType: $deviceType, ')
          ..write('osVersion: $osVersion, ')
          ..write('description: $description, ')
          ..write('simSlotCount: $simSlotCount, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProvidersTable extends Providers
    with TableInfo<$ProvidersTable, TelecomProvider> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProvidersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _countryIsoMeta = const VerificationMeta(
    'countryIso',
  );
  @override
  late final GeneratedColumn<String> countryIso = GeneratedColumn<String>(
    'country_iso',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 2,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logoAssetMeta = const VerificationMeta(
    'logoAsset',
  );
  @override
  late final GeneratedColumn<String> logoAsset = GeneratedColumn<String>(
    'logo_asset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _brandColorMeta = const VerificationMeta(
    'brandColor',
  );
  @override
  late final GeneratedColumn<int> brandColor = GeneratedColumn<int>(
    'brand_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serviceKindsMeta = const VerificationMeta(
    'serviceKinds',
  );
  @override
  late final GeneratedColumn<String> serviceKinds = GeneratedColumn<String>(
    'service_kinds',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mobileSim'),
  );
  static const VerificationMeta _customLogoPathMeta = const VerificationMeta(
    'customLogoPath',
  );
  @override
  late final GeneratedColumn<String> customLogoPath = GeneratedColumn<String>(
    'custom_logo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    countryIso,
    logoAsset,
    brandColor,
    serviceKinds,
    customLogoPath,
    isArchived,
    isCustom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'providers';
  @override
  VerificationContext validateIntegrity(
    Insertable<TelecomProvider> instance, {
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
    if (data.containsKey('country_iso')) {
      context.handle(
        _countryIsoMeta,
        countryIso.isAcceptableOrUnknown(data['country_iso']!, _countryIsoMeta),
      );
    } else if (isInserting) {
      context.missing(_countryIsoMeta);
    }
    if (data.containsKey('logo_asset')) {
      context.handle(
        _logoAssetMeta,
        logoAsset.isAcceptableOrUnknown(data['logo_asset']!, _logoAssetMeta),
      );
    }
    if (data.containsKey('brand_color')) {
      context.handle(
        _brandColorMeta,
        brandColor.isAcceptableOrUnknown(data['brand_color']!, _brandColorMeta),
      );
    }
    if (data.containsKey('service_kinds')) {
      context.handle(
        _serviceKindsMeta,
        serviceKinds.isAcceptableOrUnknown(
          data['service_kinds']!,
          _serviceKindsMeta,
        ),
      );
    }
    if (data.containsKey('custom_logo_path')) {
      context.handle(
        _customLogoPathMeta,
        customLogoPath.isAcceptableOrUnknown(
          data['custom_logo_path']!,
          _customLogoPathMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TelecomProvider map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TelecomProvider(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      countryIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_iso'],
      )!,
      logoAsset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo_asset'],
      ),
      brandColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}brand_color'],
      ),
      serviceKinds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_kinds'],
      )!,
      customLogoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_logo_path'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
    );
  }

  @override
  $ProvidersTable createAlias(String alias) {
    return $ProvidersTable(attachedDatabase, alias);
  }
}

class TelecomProvider extends DataClass implements Insertable<TelecomProvider> {
  final String id;
  final String name;
  final String countryIso;
  final String? logoAsset;
  final int? brandColor;

  /// Comma-separated [ConnectionKind] names this provider offers.
  final String serviceKinds;

  /// User-supplied logo image (path relative to the app documents dir).
  /// Shown instead of the bundled badge. Added in schema 2.
  final String? customLogoPath;

  /// Hidden from pickers but kept for existing connections.
  final bool isArchived;
  final bool isCustom;
  const TelecomProvider({
    required this.id,
    required this.name,
    required this.countryIso,
    this.logoAsset,
    this.brandColor,
    required this.serviceKinds,
    this.customLogoPath,
    required this.isArchived,
    required this.isCustom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['country_iso'] = Variable<String>(countryIso);
    if (!nullToAbsent || logoAsset != null) {
      map['logo_asset'] = Variable<String>(logoAsset);
    }
    if (!nullToAbsent || brandColor != null) {
      map['brand_color'] = Variable<int>(brandColor);
    }
    map['service_kinds'] = Variable<String>(serviceKinds);
    if (!nullToAbsent || customLogoPath != null) {
      map['custom_logo_path'] = Variable<String>(customLogoPath);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['is_custom'] = Variable<bool>(isCustom);
    return map;
  }

  ProvidersCompanion toCompanion(bool nullToAbsent) {
    return ProvidersCompanion(
      id: Value(id),
      name: Value(name),
      countryIso: Value(countryIso),
      logoAsset: logoAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(logoAsset),
      brandColor: brandColor == null && nullToAbsent
          ? const Value.absent()
          : Value(brandColor),
      serviceKinds: Value(serviceKinds),
      customLogoPath: customLogoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(customLogoPath),
      isArchived: Value(isArchived),
      isCustom: Value(isCustom),
    );
  }

  factory TelecomProvider.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TelecomProvider(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      countryIso: serializer.fromJson<String>(json['countryIso']),
      logoAsset: serializer.fromJson<String?>(json['logoAsset']),
      brandColor: serializer.fromJson<int?>(json['brandColor']),
      serviceKinds: serializer.fromJson<String>(json['serviceKinds']),
      customLogoPath: serializer.fromJson<String?>(json['customLogoPath']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'countryIso': serializer.toJson<String>(countryIso),
      'logoAsset': serializer.toJson<String?>(logoAsset),
      'brandColor': serializer.toJson<int?>(brandColor),
      'serviceKinds': serializer.toJson<String>(serviceKinds),
      'customLogoPath': serializer.toJson<String?>(customLogoPath),
      'isArchived': serializer.toJson<bool>(isArchived),
      'isCustom': serializer.toJson<bool>(isCustom),
    };
  }

  TelecomProvider copyWith({
    String? id,
    String? name,
    String? countryIso,
    Value<String?> logoAsset = const Value.absent(),
    Value<int?> brandColor = const Value.absent(),
    String? serviceKinds,
    Value<String?> customLogoPath = const Value.absent(),
    bool? isArchived,
    bool? isCustom,
  }) => TelecomProvider(
    id: id ?? this.id,
    name: name ?? this.name,
    countryIso: countryIso ?? this.countryIso,
    logoAsset: logoAsset.present ? logoAsset.value : this.logoAsset,
    brandColor: brandColor.present ? brandColor.value : this.brandColor,
    serviceKinds: serviceKinds ?? this.serviceKinds,
    customLogoPath: customLogoPath.present
        ? customLogoPath.value
        : this.customLogoPath,
    isArchived: isArchived ?? this.isArchived,
    isCustom: isCustom ?? this.isCustom,
  );
  TelecomProvider copyWithCompanion(ProvidersCompanion data) {
    return TelecomProvider(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      countryIso: data.countryIso.present
          ? data.countryIso.value
          : this.countryIso,
      logoAsset: data.logoAsset.present ? data.logoAsset.value : this.logoAsset,
      brandColor: data.brandColor.present
          ? data.brandColor.value
          : this.brandColor,
      serviceKinds: data.serviceKinds.present
          ? data.serviceKinds.value
          : this.serviceKinds,
      customLogoPath: data.customLogoPath.present
          ? data.customLogoPath.value
          : this.customLogoPath,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TelecomProvider(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('countryIso: $countryIso, ')
          ..write('logoAsset: $logoAsset, ')
          ..write('brandColor: $brandColor, ')
          ..write('serviceKinds: $serviceKinds, ')
          ..write('customLogoPath: $customLogoPath, ')
          ..write('isArchived: $isArchived, ')
          ..write('isCustom: $isCustom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    countryIso,
    logoAsset,
    brandColor,
    serviceKinds,
    customLogoPath,
    isArchived,
    isCustom,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TelecomProvider &&
          other.id == this.id &&
          other.name == this.name &&
          other.countryIso == this.countryIso &&
          other.logoAsset == this.logoAsset &&
          other.brandColor == this.brandColor &&
          other.serviceKinds == this.serviceKinds &&
          other.customLogoPath == this.customLogoPath &&
          other.isArchived == this.isArchived &&
          other.isCustom == this.isCustom);
}

class ProvidersCompanion extends UpdateCompanion<TelecomProvider> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> countryIso;
  final Value<String?> logoAsset;
  final Value<int?> brandColor;
  final Value<String> serviceKinds;
  final Value<String?> customLogoPath;
  final Value<bool> isArchived;
  final Value<bool> isCustom;
  final Value<int> rowid;
  const ProvidersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.countryIso = const Value.absent(),
    this.logoAsset = const Value.absent(),
    this.brandColor = const Value.absent(),
    this.serviceKinds = const Value.absent(),
    this.customLogoPath = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProvidersCompanion.insert({
    required String id,
    required String name,
    required String countryIso,
    this.logoAsset = const Value.absent(),
    this.brandColor = const Value.absent(),
    this.serviceKinds = const Value.absent(),
    this.customLogoPath = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       countryIso = Value(countryIso);
  static Insertable<TelecomProvider> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? countryIso,
    Expression<String>? logoAsset,
    Expression<int>? brandColor,
    Expression<String>? serviceKinds,
    Expression<String>? customLogoPath,
    Expression<bool>? isArchived,
    Expression<bool>? isCustom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (countryIso != null) 'country_iso': countryIso,
      if (logoAsset != null) 'logo_asset': logoAsset,
      if (brandColor != null) 'brand_color': brandColor,
      if (serviceKinds != null) 'service_kinds': serviceKinds,
      if (customLogoPath != null) 'custom_logo_path': customLogoPath,
      if (isArchived != null) 'is_archived': isArchived,
      if (isCustom != null) 'is_custom': isCustom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProvidersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? countryIso,
    Value<String?>? logoAsset,
    Value<int?>? brandColor,
    Value<String>? serviceKinds,
    Value<String?>? customLogoPath,
    Value<bool>? isArchived,
    Value<bool>? isCustom,
    Value<int>? rowid,
  }) {
    return ProvidersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      countryIso: countryIso ?? this.countryIso,
      logoAsset: logoAsset ?? this.logoAsset,
      brandColor: brandColor ?? this.brandColor,
      serviceKinds: serviceKinds ?? this.serviceKinds,
      customLogoPath: customLogoPath ?? this.customLogoPath,
      isArchived: isArchived ?? this.isArchived,
      isCustom: isCustom ?? this.isCustom,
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
    if (countryIso.present) {
      map['country_iso'] = Variable<String>(countryIso.value);
    }
    if (logoAsset.present) {
      map['logo_asset'] = Variable<String>(logoAsset.value);
    }
    if (brandColor.present) {
      map['brand_color'] = Variable<int>(brandColor.value);
    }
    if (serviceKinds.present) {
      map['service_kinds'] = Variable<String>(serviceKinds.value);
    }
    if (customLogoPath.present) {
      map['custom_logo_path'] = Variable<String>(customLogoPath.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProvidersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('countryIso: $countryIso, ')
          ..write('logoAsset: $logoAsset, ')
          ..write('brandColor: $brandColor, ')
          ..write('serviceKinds: $serviceKinds, ')
          ..write('customLogoPath: $customLogoPath, ')
          ..write('isArchived: $isArchived, ')
          ..write('isCustom: $isCustom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConnectionsTable extends Connections
    with TableInfo<$ConnectionsTable, Connection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConnectionsTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<ConnectionKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ConnectionKind>($ConnectionsTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<ServiceModel, String>
  serviceModel = GeneratedColumn<String>(
    'service_model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ServiceModel>($ConnectionsTable.$converterserviceModel);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES owners (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _payerIdMeta = const VerificationMeta(
    'payerId',
  );
  @override
  late final GeneratedColumn<String> payerId = GeneratedColumn<String>(
    'payer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES owners (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES devices (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES providers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _countryIsoMeta = const VerificationMeta(
    'countryIso',
  );
  @override
  late final GeneratedColumn<String> countryIso = GeneratedColumn<String>(
    'country_iso',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 2,
      maxTextLength: 2,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ServiceStatus, String>
  serviceStatus = GeneratedColumn<String>(
    'service_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(ServiceStatus.active.name),
  ).withConverter<ServiceStatus>($ConnectionsTable.$converterserviceStatus);
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ConnectionCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(ConnectionCategory.personal.name),
  ).withConverter<ConnectionCategory>($ConnectionsTable.$convertercategory);
  static const VerificationMeta _isImportantMeta = const VerificationMeta(
    'isImportant',
  );
  @override
  late final GeneratedColumn<bool> isImportant = GeneratedColumn<bool>(
    'is_important',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_important" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isFavouriteMeta = const VerificationMeta(
    'isFavourite',
  );
  @override
  late final GeneratedColumn<bool> isFavourite = GeneratedColumn<bool>(
    'is_favourite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favourite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _portabilityNotesMeta = const VerificationMeta(
    'portabilityNotes',
  );
  @override
  late final GeneratedColumn<String> portabilityNotes = GeneratedColumn<String>(
    'portability_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _excludeFromExpensesMeta =
      const VerificationMeta('excludeFromExpenses');
  @override
  late final GeneratedColumn<bool> excludeFromExpenses = GeneratedColumn<bool>(
    'exclude_from_expenses',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("exclude_from_expenses" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _repeatAfterDaysMeta = const VerificationMeta(
    'repeatAfterDays',
  );
  @override
  late final GeneratedColumn<int> repeatAfterDays = GeneratedColumn<int>(
    'repeat_after_days',
    aliasedName,
    false,
    check: () => ComparableExpr(repeatAfterDays).isBetweenValues(0, 14),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    kind,
    serviceModel,
    label,
    ownerId,
    payerId,
    deviceId,
    providerId,
    countryIso,
    serviceStatus,
    description,
    category,
    isImportant,
    isFavourite,
    colorValue,
    notes,
    portabilityNotes,
    excludeFromExpenses,
    isArchived,
    archivedAt,
    remindersEnabled,
    repeatAfterDays,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'connections';
  @override
  VerificationContext validateIntegrity(
    Insertable<Connection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('payer_id')) {
      context.handle(
        _payerIdMeta,
        payerId.isAcceptableOrUnknown(data['payer_id']!, _payerIdMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    }
    if (data.containsKey('country_iso')) {
      context.handle(
        _countryIsoMeta,
        countryIso.isAcceptableOrUnknown(data['country_iso']!, _countryIsoMeta),
      );
    } else if (isInserting) {
      context.missing(_countryIsoMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('is_important')) {
      context.handle(
        _isImportantMeta,
        isImportant.isAcceptableOrUnknown(
          data['is_important']!,
          _isImportantMeta,
        ),
      );
    }
    if (data.containsKey('is_favourite')) {
      context.handle(
        _isFavouriteMeta,
        isFavourite.isAcceptableOrUnknown(
          data['is_favourite']!,
          _isFavouriteMeta,
        ),
      );
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('portability_notes')) {
      context.handle(
        _portabilityNotesMeta,
        portabilityNotes.isAcceptableOrUnknown(
          data['portability_notes']!,
          _portabilityNotesMeta,
        ),
      );
    }
    if (data.containsKey('exclude_from_expenses')) {
      context.handle(
        _excludeFromExpensesMeta,
        excludeFromExpenses.isAcceptableOrUnknown(
          data['exclude_from_expenses']!,
          _excludeFromExpensesMeta,
        ),
      );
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
    if (data.containsKey('reminders_enabled')) {
      context.handle(
        _remindersEnabledMeta,
        remindersEnabled.isAcceptableOrUnknown(
          data['reminders_enabled']!,
          _remindersEnabledMeta,
        ),
      );
    }
    if (data.containsKey('repeat_after_days')) {
      context.handle(
        _repeatAfterDaysMeta,
        repeatAfterDays.isAcceptableOrUnknown(
          data['repeat_after_days']!,
          _repeatAfterDaysMeta,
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
  Connection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Connection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: $ConnectionsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      serviceModel: $ConnectionsTable.$converterserviceModel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}service_model'],
        )!,
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      payerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payer_id'],
      ),
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      ),
      countryIso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_iso'],
      )!,
      serviceStatus: $ConnectionsTable.$converterserviceStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}service_status'],
        )!,
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      category: $ConnectionsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      isImportant: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_important'],
      )!,
      isFavourite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favourite'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      portabilityNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}portability_notes'],
      ),
      excludeFromExpenses: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}exclude_from_expenses'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      remindersEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminders_enabled'],
      )!,
      repeatAfterDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_after_days'],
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
  $ConnectionsTable createAlias(String alias) {
    return $ConnectionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ConnectionKind, String, String> $converterkind =
      const EnumNameConverter<ConnectionKind>(ConnectionKind.values);
  static JsonTypeConverter2<ServiceModel, String, String>
  $converterserviceModel = const EnumNameConverter<ServiceModel>(
    ServiceModel.values,
  );
  static JsonTypeConverter2<ServiceStatus, String, String>
  $converterserviceStatus = const EnumNameConverter<ServiceStatus>(
    ServiceStatus.values,
  );
  static JsonTypeConverter2<ConnectionCategory, String, String>
  $convertercategory = const EnumNameConverter<ConnectionCategory>(
    ConnectionCategory.values,
  );
}

class Connection extends DataClass implements Insertable<Connection> {
  final String id;
  final ConnectionKind kind;
  final ServiceModel serviceModel;

  /// User label, e.g. "Dad's work SIM" or "Home fibre".
  final String? label;
  final String? ownerId;

  /// Who pays, when different from the owner.
  final String? payerId;
  final String? deviceId;
  final String? providerId;
  final String countryIso;

  /// Real-world service state set by the user (default active).
  final ServiceStatus serviceStatus;
  final String? description;
  final ConnectionCategory category;
  final bool isImportant;
  final bool isFavourite;
  final int? colorValue;
  final String? notes;

  /// Free-text record of number ports / operator changes.
  final String? portabilityNotes;

  /// Leave out of shared expense summaries (records are kept).
  final bool excludeFromExpenses;

  /// Soft delete: hidden from lists; history and money records are kept.
  final bool isArchived;
  final DateTime? archivedAt;
  final bool remindersEnabled;

  /// After expiry / due date, remind once a day for this many days.
  final int repeatAfterDays;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Connection({
    required this.id,
    required this.kind,
    required this.serviceModel,
    this.label,
    this.ownerId,
    this.payerId,
    this.deviceId,
    this.providerId,
    required this.countryIso,
    required this.serviceStatus,
    this.description,
    required this.category,
    required this.isImportant,
    required this.isFavourite,
    this.colorValue,
    this.notes,
    this.portabilityNotes,
    required this.excludeFromExpenses,
    required this.isArchived,
    this.archivedAt,
    required this.remindersEnabled,
    required this.repeatAfterDays,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['kind'] = Variable<String>(
        $ConnectionsTable.$converterkind.toSql(kind),
      );
    }
    {
      map['service_model'] = Variable<String>(
        $ConnectionsTable.$converterserviceModel.toSql(serviceModel),
      );
    }
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    if (!nullToAbsent || payerId != null) {
      map['payer_id'] = Variable<String>(payerId);
    }
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    if (!nullToAbsent || providerId != null) {
      map['provider_id'] = Variable<String>(providerId);
    }
    map['country_iso'] = Variable<String>(countryIso);
    {
      map['service_status'] = Variable<String>(
        $ConnectionsTable.$converterserviceStatus.toSql(serviceStatus),
      );
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    {
      map['category'] = Variable<String>(
        $ConnectionsTable.$convertercategory.toSql(category),
      );
    }
    map['is_important'] = Variable<bool>(isImportant);
    map['is_favourite'] = Variable<bool>(isFavourite);
    if (!nullToAbsent || colorValue != null) {
      map['color_value'] = Variable<int>(colorValue);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || portabilityNotes != null) {
      map['portability_notes'] = Variable<String>(portabilityNotes);
    }
    map['exclude_from_expenses'] = Variable<bool>(excludeFromExpenses);
    map['is_archived'] = Variable<bool>(isArchived);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    map['reminders_enabled'] = Variable<bool>(remindersEnabled);
    map['repeat_after_days'] = Variable<int>(repeatAfterDays);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ConnectionsCompanion toCompanion(bool nullToAbsent) {
    return ConnectionsCompanion(
      id: Value(id),
      kind: Value(kind),
      serviceModel: Value(serviceModel),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      payerId: payerId == null && nullToAbsent
          ? const Value.absent()
          : Value(payerId),
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      providerId: providerId == null && nullToAbsent
          ? const Value.absent()
          : Value(providerId),
      countryIso: Value(countryIso),
      serviceStatus: Value(serviceStatus),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      category: Value(category),
      isImportant: Value(isImportant),
      isFavourite: Value(isFavourite),
      colorValue: colorValue == null && nullToAbsent
          ? const Value.absent()
          : Value(colorValue),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      portabilityNotes: portabilityNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(portabilityNotes),
      excludeFromExpenses: Value(excludeFromExpenses),
      isArchived: Value(isArchived),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      remindersEnabled: Value(remindersEnabled),
      repeatAfterDays: Value(repeatAfterDays),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Connection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Connection(
      id: serializer.fromJson<String>(json['id']),
      kind: $ConnectionsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      serviceModel: $ConnectionsTable.$converterserviceModel.fromJson(
        serializer.fromJson<String>(json['serviceModel']),
      ),
      label: serializer.fromJson<String?>(json['label']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      payerId: serializer.fromJson<String?>(json['payerId']),
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      providerId: serializer.fromJson<String?>(json['providerId']),
      countryIso: serializer.fromJson<String>(json['countryIso']),
      serviceStatus: $ConnectionsTable.$converterserviceStatus.fromJson(
        serializer.fromJson<String>(json['serviceStatus']),
      ),
      description: serializer.fromJson<String?>(json['description']),
      category: $ConnectionsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      isImportant: serializer.fromJson<bool>(json['isImportant']),
      isFavourite: serializer.fromJson<bool>(json['isFavourite']),
      colorValue: serializer.fromJson<int?>(json['colorValue']),
      notes: serializer.fromJson<String?>(json['notes']),
      portabilityNotes: serializer.fromJson<String?>(json['portabilityNotes']),
      excludeFromExpenses: serializer.fromJson<bool>(
        json['excludeFromExpenses'],
      ),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      remindersEnabled: serializer.fromJson<bool>(json['remindersEnabled']),
      repeatAfterDays: serializer.fromJson<int>(json['repeatAfterDays']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(
        $ConnectionsTable.$converterkind.toJson(kind),
      ),
      'serviceModel': serializer.toJson<String>(
        $ConnectionsTable.$converterserviceModel.toJson(serviceModel),
      ),
      'label': serializer.toJson<String?>(label),
      'ownerId': serializer.toJson<String?>(ownerId),
      'payerId': serializer.toJson<String?>(payerId),
      'deviceId': serializer.toJson<String?>(deviceId),
      'providerId': serializer.toJson<String?>(providerId),
      'countryIso': serializer.toJson<String>(countryIso),
      'serviceStatus': serializer.toJson<String>(
        $ConnectionsTable.$converterserviceStatus.toJson(serviceStatus),
      ),
      'description': serializer.toJson<String?>(description),
      'category': serializer.toJson<String>(
        $ConnectionsTable.$convertercategory.toJson(category),
      ),
      'isImportant': serializer.toJson<bool>(isImportant),
      'isFavourite': serializer.toJson<bool>(isFavourite),
      'colorValue': serializer.toJson<int?>(colorValue),
      'notes': serializer.toJson<String?>(notes),
      'portabilityNotes': serializer.toJson<String?>(portabilityNotes),
      'excludeFromExpenses': serializer.toJson<bool>(excludeFromExpenses),
      'isArchived': serializer.toJson<bool>(isArchived),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'remindersEnabled': serializer.toJson<bool>(remindersEnabled),
      'repeatAfterDays': serializer.toJson<int>(repeatAfterDays),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Connection copyWith({
    String? id,
    ConnectionKind? kind,
    ServiceModel? serviceModel,
    Value<String?> label = const Value.absent(),
    Value<String?> ownerId = const Value.absent(),
    Value<String?> payerId = const Value.absent(),
    Value<String?> deviceId = const Value.absent(),
    Value<String?> providerId = const Value.absent(),
    String? countryIso,
    ServiceStatus? serviceStatus,
    Value<String?> description = const Value.absent(),
    ConnectionCategory? category,
    bool? isImportant,
    bool? isFavourite,
    Value<int?> colorValue = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> portabilityNotes = const Value.absent(),
    bool? excludeFromExpenses,
    bool? isArchived,
    Value<DateTime?> archivedAt = const Value.absent(),
    bool? remindersEnabled,
    int? repeatAfterDays,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Connection(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    serviceModel: serviceModel ?? this.serviceModel,
    label: label.present ? label.value : this.label,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    payerId: payerId.present ? payerId.value : this.payerId,
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    providerId: providerId.present ? providerId.value : this.providerId,
    countryIso: countryIso ?? this.countryIso,
    serviceStatus: serviceStatus ?? this.serviceStatus,
    description: description.present ? description.value : this.description,
    category: category ?? this.category,
    isImportant: isImportant ?? this.isImportant,
    isFavourite: isFavourite ?? this.isFavourite,
    colorValue: colorValue.present ? colorValue.value : this.colorValue,
    notes: notes.present ? notes.value : this.notes,
    portabilityNotes: portabilityNotes.present
        ? portabilityNotes.value
        : this.portabilityNotes,
    excludeFromExpenses: excludeFromExpenses ?? this.excludeFromExpenses,
    isArchived: isArchived ?? this.isArchived,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    repeatAfterDays: repeatAfterDays ?? this.repeatAfterDays,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Connection copyWithCompanion(ConnectionsCompanion data) {
    return Connection(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      serviceModel: data.serviceModel.present
          ? data.serviceModel.value
          : this.serviceModel,
      label: data.label.present ? data.label.value : this.label,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      payerId: data.payerId.present ? data.payerId.value : this.payerId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      countryIso: data.countryIso.present
          ? data.countryIso.value
          : this.countryIso,
      serviceStatus: data.serviceStatus.present
          ? data.serviceStatus.value
          : this.serviceStatus,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      isImportant: data.isImportant.present
          ? data.isImportant.value
          : this.isImportant,
      isFavourite: data.isFavourite.present
          ? data.isFavourite.value
          : this.isFavourite,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      notes: data.notes.present ? data.notes.value : this.notes,
      portabilityNotes: data.portabilityNotes.present
          ? data.portabilityNotes.value
          : this.portabilityNotes,
      excludeFromExpenses: data.excludeFromExpenses.present
          ? data.excludeFromExpenses.value
          : this.excludeFromExpenses,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      remindersEnabled: data.remindersEnabled.present
          ? data.remindersEnabled.value
          : this.remindersEnabled,
      repeatAfterDays: data.repeatAfterDays.present
          ? data.repeatAfterDays.value
          : this.repeatAfterDays,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Connection(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('serviceModel: $serviceModel, ')
          ..write('label: $label, ')
          ..write('ownerId: $ownerId, ')
          ..write('payerId: $payerId, ')
          ..write('deviceId: $deviceId, ')
          ..write('providerId: $providerId, ')
          ..write('countryIso: $countryIso, ')
          ..write('serviceStatus: $serviceStatus, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('isImportant: $isImportant, ')
          ..write('isFavourite: $isFavourite, ')
          ..write('colorValue: $colorValue, ')
          ..write('notes: $notes, ')
          ..write('portabilityNotes: $portabilityNotes, ')
          ..write('excludeFromExpenses: $excludeFromExpenses, ')
          ..write('isArchived: $isArchived, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('repeatAfterDays: $repeatAfterDays, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    kind,
    serviceModel,
    label,
    ownerId,
    payerId,
    deviceId,
    providerId,
    countryIso,
    serviceStatus,
    description,
    category,
    isImportant,
    isFavourite,
    colorValue,
    notes,
    portabilityNotes,
    excludeFromExpenses,
    isArchived,
    archivedAt,
    remindersEnabled,
    repeatAfterDays,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Connection &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.serviceModel == this.serviceModel &&
          other.label == this.label &&
          other.ownerId == this.ownerId &&
          other.payerId == this.payerId &&
          other.deviceId == this.deviceId &&
          other.providerId == this.providerId &&
          other.countryIso == this.countryIso &&
          other.serviceStatus == this.serviceStatus &&
          other.description == this.description &&
          other.category == this.category &&
          other.isImportant == this.isImportant &&
          other.isFavourite == this.isFavourite &&
          other.colorValue == this.colorValue &&
          other.notes == this.notes &&
          other.portabilityNotes == this.portabilityNotes &&
          other.excludeFromExpenses == this.excludeFromExpenses &&
          other.isArchived == this.isArchived &&
          other.archivedAt == this.archivedAt &&
          other.remindersEnabled == this.remindersEnabled &&
          other.repeatAfterDays == this.repeatAfterDays &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ConnectionsCompanion extends UpdateCompanion<Connection> {
  final Value<String> id;
  final Value<ConnectionKind> kind;
  final Value<ServiceModel> serviceModel;
  final Value<String?> label;
  final Value<String?> ownerId;
  final Value<String?> payerId;
  final Value<String?> deviceId;
  final Value<String?> providerId;
  final Value<String> countryIso;
  final Value<ServiceStatus> serviceStatus;
  final Value<String?> description;
  final Value<ConnectionCategory> category;
  final Value<bool> isImportant;
  final Value<bool> isFavourite;
  final Value<int?> colorValue;
  final Value<String?> notes;
  final Value<String?> portabilityNotes;
  final Value<bool> excludeFromExpenses;
  final Value<bool> isArchived;
  final Value<DateTime?> archivedAt;
  final Value<bool> remindersEnabled;
  final Value<int> repeatAfterDays;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ConnectionsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.serviceModel = const Value.absent(),
    this.label = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.payerId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.providerId = const Value.absent(),
    this.countryIso = const Value.absent(),
    this.serviceStatus = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.isImportant = const Value.absent(),
    this.isFavourite = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.notes = const Value.absent(),
    this.portabilityNotes = const Value.absent(),
    this.excludeFromExpenses = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.repeatAfterDays = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConnectionsCompanion.insert({
    required String id,
    required ConnectionKind kind,
    required ServiceModel serviceModel,
    this.label = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.payerId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.providerId = const Value.absent(),
    required String countryIso,
    this.serviceStatus = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.isImportant = const Value.absent(),
    this.isFavourite = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.notes = const Value.absent(),
    this.portabilityNotes = const Value.absent(),
    this.excludeFromExpenses = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.repeatAfterDays = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       serviceModel = Value(serviceModel),
       countryIso = Value(countryIso),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Connection> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? serviceModel,
    Expression<String>? label,
    Expression<String>? ownerId,
    Expression<String>? payerId,
    Expression<String>? deviceId,
    Expression<String>? providerId,
    Expression<String>? countryIso,
    Expression<String>? serviceStatus,
    Expression<String>? description,
    Expression<String>? category,
    Expression<bool>? isImportant,
    Expression<bool>? isFavourite,
    Expression<int>? colorValue,
    Expression<String>? notes,
    Expression<String>? portabilityNotes,
    Expression<bool>? excludeFromExpenses,
    Expression<bool>? isArchived,
    Expression<DateTime>? archivedAt,
    Expression<bool>? remindersEnabled,
    Expression<int>? repeatAfterDays,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (serviceModel != null) 'service_model': serviceModel,
      if (label != null) 'label': label,
      if (ownerId != null) 'owner_id': ownerId,
      if (payerId != null) 'payer_id': payerId,
      if (deviceId != null) 'device_id': deviceId,
      if (providerId != null) 'provider_id': providerId,
      if (countryIso != null) 'country_iso': countryIso,
      if (serviceStatus != null) 'service_status': serviceStatus,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (isImportant != null) 'is_important': isImportant,
      if (isFavourite != null) 'is_favourite': isFavourite,
      if (colorValue != null) 'color_value': colorValue,
      if (notes != null) 'notes': notes,
      if (portabilityNotes != null) 'portability_notes': portabilityNotes,
      if (excludeFromExpenses != null)
        'exclude_from_expenses': excludeFromExpenses,
      if (isArchived != null) 'is_archived': isArchived,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (remindersEnabled != null) 'reminders_enabled': remindersEnabled,
      if (repeatAfterDays != null) 'repeat_after_days': repeatAfterDays,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConnectionsCompanion copyWith({
    Value<String>? id,
    Value<ConnectionKind>? kind,
    Value<ServiceModel>? serviceModel,
    Value<String?>? label,
    Value<String?>? ownerId,
    Value<String?>? payerId,
    Value<String?>? deviceId,
    Value<String?>? providerId,
    Value<String>? countryIso,
    Value<ServiceStatus>? serviceStatus,
    Value<String?>? description,
    Value<ConnectionCategory>? category,
    Value<bool>? isImportant,
    Value<bool>? isFavourite,
    Value<int?>? colorValue,
    Value<String?>? notes,
    Value<String?>? portabilityNotes,
    Value<bool>? excludeFromExpenses,
    Value<bool>? isArchived,
    Value<DateTime?>? archivedAt,
    Value<bool>? remindersEnabled,
    Value<int>? repeatAfterDays,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ConnectionsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      serviceModel: serviceModel ?? this.serviceModel,
      label: label ?? this.label,
      ownerId: ownerId ?? this.ownerId,
      payerId: payerId ?? this.payerId,
      deviceId: deviceId ?? this.deviceId,
      providerId: providerId ?? this.providerId,
      countryIso: countryIso ?? this.countryIso,
      serviceStatus: serviceStatus ?? this.serviceStatus,
      description: description ?? this.description,
      category: category ?? this.category,
      isImportant: isImportant ?? this.isImportant,
      isFavourite: isFavourite ?? this.isFavourite,
      colorValue: colorValue ?? this.colorValue,
      notes: notes ?? this.notes,
      portabilityNotes: portabilityNotes ?? this.portabilityNotes,
      excludeFromExpenses: excludeFromExpenses ?? this.excludeFromExpenses,
      isArchived: isArchived ?? this.isArchived,
      archivedAt: archivedAt ?? this.archivedAt,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      repeatAfterDays: repeatAfterDays ?? this.repeatAfterDays,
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
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ConnectionsTable.$converterkind.toSql(kind.value),
      );
    }
    if (serviceModel.present) {
      map['service_model'] = Variable<String>(
        $ConnectionsTable.$converterserviceModel.toSql(serviceModel.value),
      );
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (payerId.present) {
      map['payer_id'] = Variable<String>(payerId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (countryIso.present) {
      map['country_iso'] = Variable<String>(countryIso.value);
    }
    if (serviceStatus.present) {
      map['service_status'] = Variable<String>(
        $ConnectionsTable.$converterserviceStatus.toSql(serviceStatus.value),
      );
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $ConnectionsTable.$convertercategory.toSql(category.value),
      );
    }
    if (isImportant.present) {
      map['is_important'] = Variable<bool>(isImportant.value);
    }
    if (isFavourite.present) {
      map['is_favourite'] = Variable<bool>(isFavourite.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (portabilityNotes.present) {
      map['portability_notes'] = Variable<String>(portabilityNotes.value);
    }
    if (excludeFromExpenses.present) {
      map['exclude_from_expenses'] = Variable<bool>(excludeFromExpenses.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (remindersEnabled.present) {
      map['reminders_enabled'] = Variable<bool>(remindersEnabled.value);
    }
    if (repeatAfterDays.present) {
      map['repeat_after_days'] = Variable<int>(repeatAfterDays.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConnectionsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('serviceModel: $serviceModel, ')
          ..write('label: $label, ')
          ..write('ownerId: $ownerId, ')
          ..write('payerId: $payerId, ')
          ..write('deviceId: $deviceId, ')
          ..write('providerId: $providerId, ')
          ..write('countryIso: $countryIso, ')
          ..write('serviceStatus: $serviceStatus, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('isImportant: $isImportant, ')
          ..write('isFavourite: $isFavourite, ')
          ..write('colorValue: $colorValue, ')
          ..write('notes: $notes, ')
          ..write('portabilityNotes: $portabilityNotes, ')
          ..write('excludeFromExpenses: $excludeFromExpenses, ')
          ..write('isArchived: $isArchived, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('repeatAfterDays: $repeatAfterDays, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SimDetailsTable extends SimDetails
    with TableInfo<$SimDetailsTable, SimDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SimDetailsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _phoneNumberMeta = const VerificationMeta(
    'phoneNumber',
  );
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
    'phone_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _callingCodeMeta = const VerificationMeta(
    'callingCode',
  );
  @override
  late final GeneratedColumn<String> callingCode = GeneratedColumn<String>(
    'calling_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SimSlot, String> simSlot =
      GeneratedColumn<String>(
        'sim_slot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SimSlot.unassigned.name),
      ).withConverter<SimSlot>($SimDetailsTable.$convertersimSlot);
  @override
  late final GeneratedColumnWithTypeConverter<SimForm, String> simForm =
      GeneratedColumn<String>(
        'sim_form',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SimForm.nano.name),
      ).withConverter<SimForm>($SimDetailsTable.$convertersimForm);
  @override
  late final GeneratedColumnWithTypeConverter<SimUsage, String> usage =
      GeneratedColumn<String>(
        'usage',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SimUsage.voiceData.name),
      ).withConverter<SimUsage>($SimDetailsTable.$converterusage);
  static const VerificationMeta _iccidSuffixMeta = const VerificationMeta(
    'iccidSuffix',
  );
  @override
  late final GeneratedColumn<String> iccidSuffix = GeneratedColumn<String>(
    'iccid_suffix',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String>
  registrationDate = GeneratedColumn<String>(
    'registration_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<LocalDate?>($SimDetailsTable.$converterregistrationDaten);
  static const VerificationMeta _isVerifiedMeta = const VerificationMeta(
    'isVerified',
  );
  @override
  late final GeneratedColumn<bool> isVerified = GeneratedColumn<bool>(
    'is_verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_verified" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    connectionId,
    phoneNumber,
    callingCode,
    simSlot,
    simForm,
    usage,
    iccidSuffix,
    registrationDate,
    isVerified,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sim_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<SimDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('phone_number')) {
      context.handle(
        _phoneNumberMeta,
        phoneNumber.isAcceptableOrUnknown(
          data['phone_number']!,
          _phoneNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_phoneNumberMeta);
    }
    if (data.containsKey('calling_code')) {
      context.handle(
        _callingCodeMeta,
        callingCode.isAcceptableOrUnknown(
          data['calling_code']!,
          _callingCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_callingCodeMeta);
    }
    if (data.containsKey('iccid_suffix')) {
      context.handle(
        _iccidSuffixMeta,
        iccidSuffix.isAcceptableOrUnknown(
          data['iccid_suffix']!,
          _iccidSuffixMeta,
        ),
      );
    }
    if (data.containsKey('is_verified')) {
      context.handle(
        _isVerifiedMeta,
        isVerified.isAcceptableOrUnknown(data['is_verified']!, _isVerifiedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {connectionId};
  @override
  SimDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SimDetail(
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      )!,
      phoneNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_number'],
      )!,
      callingCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calling_code'],
      )!,
      simSlot: $SimDetailsTable.$convertersimSlot.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sim_slot'],
        )!,
      ),
      simForm: $SimDetailsTable.$convertersimForm.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sim_form'],
        )!,
      ),
      usage: $SimDetailsTable.$converterusage.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}usage'],
        )!,
      ),
      iccidSuffix: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}iccid_suffix'],
      ),
      registrationDate: $SimDetailsTable.$converterregistrationDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}registration_date'],
        ),
      ),
      isVerified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_verified'],
      )!,
    );
  }

  @override
  $SimDetailsTable createAlias(String alias) {
    return $SimDetailsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SimSlot, String, String> $convertersimSlot =
      const EnumNameConverter<SimSlot>(SimSlot.values);
  static JsonTypeConverter2<SimForm, String, String> $convertersimForm =
      const EnumNameConverter<SimForm>(SimForm.values);
  static JsonTypeConverter2<SimUsage, String, String> $converterusage =
      const EnumNameConverter<SimUsage>(SimUsage.values);
  static JsonTypeConverter2<LocalDate, String, String>
  $converterregistrationDate = const LocalDateConverter();
  static JsonTypeConverter2<LocalDate?, String?, String?>
  $converterregistrationDaten = JsonTypeConverter2.asNullable(
    $converterregistrationDate,
  );
}

class SimDetail extends DataClass implements Insertable<SimDetail> {
  final String connectionId;

  /// Normalised E.164 (`+919876543210`). Unique: duplicate numbers are
  /// rejected at the database level as well as in the form.
  final String phoneNumber;
  final String callingCode;
  final SimSlot simSlot;
  final SimForm simForm;
  final SimUsage usage;

  /// Optional last digits of the ICCID printed on the SIM card.
  final String? iccidSuffix;

  /// Registration / activation date, if known.
  final LocalDate? registrationDate;

  /// False when the user saved a number the bundled metadata couldn't
  /// validate (new number ranges, special services).
  final bool isVerified;
  const SimDetail({
    required this.connectionId,
    required this.phoneNumber,
    required this.callingCode,
    required this.simSlot,
    required this.simForm,
    required this.usage,
    this.iccidSuffix,
    this.registrationDate,
    required this.isVerified,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['connection_id'] = Variable<String>(connectionId);
    map['phone_number'] = Variable<String>(phoneNumber);
    map['calling_code'] = Variable<String>(callingCode);
    {
      map['sim_slot'] = Variable<String>(
        $SimDetailsTable.$convertersimSlot.toSql(simSlot),
      );
    }
    {
      map['sim_form'] = Variable<String>(
        $SimDetailsTable.$convertersimForm.toSql(simForm),
      );
    }
    {
      map['usage'] = Variable<String>(
        $SimDetailsTable.$converterusage.toSql(usage),
      );
    }
    if (!nullToAbsent || iccidSuffix != null) {
      map['iccid_suffix'] = Variable<String>(iccidSuffix);
    }
    if (!nullToAbsent || registrationDate != null) {
      map['registration_date'] = Variable<String>(
        $SimDetailsTable.$converterregistrationDaten.toSql(registrationDate),
      );
    }
    map['is_verified'] = Variable<bool>(isVerified);
    return map;
  }

  SimDetailsCompanion toCompanion(bool nullToAbsent) {
    return SimDetailsCompanion(
      connectionId: Value(connectionId),
      phoneNumber: Value(phoneNumber),
      callingCode: Value(callingCode),
      simSlot: Value(simSlot),
      simForm: Value(simForm),
      usage: Value(usage),
      iccidSuffix: iccidSuffix == null && nullToAbsent
          ? const Value.absent()
          : Value(iccidSuffix),
      registrationDate: registrationDate == null && nullToAbsent
          ? const Value.absent()
          : Value(registrationDate),
      isVerified: Value(isVerified),
    );
  }

  factory SimDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SimDetail(
      connectionId: serializer.fromJson<String>(json['connectionId']),
      phoneNumber: serializer.fromJson<String>(json['phoneNumber']),
      callingCode: serializer.fromJson<String>(json['callingCode']),
      simSlot: $SimDetailsTable.$convertersimSlot.fromJson(
        serializer.fromJson<String>(json['simSlot']),
      ),
      simForm: $SimDetailsTable.$convertersimForm.fromJson(
        serializer.fromJson<String>(json['simForm']),
      ),
      usage: $SimDetailsTable.$converterusage.fromJson(
        serializer.fromJson<String>(json['usage']),
      ),
      iccidSuffix: serializer.fromJson<String?>(json['iccidSuffix']),
      registrationDate: $SimDetailsTable.$converterregistrationDaten.fromJson(
        serializer.fromJson<String?>(json['registrationDate']),
      ),
      isVerified: serializer.fromJson<bool>(json['isVerified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'connectionId': serializer.toJson<String>(connectionId),
      'phoneNumber': serializer.toJson<String>(phoneNumber),
      'callingCode': serializer.toJson<String>(callingCode),
      'simSlot': serializer.toJson<String>(
        $SimDetailsTable.$convertersimSlot.toJson(simSlot),
      ),
      'simForm': serializer.toJson<String>(
        $SimDetailsTable.$convertersimForm.toJson(simForm),
      ),
      'usage': serializer.toJson<String>(
        $SimDetailsTable.$converterusage.toJson(usage),
      ),
      'iccidSuffix': serializer.toJson<String?>(iccidSuffix),
      'registrationDate': serializer.toJson<String?>(
        $SimDetailsTable.$converterregistrationDaten.toJson(registrationDate),
      ),
      'isVerified': serializer.toJson<bool>(isVerified),
    };
  }

  SimDetail copyWith({
    String? connectionId,
    String? phoneNumber,
    String? callingCode,
    SimSlot? simSlot,
    SimForm? simForm,
    SimUsage? usage,
    Value<String?> iccidSuffix = const Value.absent(),
    Value<LocalDate?> registrationDate = const Value.absent(),
    bool? isVerified,
  }) => SimDetail(
    connectionId: connectionId ?? this.connectionId,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    callingCode: callingCode ?? this.callingCode,
    simSlot: simSlot ?? this.simSlot,
    simForm: simForm ?? this.simForm,
    usage: usage ?? this.usage,
    iccidSuffix: iccidSuffix.present ? iccidSuffix.value : this.iccidSuffix,
    registrationDate: registrationDate.present
        ? registrationDate.value
        : this.registrationDate,
    isVerified: isVerified ?? this.isVerified,
  );
  SimDetail copyWithCompanion(SimDetailsCompanion data) {
    return SimDetail(
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      phoneNumber: data.phoneNumber.present
          ? data.phoneNumber.value
          : this.phoneNumber,
      callingCode: data.callingCode.present
          ? data.callingCode.value
          : this.callingCode,
      simSlot: data.simSlot.present ? data.simSlot.value : this.simSlot,
      simForm: data.simForm.present ? data.simForm.value : this.simForm,
      usage: data.usage.present ? data.usage.value : this.usage,
      iccidSuffix: data.iccidSuffix.present
          ? data.iccidSuffix.value
          : this.iccidSuffix,
      registrationDate: data.registrationDate.present
          ? data.registrationDate.value
          : this.registrationDate,
      isVerified: data.isVerified.present
          ? data.isVerified.value
          : this.isVerified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SimDetail(')
          ..write('connectionId: $connectionId, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('callingCode: $callingCode, ')
          ..write('simSlot: $simSlot, ')
          ..write('simForm: $simForm, ')
          ..write('usage: $usage, ')
          ..write('iccidSuffix: $iccidSuffix, ')
          ..write('registrationDate: $registrationDate, ')
          ..write('isVerified: $isVerified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    connectionId,
    phoneNumber,
    callingCode,
    simSlot,
    simForm,
    usage,
    iccidSuffix,
    registrationDate,
    isVerified,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SimDetail &&
          other.connectionId == this.connectionId &&
          other.phoneNumber == this.phoneNumber &&
          other.callingCode == this.callingCode &&
          other.simSlot == this.simSlot &&
          other.simForm == this.simForm &&
          other.usage == this.usage &&
          other.iccidSuffix == this.iccidSuffix &&
          other.registrationDate == this.registrationDate &&
          other.isVerified == this.isVerified);
}

class SimDetailsCompanion extends UpdateCompanion<SimDetail> {
  final Value<String> connectionId;
  final Value<String> phoneNumber;
  final Value<String> callingCode;
  final Value<SimSlot> simSlot;
  final Value<SimForm> simForm;
  final Value<SimUsage> usage;
  final Value<String?> iccidSuffix;
  final Value<LocalDate?> registrationDate;
  final Value<bool> isVerified;
  final Value<int> rowid;
  const SimDetailsCompanion({
    this.connectionId = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.callingCode = const Value.absent(),
    this.simSlot = const Value.absent(),
    this.simForm = const Value.absent(),
    this.usage = const Value.absent(),
    this.iccidSuffix = const Value.absent(),
    this.registrationDate = const Value.absent(),
    this.isVerified = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SimDetailsCompanion.insert({
    required String connectionId,
    required String phoneNumber,
    required String callingCode,
    this.simSlot = const Value.absent(),
    this.simForm = const Value.absent(),
    this.usage = const Value.absent(),
    this.iccidSuffix = const Value.absent(),
    this.registrationDate = const Value.absent(),
    this.isVerified = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : connectionId = Value(connectionId),
       phoneNumber = Value(phoneNumber),
       callingCode = Value(callingCode);
  static Insertable<SimDetail> custom({
    Expression<String>? connectionId,
    Expression<String>? phoneNumber,
    Expression<String>? callingCode,
    Expression<String>? simSlot,
    Expression<String>? simForm,
    Expression<String>? usage,
    Expression<String>? iccidSuffix,
    Expression<String>? registrationDate,
    Expression<bool>? isVerified,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (connectionId != null) 'connection_id': connectionId,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (callingCode != null) 'calling_code': callingCode,
      if (simSlot != null) 'sim_slot': simSlot,
      if (simForm != null) 'sim_form': simForm,
      if (usage != null) 'usage': usage,
      if (iccidSuffix != null) 'iccid_suffix': iccidSuffix,
      if (registrationDate != null) 'registration_date': registrationDate,
      if (isVerified != null) 'is_verified': isVerified,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SimDetailsCompanion copyWith({
    Value<String>? connectionId,
    Value<String>? phoneNumber,
    Value<String>? callingCode,
    Value<SimSlot>? simSlot,
    Value<SimForm>? simForm,
    Value<SimUsage>? usage,
    Value<String?>? iccidSuffix,
    Value<LocalDate?>? registrationDate,
    Value<bool>? isVerified,
    Value<int>? rowid,
  }) {
    return SimDetailsCompanion(
      connectionId: connectionId ?? this.connectionId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      callingCode: callingCode ?? this.callingCode,
      simSlot: simSlot ?? this.simSlot,
      simForm: simForm ?? this.simForm,
      usage: usage ?? this.usage,
      iccidSuffix: iccidSuffix ?? this.iccidSuffix,
      registrationDate: registrationDate ?? this.registrationDate,
      isVerified: isVerified ?? this.isVerified,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (callingCode.present) {
      map['calling_code'] = Variable<String>(callingCode.value);
    }
    if (simSlot.present) {
      map['sim_slot'] = Variable<String>(
        $SimDetailsTable.$convertersimSlot.toSql(simSlot.value),
      );
    }
    if (simForm.present) {
      map['sim_form'] = Variable<String>(
        $SimDetailsTable.$convertersimForm.toSql(simForm.value),
      );
    }
    if (usage.present) {
      map['usage'] = Variable<String>(
        $SimDetailsTable.$converterusage.toSql(usage.value),
      );
    }
    if (iccidSuffix.present) {
      map['iccid_suffix'] = Variable<String>(iccidSuffix.value);
    }
    if (registrationDate.present) {
      map['registration_date'] = Variable<String>(
        $SimDetailsTable.$converterregistrationDaten.toSql(
          registrationDate.value,
        ),
      );
    }
    if (isVerified.present) {
      map['is_verified'] = Variable<bool>(isVerified.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SimDetailsCompanion(')
          ..write('connectionId: $connectionId, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('callingCode: $callingCode, ')
          ..write('simSlot: $simSlot, ')
          ..write('simForm: $simForm, ')
          ..write('usage: $usage, ')
          ..write('iccidSuffix: $iccidSuffix, ')
          ..write('registrationDate: $registrationDate, ')
          ..write('isVerified: $isVerified, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LineDetailsTable extends LineDetails
    with TableInfo<$LineDetailsTable, LineDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LineDetailsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LineTechnology, String>
  technology = GeneratedColumn<String>(
    'technology',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(LineTechnology.fiber.name),
  ).withConverter<LineTechnology>($LineDetailsTable.$convertertechnology);
  static const VerificationMeta _accountNumberMeta = const VerificationMeta(
    'accountNumber',
  );
  @override
  late final GeneratedColumn<String> accountNumber = GeneratedColumn<String>(
    'account_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _registeredMobileMeta = const VerificationMeta(
    'registeredMobile',
  );
  @override
  late final GeneratedColumn<String> registeredMobile = GeneratedColumn<String>(
    'registered_mobile',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serviceAddressMeta = const VerificationMeta(
    'serviceAddress',
  );
  @override
  late final GeneratedColumn<String> serviceAddress = GeneratedColumn<String>(
    'service_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planNameMeta = const VerificationMeta(
    'planName',
  );
  @override
  late final GeneratedColumn<String> planName = GeneratedColumn<String>(
    'plan_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _downloadSpeedMeta = const VerificationMeta(
    'downloadSpeed',
  );
  @override
  late final GeneratedColumn<String> downloadSpeed = GeneratedColumn<String>(
    'download_speed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadSpeedMeta = const VerificationMeta(
    'uploadSpeed',
  );
  @override
  late final GeneratedColumn<String> uploadSpeed = GeneratedColumn<String>(
    'upload_speed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataAllowanceMeta = const VerificationMeta(
    'dataAllowance',
  );
  @override
  late final GeneratedColumn<String> dataAllowance = GeneratedColumn<String>(
    'data_allowance',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unlimitedDataMeta = const VerificationMeta(
    'unlimitedData',
  );
  @override
  late final GeneratedColumn<bool> unlimitedData = GeneratedColumn<bool>(
    'unlimited_data',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("unlimited_data" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _routerDetailsMeta = const VerificationMeta(
    'routerDetails',
  );
  @override
  late final GeneratedColumn<String> routerDetails = GeneratedColumn<String>(
    'router_details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String>
  installationDate = GeneratedColumn<String>(
    'installation_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<LocalDate?>($LineDetailsTable.$converterinstallationDaten);
  @override
  List<GeneratedColumn> get $columns => [
    connectionId,
    technology,
    accountNumber,
    registeredMobile,
    serviceAddress,
    planName,
    downloadSpeed,
    uploadSpeed,
    dataAllowance,
    unlimitedData,
    routerDetails,
    installationDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'line_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<LineDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('account_number')) {
      context.handle(
        _accountNumberMeta,
        accountNumber.isAcceptableOrUnknown(
          data['account_number']!,
          _accountNumberMeta,
        ),
      );
    }
    if (data.containsKey('registered_mobile')) {
      context.handle(
        _registeredMobileMeta,
        registeredMobile.isAcceptableOrUnknown(
          data['registered_mobile']!,
          _registeredMobileMeta,
        ),
      );
    }
    if (data.containsKey('service_address')) {
      context.handle(
        _serviceAddressMeta,
        serviceAddress.isAcceptableOrUnknown(
          data['service_address']!,
          _serviceAddressMeta,
        ),
      );
    }
    if (data.containsKey('plan_name')) {
      context.handle(
        _planNameMeta,
        planName.isAcceptableOrUnknown(data['plan_name']!, _planNameMeta),
      );
    }
    if (data.containsKey('download_speed')) {
      context.handle(
        _downloadSpeedMeta,
        downloadSpeed.isAcceptableOrUnknown(
          data['download_speed']!,
          _downloadSpeedMeta,
        ),
      );
    }
    if (data.containsKey('upload_speed')) {
      context.handle(
        _uploadSpeedMeta,
        uploadSpeed.isAcceptableOrUnknown(
          data['upload_speed']!,
          _uploadSpeedMeta,
        ),
      );
    }
    if (data.containsKey('data_allowance')) {
      context.handle(
        _dataAllowanceMeta,
        dataAllowance.isAcceptableOrUnknown(
          data['data_allowance']!,
          _dataAllowanceMeta,
        ),
      );
    }
    if (data.containsKey('unlimited_data')) {
      context.handle(
        _unlimitedDataMeta,
        unlimitedData.isAcceptableOrUnknown(
          data['unlimited_data']!,
          _unlimitedDataMeta,
        ),
      );
    }
    if (data.containsKey('router_details')) {
      context.handle(
        _routerDetailsMeta,
        routerDetails.isAcceptableOrUnknown(
          data['router_details']!,
          _routerDetailsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {connectionId};
  @override
  LineDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LineDetail(
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      )!,
      technology: $LineDetailsTable.$convertertechnology.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}technology'],
        )!,
      ),
      accountNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_number'],
      ),
      registeredMobile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registered_mobile'],
      ),
      serviceAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_address'],
      ),
      planName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_name'],
      ),
      downloadSpeed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}download_speed'],
      ),
      uploadSpeed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_speed'],
      ),
      dataAllowance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_allowance'],
      ),
      unlimitedData: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}unlimited_data'],
      )!,
      routerDetails: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}router_details'],
      ),
      installationDate: $LineDetailsTable.$converterinstallationDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}installation_date'],
        ),
      ),
    );
  }

  @override
  $LineDetailsTable createAlias(String alias) {
    return $LineDetailsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LineTechnology, String, String>
  $convertertechnology = const EnumNameConverter<LineTechnology>(
    LineTechnology.values,
  );
  static JsonTypeConverter2<LocalDate, String, String>
  $converterinstallationDate = const LocalDateConverter();
  static JsonTypeConverter2<LocalDate?, String?, String?>
  $converterinstallationDaten = JsonTypeConverter2.asNullable(
    $converterinstallationDate,
  );
}

class LineDetail extends DataClass implements Insertable<LineDetail> {
  final String connectionId;
  final LineTechnology technology;
  final String? accountNumber;

  /// Registered mobile number (E.164 when it parses, otherwise as typed).
  final String? registeredMobile;
  final String? serviceAddress;
  final String? planName;

  /// Free text such as "300 Mbps" so units stay as the provider states them.
  final String? downloadSpeed;
  final String? uploadSpeed;
  final String? dataAllowance;
  final bool unlimitedData;

  /// Router / ONT description when it isn't registered as a device.
  /// Wi-Fi passwords are deliberately not stored anywhere.
  final String? routerDetails;
  final LocalDate? installationDate;
  const LineDetail({
    required this.connectionId,
    required this.technology,
    this.accountNumber,
    this.registeredMobile,
    this.serviceAddress,
    this.planName,
    this.downloadSpeed,
    this.uploadSpeed,
    this.dataAllowance,
    required this.unlimitedData,
    this.routerDetails,
    this.installationDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['connection_id'] = Variable<String>(connectionId);
    {
      map['technology'] = Variable<String>(
        $LineDetailsTable.$convertertechnology.toSql(technology),
      );
    }
    if (!nullToAbsent || accountNumber != null) {
      map['account_number'] = Variable<String>(accountNumber);
    }
    if (!nullToAbsent || registeredMobile != null) {
      map['registered_mobile'] = Variable<String>(registeredMobile);
    }
    if (!nullToAbsent || serviceAddress != null) {
      map['service_address'] = Variable<String>(serviceAddress);
    }
    if (!nullToAbsent || planName != null) {
      map['plan_name'] = Variable<String>(planName);
    }
    if (!nullToAbsent || downloadSpeed != null) {
      map['download_speed'] = Variable<String>(downloadSpeed);
    }
    if (!nullToAbsent || uploadSpeed != null) {
      map['upload_speed'] = Variable<String>(uploadSpeed);
    }
    if (!nullToAbsent || dataAllowance != null) {
      map['data_allowance'] = Variable<String>(dataAllowance);
    }
    map['unlimited_data'] = Variable<bool>(unlimitedData);
    if (!nullToAbsent || routerDetails != null) {
      map['router_details'] = Variable<String>(routerDetails);
    }
    if (!nullToAbsent || installationDate != null) {
      map['installation_date'] = Variable<String>(
        $LineDetailsTable.$converterinstallationDaten.toSql(installationDate),
      );
    }
    return map;
  }

  LineDetailsCompanion toCompanion(bool nullToAbsent) {
    return LineDetailsCompanion(
      connectionId: Value(connectionId),
      technology: Value(technology),
      accountNumber: accountNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(accountNumber),
      registeredMobile: registeredMobile == null && nullToAbsent
          ? const Value.absent()
          : Value(registeredMobile),
      serviceAddress: serviceAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceAddress),
      planName: planName == null && nullToAbsent
          ? const Value.absent()
          : Value(planName),
      downloadSpeed: downloadSpeed == null && nullToAbsent
          ? const Value.absent()
          : Value(downloadSpeed),
      uploadSpeed: uploadSpeed == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadSpeed),
      dataAllowance: dataAllowance == null && nullToAbsent
          ? const Value.absent()
          : Value(dataAllowance),
      unlimitedData: Value(unlimitedData),
      routerDetails: routerDetails == null && nullToAbsent
          ? const Value.absent()
          : Value(routerDetails),
      installationDate: installationDate == null && nullToAbsent
          ? const Value.absent()
          : Value(installationDate),
    );
  }

  factory LineDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LineDetail(
      connectionId: serializer.fromJson<String>(json['connectionId']),
      technology: $LineDetailsTable.$convertertechnology.fromJson(
        serializer.fromJson<String>(json['technology']),
      ),
      accountNumber: serializer.fromJson<String?>(json['accountNumber']),
      registeredMobile: serializer.fromJson<String?>(json['registeredMobile']),
      serviceAddress: serializer.fromJson<String?>(json['serviceAddress']),
      planName: serializer.fromJson<String?>(json['planName']),
      downloadSpeed: serializer.fromJson<String?>(json['downloadSpeed']),
      uploadSpeed: serializer.fromJson<String?>(json['uploadSpeed']),
      dataAllowance: serializer.fromJson<String?>(json['dataAllowance']),
      unlimitedData: serializer.fromJson<bool>(json['unlimitedData']),
      routerDetails: serializer.fromJson<String?>(json['routerDetails']),
      installationDate: $LineDetailsTable.$converterinstallationDaten.fromJson(
        serializer.fromJson<String?>(json['installationDate']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'connectionId': serializer.toJson<String>(connectionId),
      'technology': serializer.toJson<String>(
        $LineDetailsTable.$convertertechnology.toJson(technology),
      ),
      'accountNumber': serializer.toJson<String?>(accountNumber),
      'registeredMobile': serializer.toJson<String?>(registeredMobile),
      'serviceAddress': serializer.toJson<String?>(serviceAddress),
      'planName': serializer.toJson<String?>(planName),
      'downloadSpeed': serializer.toJson<String?>(downloadSpeed),
      'uploadSpeed': serializer.toJson<String?>(uploadSpeed),
      'dataAllowance': serializer.toJson<String?>(dataAllowance),
      'unlimitedData': serializer.toJson<bool>(unlimitedData),
      'routerDetails': serializer.toJson<String?>(routerDetails),
      'installationDate': serializer.toJson<String?>(
        $LineDetailsTable.$converterinstallationDaten.toJson(installationDate),
      ),
    };
  }

  LineDetail copyWith({
    String? connectionId,
    LineTechnology? technology,
    Value<String?> accountNumber = const Value.absent(),
    Value<String?> registeredMobile = const Value.absent(),
    Value<String?> serviceAddress = const Value.absent(),
    Value<String?> planName = const Value.absent(),
    Value<String?> downloadSpeed = const Value.absent(),
    Value<String?> uploadSpeed = const Value.absent(),
    Value<String?> dataAllowance = const Value.absent(),
    bool? unlimitedData,
    Value<String?> routerDetails = const Value.absent(),
    Value<LocalDate?> installationDate = const Value.absent(),
  }) => LineDetail(
    connectionId: connectionId ?? this.connectionId,
    technology: technology ?? this.technology,
    accountNumber: accountNumber.present
        ? accountNumber.value
        : this.accountNumber,
    registeredMobile: registeredMobile.present
        ? registeredMobile.value
        : this.registeredMobile,
    serviceAddress: serviceAddress.present
        ? serviceAddress.value
        : this.serviceAddress,
    planName: planName.present ? planName.value : this.planName,
    downloadSpeed: downloadSpeed.present
        ? downloadSpeed.value
        : this.downloadSpeed,
    uploadSpeed: uploadSpeed.present ? uploadSpeed.value : this.uploadSpeed,
    dataAllowance: dataAllowance.present
        ? dataAllowance.value
        : this.dataAllowance,
    unlimitedData: unlimitedData ?? this.unlimitedData,
    routerDetails: routerDetails.present
        ? routerDetails.value
        : this.routerDetails,
    installationDate: installationDate.present
        ? installationDate.value
        : this.installationDate,
  );
  LineDetail copyWithCompanion(LineDetailsCompanion data) {
    return LineDetail(
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      technology: data.technology.present
          ? data.technology.value
          : this.technology,
      accountNumber: data.accountNumber.present
          ? data.accountNumber.value
          : this.accountNumber,
      registeredMobile: data.registeredMobile.present
          ? data.registeredMobile.value
          : this.registeredMobile,
      serviceAddress: data.serviceAddress.present
          ? data.serviceAddress.value
          : this.serviceAddress,
      planName: data.planName.present ? data.planName.value : this.planName,
      downloadSpeed: data.downloadSpeed.present
          ? data.downloadSpeed.value
          : this.downloadSpeed,
      uploadSpeed: data.uploadSpeed.present
          ? data.uploadSpeed.value
          : this.uploadSpeed,
      dataAllowance: data.dataAllowance.present
          ? data.dataAllowance.value
          : this.dataAllowance,
      unlimitedData: data.unlimitedData.present
          ? data.unlimitedData.value
          : this.unlimitedData,
      routerDetails: data.routerDetails.present
          ? data.routerDetails.value
          : this.routerDetails,
      installationDate: data.installationDate.present
          ? data.installationDate.value
          : this.installationDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LineDetail(')
          ..write('connectionId: $connectionId, ')
          ..write('technology: $technology, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('registeredMobile: $registeredMobile, ')
          ..write('serviceAddress: $serviceAddress, ')
          ..write('planName: $planName, ')
          ..write('downloadSpeed: $downloadSpeed, ')
          ..write('uploadSpeed: $uploadSpeed, ')
          ..write('dataAllowance: $dataAllowance, ')
          ..write('unlimitedData: $unlimitedData, ')
          ..write('routerDetails: $routerDetails, ')
          ..write('installationDate: $installationDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    connectionId,
    technology,
    accountNumber,
    registeredMobile,
    serviceAddress,
    planName,
    downloadSpeed,
    uploadSpeed,
    dataAllowance,
    unlimitedData,
    routerDetails,
    installationDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LineDetail &&
          other.connectionId == this.connectionId &&
          other.technology == this.technology &&
          other.accountNumber == this.accountNumber &&
          other.registeredMobile == this.registeredMobile &&
          other.serviceAddress == this.serviceAddress &&
          other.planName == this.planName &&
          other.downloadSpeed == this.downloadSpeed &&
          other.uploadSpeed == this.uploadSpeed &&
          other.dataAllowance == this.dataAllowance &&
          other.unlimitedData == this.unlimitedData &&
          other.routerDetails == this.routerDetails &&
          other.installationDate == this.installationDate);
}

class LineDetailsCompanion extends UpdateCompanion<LineDetail> {
  final Value<String> connectionId;
  final Value<LineTechnology> technology;
  final Value<String?> accountNumber;
  final Value<String?> registeredMobile;
  final Value<String?> serviceAddress;
  final Value<String?> planName;
  final Value<String?> downloadSpeed;
  final Value<String?> uploadSpeed;
  final Value<String?> dataAllowance;
  final Value<bool> unlimitedData;
  final Value<String?> routerDetails;
  final Value<LocalDate?> installationDate;
  final Value<int> rowid;
  const LineDetailsCompanion({
    this.connectionId = const Value.absent(),
    this.technology = const Value.absent(),
    this.accountNumber = const Value.absent(),
    this.registeredMobile = const Value.absent(),
    this.serviceAddress = const Value.absent(),
    this.planName = const Value.absent(),
    this.downloadSpeed = const Value.absent(),
    this.uploadSpeed = const Value.absent(),
    this.dataAllowance = const Value.absent(),
    this.unlimitedData = const Value.absent(),
    this.routerDetails = const Value.absent(),
    this.installationDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LineDetailsCompanion.insert({
    required String connectionId,
    this.technology = const Value.absent(),
    this.accountNumber = const Value.absent(),
    this.registeredMobile = const Value.absent(),
    this.serviceAddress = const Value.absent(),
    this.planName = const Value.absent(),
    this.downloadSpeed = const Value.absent(),
    this.uploadSpeed = const Value.absent(),
    this.dataAllowance = const Value.absent(),
    this.unlimitedData = const Value.absent(),
    this.routerDetails = const Value.absent(),
    this.installationDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : connectionId = Value(connectionId);
  static Insertable<LineDetail> custom({
    Expression<String>? connectionId,
    Expression<String>? technology,
    Expression<String>? accountNumber,
    Expression<String>? registeredMobile,
    Expression<String>? serviceAddress,
    Expression<String>? planName,
    Expression<String>? downloadSpeed,
    Expression<String>? uploadSpeed,
    Expression<String>? dataAllowance,
    Expression<bool>? unlimitedData,
    Expression<String>? routerDetails,
    Expression<String>? installationDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (connectionId != null) 'connection_id': connectionId,
      if (technology != null) 'technology': technology,
      if (accountNumber != null) 'account_number': accountNumber,
      if (registeredMobile != null) 'registered_mobile': registeredMobile,
      if (serviceAddress != null) 'service_address': serviceAddress,
      if (planName != null) 'plan_name': planName,
      if (downloadSpeed != null) 'download_speed': downloadSpeed,
      if (uploadSpeed != null) 'upload_speed': uploadSpeed,
      if (dataAllowance != null) 'data_allowance': dataAllowance,
      if (unlimitedData != null) 'unlimited_data': unlimitedData,
      if (routerDetails != null) 'router_details': routerDetails,
      if (installationDate != null) 'installation_date': installationDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LineDetailsCompanion copyWith({
    Value<String>? connectionId,
    Value<LineTechnology>? technology,
    Value<String?>? accountNumber,
    Value<String?>? registeredMobile,
    Value<String?>? serviceAddress,
    Value<String?>? planName,
    Value<String?>? downloadSpeed,
    Value<String?>? uploadSpeed,
    Value<String?>? dataAllowance,
    Value<bool>? unlimitedData,
    Value<String?>? routerDetails,
    Value<LocalDate?>? installationDate,
    Value<int>? rowid,
  }) {
    return LineDetailsCompanion(
      connectionId: connectionId ?? this.connectionId,
      technology: technology ?? this.technology,
      accountNumber: accountNumber ?? this.accountNumber,
      registeredMobile: registeredMobile ?? this.registeredMobile,
      serviceAddress: serviceAddress ?? this.serviceAddress,
      planName: planName ?? this.planName,
      downloadSpeed: downloadSpeed ?? this.downloadSpeed,
      uploadSpeed: uploadSpeed ?? this.uploadSpeed,
      dataAllowance: dataAllowance ?? this.dataAllowance,
      unlimitedData: unlimitedData ?? this.unlimitedData,
      routerDetails: routerDetails ?? this.routerDetails,
      installationDate: installationDate ?? this.installationDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (technology.present) {
      map['technology'] = Variable<String>(
        $LineDetailsTable.$convertertechnology.toSql(technology.value),
      );
    }
    if (accountNumber.present) {
      map['account_number'] = Variable<String>(accountNumber.value);
    }
    if (registeredMobile.present) {
      map['registered_mobile'] = Variable<String>(registeredMobile.value);
    }
    if (serviceAddress.present) {
      map['service_address'] = Variable<String>(serviceAddress.value);
    }
    if (planName.present) {
      map['plan_name'] = Variable<String>(planName.value);
    }
    if (downloadSpeed.present) {
      map['download_speed'] = Variable<String>(downloadSpeed.value);
    }
    if (uploadSpeed.present) {
      map['upload_speed'] = Variable<String>(uploadSpeed.value);
    }
    if (dataAllowance.present) {
      map['data_allowance'] = Variable<String>(dataAllowance.value);
    }
    if (unlimitedData.present) {
      map['unlimited_data'] = Variable<bool>(unlimitedData.value);
    }
    if (routerDetails.present) {
      map['router_details'] = Variable<String>(routerDetails.value);
    }
    if (installationDate.present) {
      map['installation_date'] = Variable<String>(
        $LineDetailsTable.$converterinstallationDaten.toSql(
          installationDate.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LineDetailsCompanion(')
          ..write('connectionId: $connectionId, ')
          ..write('technology: $technology, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('registeredMobile: $registeredMobile, ')
          ..write('serviceAddress: $serviceAddress, ')
          ..write('planName: $planName, ')
          ..write('downloadSpeed: $downloadSpeed, ')
          ..write('uploadSpeed: $uploadSpeed, ')
          ..write('dataAllowance: $dataAllowance, ')
          ..write('unlimitedData: $unlimitedData, ')
          ..write('routerDetails: $routerDetails, ')
          ..write('installationDate: $installationDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BillingPlansTable extends BillingPlans
    with TableInfo<$BillingPlansTable, BillingPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillingPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<BillingCycle, String> cycle =
      GeneratedColumn<String>(
        'cycle',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BillingCycle>($BillingPlansTable.$convertercycle);
  static const VerificationMeta _cycleDaysMeta = const VerificationMeta(
    'cycleDays',
  );
  @override
  late final GeneratedColumn<int> cycleDays = GeneratedColumn<int>(
    'cycle_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> nextDueDate =
      GeneratedColumn<String>(
        'next_due_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($BillingPlansTable.$converternextDueDate);
  static const VerificationMeta _billLeadDaysMeta = const VerificationMeta(
    'billLeadDays',
  );
  @override
  late final GeneratedColumn<int> billLeadDays = GeneratedColumn<int>(
    'bill_lead_days',
    aliasedName,
    false,
    check: () => ComparableExpr(billLeadDays).isBetweenValues(0, 60),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> renewalDate =
      GeneratedColumn<String>(
        'renewal_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($BillingPlansTable.$converterrenewalDaten);
  static const VerificationMeta _autoPayMeta = const VerificationMeta(
    'autoPay',
  );
  @override
  late final GeneratedColumn<bool> autoPay = GeneratedColumn<bool>(
    'auto_pay',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_pay" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    connectionId,
    amount,
    currency,
    cycle,
    cycleDays,
    nextDueDate,
    billLeadDays,
    renewalDate,
    autoPay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'billing_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillingPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('cycle_days')) {
      context.handle(
        _cycleDaysMeta,
        cycleDays.isAcceptableOrUnknown(data['cycle_days']!, _cycleDaysMeta),
      );
    }
    if (data.containsKey('bill_lead_days')) {
      context.handle(
        _billLeadDaysMeta,
        billLeadDays.isAcceptableOrUnknown(
          data['bill_lead_days']!,
          _billLeadDaysMeta,
        ),
      );
    }
    if (data.containsKey('auto_pay')) {
      context.handle(
        _autoPayMeta,
        autoPay.isAcceptableOrUnknown(data['auto_pay']!, _autoPayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {connectionId};
  @override
  BillingPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillingPlan(
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      cycle: $BillingPlansTable.$convertercycle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cycle'],
        )!,
      ),
      cycleDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_days'],
      ),
      nextDueDate: $BillingPlansTable.$converternextDueDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}next_due_date'],
        )!,
      ),
      billLeadDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill_lead_days'],
      )!,
      renewalDate: $BillingPlansTable.$converterrenewalDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}renewal_date'],
        ),
      ),
      autoPay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_pay'],
      )!,
    );
  }

  @override
  $BillingPlansTable createAlias(String alias) {
    return $BillingPlansTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BillingCycle, String, String> $convertercycle =
      const EnumNameConverter<BillingCycle>(BillingCycle.values);
  static JsonTypeConverter2<LocalDate, String, String> $converternextDueDate =
      const LocalDateConverter();
  static JsonTypeConverter2<LocalDate, String, String> $converterrenewalDate =
      const LocalDateConverter();
  static JsonTypeConverter2<LocalDate?, String?, String?>
  $converterrenewalDaten = JsonTypeConverter2.asNullable($converterrenewalDate);
}

class BillingPlan extends DataClass implements Insertable<BillingPlan> {
  final String connectionId;

  /// Expected bill amount per cycle in minor units (an estimate).
  final int amount;
  final String currency;
  final BillingCycle cycle;

  /// Cycle length when [cycle] is custom.
  final int? cycleDays;

  /// Next payment due date; advanced by one cycle when a bill is paid.
  final LocalDate nextDueDate;

  /// Bill is generated this many days before it is due.
  final int billLeadDays;

  /// End of a prepaid term (e.g. a 12-month broadband plan), if any.
  final LocalDate? renewalDate;
  final bool autoPay;
  const BillingPlan({
    required this.connectionId,
    required this.amount,
    required this.currency,
    required this.cycle,
    this.cycleDays,
    required this.nextDueDate,
    required this.billLeadDays,
    this.renewalDate,
    required this.autoPay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['connection_id'] = Variable<String>(connectionId);
    map['amount'] = Variable<int>(amount);
    map['currency'] = Variable<String>(currency);
    {
      map['cycle'] = Variable<String>(
        $BillingPlansTable.$convertercycle.toSql(cycle),
      );
    }
    if (!nullToAbsent || cycleDays != null) {
      map['cycle_days'] = Variable<int>(cycleDays);
    }
    {
      map['next_due_date'] = Variable<String>(
        $BillingPlansTable.$converternextDueDate.toSql(nextDueDate),
      );
    }
    map['bill_lead_days'] = Variable<int>(billLeadDays);
    if (!nullToAbsent || renewalDate != null) {
      map['renewal_date'] = Variable<String>(
        $BillingPlansTable.$converterrenewalDaten.toSql(renewalDate),
      );
    }
    map['auto_pay'] = Variable<bool>(autoPay);
    return map;
  }

  BillingPlansCompanion toCompanion(bool nullToAbsent) {
    return BillingPlansCompanion(
      connectionId: Value(connectionId),
      amount: Value(amount),
      currency: Value(currency),
      cycle: Value(cycle),
      cycleDays: cycleDays == null && nullToAbsent
          ? const Value.absent()
          : Value(cycleDays),
      nextDueDate: Value(nextDueDate),
      billLeadDays: Value(billLeadDays),
      renewalDate: renewalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(renewalDate),
      autoPay: Value(autoPay),
    );
  }

  factory BillingPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillingPlan(
      connectionId: serializer.fromJson<String>(json['connectionId']),
      amount: serializer.fromJson<int>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      cycle: $BillingPlansTable.$convertercycle.fromJson(
        serializer.fromJson<String>(json['cycle']),
      ),
      cycleDays: serializer.fromJson<int?>(json['cycleDays']),
      nextDueDate: $BillingPlansTable.$converternextDueDate.fromJson(
        serializer.fromJson<String>(json['nextDueDate']),
      ),
      billLeadDays: serializer.fromJson<int>(json['billLeadDays']),
      renewalDate: $BillingPlansTable.$converterrenewalDaten.fromJson(
        serializer.fromJson<String?>(json['renewalDate']),
      ),
      autoPay: serializer.fromJson<bool>(json['autoPay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'connectionId': serializer.toJson<String>(connectionId),
      'amount': serializer.toJson<int>(amount),
      'currency': serializer.toJson<String>(currency),
      'cycle': serializer.toJson<String>(
        $BillingPlansTable.$convertercycle.toJson(cycle),
      ),
      'cycleDays': serializer.toJson<int?>(cycleDays),
      'nextDueDate': serializer.toJson<String>(
        $BillingPlansTable.$converternextDueDate.toJson(nextDueDate),
      ),
      'billLeadDays': serializer.toJson<int>(billLeadDays),
      'renewalDate': serializer.toJson<String?>(
        $BillingPlansTable.$converterrenewalDaten.toJson(renewalDate),
      ),
      'autoPay': serializer.toJson<bool>(autoPay),
    };
  }

  BillingPlan copyWith({
    String? connectionId,
    int? amount,
    String? currency,
    BillingCycle? cycle,
    Value<int?> cycleDays = const Value.absent(),
    LocalDate? nextDueDate,
    int? billLeadDays,
    Value<LocalDate?> renewalDate = const Value.absent(),
    bool? autoPay,
  }) => BillingPlan(
    connectionId: connectionId ?? this.connectionId,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    cycle: cycle ?? this.cycle,
    cycleDays: cycleDays.present ? cycleDays.value : this.cycleDays,
    nextDueDate: nextDueDate ?? this.nextDueDate,
    billLeadDays: billLeadDays ?? this.billLeadDays,
    renewalDate: renewalDate.present ? renewalDate.value : this.renewalDate,
    autoPay: autoPay ?? this.autoPay,
  );
  BillingPlan copyWithCompanion(BillingPlansCompanion data) {
    return BillingPlan(
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      cycle: data.cycle.present ? data.cycle.value : this.cycle,
      cycleDays: data.cycleDays.present ? data.cycleDays.value : this.cycleDays,
      nextDueDate: data.nextDueDate.present
          ? data.nextDueDate.value
          : this.nextDueDate,
      billLeadDays: data.billLeadDays.present
          ? data.billLeadDays.value
          : this.billLeadDays,
      renewalDate: data.renewalDate.present
          ? data.renewalDate.value
          : this.renewalDate,
      autoPay: data.autoPay.present ? data.autoPay.value : this.autoPay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillingPlan(')
          ..write('connectionId: $connectionId, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('cycle: $cycle, ')
          ..write('cycleDays: $cycleDays, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('billLeadDays: $billLeadDays, ')
          ..write('renewalDate: $renewalDate, ')
          ..write('autoPay: $autoPay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    connectionId,
    amount,
    currency,
    cycle,
    cycleDays,
    nextDueDate,
    billLeadDays,
    renewalDate,
    autoPay,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillingPlan &&
          other.connectionId == this.connectionId &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.cycle == this.cycle &&
          other.cycleDays == this.cycleDays &&
          other.nextDueDate == this.nextDueDate &&
          other.billLeadDays == this.billLeadDays &&
          other.renewalDate == this.renewalDate &&
          other.autoPay == this.autoPay);
}

class BillingPlansCompanion extends UpdateCompanion<BillingPlan> {
  final Value<String> connectionId;
  final Value<int> amount;
  final Value<String> currency;
  final Value<BillingCycle> cycle;
  final Value<int?> cycleDays;
  final Value<LocalDate> nextDueDate;
  final Value<int> billLeadDays;
  final Value<LocalDate?> renewalDate;
  final Value<bool> autoPay;
  final Value<int> rowid;
  const BillingPlansCompanion({
    this.connectionId = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.cycle = const Value.absent(),
    this.cycleDays = const Value.absent(),
    this.nextDueDate = const Value.absent(),
    this.billLeadDays = const Value.absent(),
    this.renewalDate = const Value.absent(),
    this.autoPay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BillingPlansCompanion.insert({
    required String connectionId,
    required int amount,
    this.currency = const Value.absent(),
    required BillingCycle cycle,
    this.cycleDays = const Value.absent(),
    required LocalDate nextDueDate,
    this.billLeadDays = const Value.absent(),
    this.renewalDate = const Value.absent(),
    this.autoPay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : connectionId = Value(connectionId),
       amount = Value(amount),
       cycle = Value(cycle),
       nextDueDate = Value(nextDueDate);
  static Insertable<BillingPlan> custom({
    Expression<String>? connectionId,
    Expression<int>? amount,
    Expression<String>? currency,
    Expression<String>? cycle,
    Expression<int>? cycleDays,
    Expression<String>? nextDueDate,
    Expression<int>? billLeadDays,
    Expression<String>? renewalDate,
    Expression<bool>? autoPay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (connectionId != null) 'connection_id': connectionId,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (cycle != null) 'cycle': cycle,
      if (cycleDays != null) 'cycle_days': cycleDays,
      if (nextDueDate != null) 'next_due_date': nextDueDate,
      if (billLeadDays != null) 'bill_lead_days': billLeadDays,
      if (renewalDate != null) 'renewal_date': renewalDate,
      if (autoPay != null) 'auto_pay': autoPay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BillingPlansCompanion copyWith({
    Value<String>? connectionId,
    Value<int>? amount,
    Value<String>? currency,
    Value<BillingCycle>? cycle,
    Value<int?>? cycleDays,
    Value<LocalDate>? nextDueDate,
    Value<int>? billLeadDays,
    Value<LocalDate?>? renewalDate,
    Value<bool>? autoPay,
    Value<int>? rowid,
  }) {
    return BillingPlansCompanion(
      connectionId: connectionId ?? this.connectionId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      cycle: cycle ?? this.cycle,
      cycleDays: cycleDays ?? this.cycleDays,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      billLeadDays: billLeadDays ?? this.billLeadDays,
      renewalDate: renewalDate ?? this.renewalDate,
      autoPay: autoPay ?? this.autoPay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (cycle.present) {
      map['cycle'] = Variable<String>(
        $BillingPlansTable.$convertercycle.toSql(cycle.value),
      );
    }
    if (cycleDays.present) {
      map['cycle_days'] = Variable<int>(cycleDays.value);
    }
    if (nextDueDate.present) {
      map['next_due_date'] = Variable<String>(
        $BillingPlansTable.$converternextDueDate.toSql(nextDueDate.value),
      );
    }
    if (billLeadDays.present) {
      map['bill_lead_days'] = Variable<int>(billLeadDays.value);
    }
    if (renewalDate.present) {
      map['renewal_date'] = Variable<String>(
        $BillingPlansTable.$converterrenewalDaten.toSql(renewalDate.value),
      );
    }
    if (autoPay.present) {
      map['auto_pay'] = Variable<bool>(autoPay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillingPlansCompanion(')
          ..write('connectionId: $connectionId, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('cycle: $cycle, ')
          ..write('cycleDays: $cycleDays, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('billLeadDays: $billLeadDays, ')
          ..write('renewalDate: $renewalDate, ')
          ..write('autoPay: $autoPay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RechargesTable extends Recharges
    with TableInfo<$RechargesTable, Recharge> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RechargesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _payerIdMeta = const VerificationMeta(
    'payerId',
  );
  @override
  late final GeneratedColumn<String> payerId = GeneratedColumn<String>(
    'payer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES owners (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> rechargeDate =
      GeneratedColumn<String>(
        'recharge_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($RechargesTable.$converterrechargeDate);
  @override
  late final GeneratedColumnWithTypeConverter<ValidityKind, String>
  validityKind = GeneratedColumn<String>(
    'validity_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ValidityKind>($RechargesTable.$convertervalidityKind);
  static const VerificationMeta _validityValueMeta = const VerificationMeta(
    'validityValue',
  );
  @override
  late final GeneratedColumn<int> validityValue = GeneratedColumn<int>(
    'validity_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> expiryDate =
      GeneratedColumn<String>(
        'expiry_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($RechargesTable.$converterexpiryDaten);
  static const VerificationMeta _expiryOverriddenMeta = const VerificationMeta(
    'expiryOverridden',
  );
  @override
  late final GeneratedColumn<bool> expiryOverridden = GeneratedColumn<bool>(
    'expiry_overridden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("expiry_overridden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isUnlimitedMeta = const VerificationMeta(
    'isUnlimited',
  );
  @override
  late final GeneratedColumn<bool> isUnlimited = GeneratedColumn<bool>(
    'is_unlimited',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_unlimited" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RechargePlanType, String>
  planType = GeneratedColumn<String>(
    'plan_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(RechargePlanType.combo.name),
  ).withConverter<RechargePlanType>($RechargesTable.$converterplanType);
  static const VerificationMeta _planNameMeta = const VerificationMeta(
    'planName',
  );
  @override
  late final GeneratedColumn<String> planName = GeneratedColumn<String>(
    'plan_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planDescriptionMeta = const VerificationMeta(
    'planDescription',
  );
  @override
  late final GeneratedColumn<String> planDescription = GeneratedColumn<String>(
    'plan_description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _autoRenewMeta = const VerificationMeta(
    'autoRenew',
  );
  @override
  late final GeneratedColumn<bool> autoRenew = GeneratedColumn<bool>(
    'auto_renew',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_renew" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _expiryMinutesMeta = const VerificationMeta(
    'expiryMinutes',
  );
  @override
  late final GeneratedColumn<int> expiryMinutes = GeneratedColumn<int>(
    'expiry_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataAllowanceMeta = const VerificationMeta(
    'dataAllowance',
  );
  @override
  late final GeneratedColumn<String> dataAllowance = GeneratedColumn<String>(
    'data_allowance',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _callingBenefitsMeta = const VerificationMeta(
    'callingBenefits',
  );
  @override
  late final GeneratedColumn<String> callingBenefits = GeneratedColumn<String>(
    'calling_benefits',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _smsBenefitsMeta = const VerificationMeta(
    'smsBenefits',
  );
  @override
  late final GeneratedColumn<String> smsBenefits = GeneratedColumn<String>(
    'sms_benefits',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transactionRefMeta = const VerificationMeta(
    'transactionRef',
  );
  @override
  late final GeneratedColumn<String> transactionRef = GeneratedColumn<String>(
    'transaction_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  late final GeneratedColumnWithTypeConverter<RecordSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(RecordSource.manual.name),
      ).withConverter<RecordSource>($RechargesTable.$convertersource);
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
    connectionId,
    payerId,
    amount,
    currency,
    rechargeDate,
    validityKind,
    validityValue,
    expiryDate,
    expiryOverridden,
    isUnlimited,
    planType,
    planName,
    planDescription,
    autoRenew,
    expiryMinutes,
    dataAllowance,
    callingBenefits,
    smsBenefits,
    transactionRef,
    notes,
    source,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recharges';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recharge> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('payer_id')) {
      context.handle(
        _payerIdMeta,
        payerId.isAcceptableOrUnknown(data['payer_id']!, _payerIdMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('validity_value')) {
      context.handle(
        _validityValueMeta,
        validityValue.isAcceptableOrUnknown(
          data['validity_value']!,
          _validityValueMeta,
        ),
      );
    }
    if (data.containsKey('expiry_overridden')) {
      context.handle(
        _expiryOverriddenMeta,
        expiryOverridden.isAcceptableOrUnknown(
          data['expiry_overridden']!,
          _expiryOverriddenMeta,
        ),
      );
    }
    if (data.containsKey('is_unlimited')) {
      context.handle(
        _isUnlimitedMeta,
        isUnlimited.isAcceptableOrUnknown(
          data['is_unlimited']!,
          _isUnlimitedMeta,
        ),
      );
    }
    if (data.containsKey('plan_name')) {
      context.handle(
        _planNameMeta,
        planName.isAcceptableOrUnknown(data['plan_name']!, _planNameMeta),
      );
    }
    if (data.containsKey('plan_description')) {
      context.handle(
        _planDescriptionMeta,
        planDescription.isAcceptableOrUnknown(
          data['plan_description']!,
          _planDescriptionMeta,
        ),
      );
    }
    if (data.containsKey('auto_renew')) {
      context.handle(
        _autoRenewMeta,
        autoRenew.isAcceptableOrUnknown(data['auto_renew']!, _autoRenewMeta),
      );
    }
    if (data.containsKey('expiry_minutes')) {
      context.handle(
        _expiryMinutesMeta,
        expiryMinutes.isAcceptableOrUnknown(
          data['expiry_minutes']!,
          _expiryMinutesMeta,
        ),
      );
    }
    if (data.containsKey('data_allowance')) {
      context.handle(
        _dataAllowanceMeta,
        dataAllowance.isAcceptableOrUnknown(
          data['data_allowance']!,
          _dataAllowanceMeta,
        ),
      );
    }
    if (data.containsKey('calling_benefits')) {
      context.handle(
        _callingBenefitsMeta,
        callingBenefits.isAcceptableOrUnknown(
          data['calling_benefits']!,
          _callingBenefitsMeta,
        ),
      );
    }
    if (data.containsKey('sms_benefits')) {
      context.handle(
        _smsBenefitsMeta,
        smsBenefits.isAcceptableOrUnknown(
          data['sms_benefits']!,
          _smsBenefitsMeta,
        ),
      );
    }
    if (data.containsKey('transaction_ref')) {
      context.handle(
        _transactionRefMeta,
        transactionRef.isAcceptableOrUnknown(
          data['transaction_ref']!,
          _transactionRefMeta,
        ),
      );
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
  Recharge map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recharge(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      )!,
      payerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payer_id'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      rechargeDate: $RechargesTable.$converterrechargeDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}recharge_date'],
        )!,
      ),
      validityKind: $RechargesTable.$convertervalidityKind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}validity_kind'],
        )!,
      ),
      validityValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}validity_value'],
      ),
      expiryDate: $RechargesTable.$converterexpiryDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}expiry_date'],
        ),
      ),
      expiryOverridden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}expiry_overridden'],
      )!,
      isUnlimited: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_unlimited'],
      )!,
      planType: $RechargesTable.$converterplanType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}plan_type'],
        )!,
      ),
      planName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_name'],
      ),
      planDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_description'],
      ),
      autoRenew: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_renew'],
      )!,
      expiryMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expiry_minutes'],
      ),
      dataAllowance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_allowance'],
      ),
      callingBenefits: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calling_benefits'],
      ),
      smsBenefits: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sms_benefits'],
      ),
      transactionRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_ref'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      source: $RechargesTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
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
  $RechargesTable createAlias(String alias) {
    return $RechargesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LocalDate, String, String> $converterrechargeDate =
      const LocalDateConverter();
  static JsonTypeConverter2<ValidityKind, String, String>
  $convertervalidityKind = const EnumNameConverter<ValidityKind>(
    ValidityKind.values,
  );
  static JsonTypeConverter2<LocalDate, String, String> $converterexpiryDate =
      const LocalDateConverter();
  static JsonTypeConverter2<LocalDate?, String?, String?>
  $converterexpiryDaten = JsonTypeConverter2.asNullable($converterexpiryDate);
  static JsonTypeConverter2<RechargePlanType, String, String>
  $converterplanType = const EnumNameConverter<RechargePlanType>(
    RechargePlanType.values,
  );
  static JsonTypeConverter2<RecordSource, String, String> $convertersource =
      const EnumNameConverter<RecordSource>(RecordSource.values);
}

class Recharge extends DataClass implements Insertable<Recharge> {
  final String id;

  /// `restrict`: financial records are never removed by a cascade.
  final String connectionId;
  final String? payerId;

  /// Minor currency units (paise / cents).
  final int amount;
  final String currency;
  final LocalDate rechargeDate;
  final ValidityKind validityKind;

  /// Number of days or months, depending on [validityKind].
  final int? validityValue;

  /// Last valid day (inclusive). Null when the plan does not expire.
  final LocalDate? expiryDate;
  final bool expiryOverridden;
  final bool isUnlimited;

  /// Voice + data, voice-only, data-only or top-up. Added in schema 2.
  final RechargePlanType planType;
  final String? planName;
  final String? planDescription;

  /// The same plan starts again automatically when this one expires.
  /// Added in schema 3.
  final bool autoRenew;

  /// Exact expiry time on the expiry date, in minutes after midnight, when
  /// the operator states one (e.g. 23:59). Added in schema 3.
  final int? expiryMinutes;
  final String? dataAllowance;
  final String? callingBenefits;
  final String? smsBenefits;
  final String? transactionRef;
  final String? notes;
  final RecordSource source;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Recharge({
    required this.id,
    required this.connectionId,
    this.payerId,
    required this.amount,
    required this.currency,
    required this.rechargeDate,
    required this.validityKind,
    this.validityValue,
    this.expiryDate,
    required this.expiryOverridden,
    required this.isUnlimited,
    required this.planType,
    this.planName,
    this.planDescription,
    required this.autoRenew,
    this.expiryMinutes,
    this.dataAllowance,
    this.callingBenefits,
    this.smsBenefits,
    this.transactionRef,
    this.notes,
    required this.source,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['connection_id'] = Variable<String>(connectionId);
    if (!nullToAbsent || payerId != null) {
      map['payer_id'] = Variable<String>(payerId);
    }
    map['amount'] = Variable<int>(amount);
    map['currency'] = Variable<String>(currency);
    {
      map['recharge_date'] = Variable<String>(
        $RechargesTable.$converterrechargeDate.toSql(rechargeDate),
      );
    }
    {
      map['validity_kind'] = Variable<String>(
        $RechargesTable.$convertervalidityKind.toSql(validityKind),
      );
    }
    if (!nullToAbsent || validityValue != null) {
      map['validity_value'] = Variable<int>(validityValue);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(
        $RechargesTable.$converterexpiryDaten.toSql(expiryDate),
      );
    }
    map['expiry_overridden'] = Variable<bool>(expiryOverridden);
    map['is_unlimited'] = Variable<bool>(isUnlimited);
    {
      map['plan_type'] = Variable<String>(
        $RechargesTable.$converterplanType.toSql(planType),
      );
    }
    if (!nullToAbsent || planName != null) {
      map['plan_name'] = Variable<String>(planName);
    }
    if (!nullToAbsent || planDescription != null) {
      map['plan_description'] = Variable<String>(planDescription);
    }
    map['auto_renew'] = Variable<bool>(autoRenew);
    if (!nullToAbsent || expiryMinutes != null) {
      map['expiry_minutes'] = Variable<int>(expiryMinutes);
    }
    if (!nullToAbsent || dataAllowance != null) {
      map['data_allowance'] = Variable<String>(dataAllowance);
    }
    if (!nullToAbsent || callingBenefits != null) {
      map['calling_benefits'] = Variable<String>(callingBenefits);
    }
    if (!nullToAbsent || smsBenefits != null) {
      map['sms_benefits'] = Variable<String>(smsBenefits);
    }
    if (!nullToAbsent || transactionRef != null) {
      map['transaction_ref'] = Variable<String>(transactionRef);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    {
      map['source'] = Variable<String>(
        $RechargesTable.$convertersource.toSql(source),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RechargesCompanion toCompanion(bool nullToAbsent) {
    return RechargesCompanion(
      id: Value(id),
      connectionId: Value(connectionId),
      payerId: payerId == null && nullToAbsent
          ? const Value.absent()
          : Value(payerId),
      amount: Value(amount),
      currency: Value(currency),
      rechargeDate: Value(rechargeDate),
      validityKind: Value(validityKind),
      validityValue: validityValue == null && nullToAbsent
          ? const Value.absent()
          : Value(validityValue),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      expiryOverridden: Value(expiryOverridden),
      isUnlimited: Value(isUnlimited),
      planType: Value(planType),
      planName: planName == null && nullToAbsent
          ? const Value.absent()
          : Value(planName),
      planDescription: planDescription == null && nullToAbsent
          ? const Value.absent()
          : Value(planDescription),
      autoRenew: Value(autoRenew),
      expiryMinutes: expiryMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryMinutes),
      dataAllowance: dataAllowance == null && nullToAbsent
          ? const Value.absent()
          : Value(dataAllowance),
      callingBenefits: callingBenefits == null && nullToAbsent
          ? const Value.absent()
          : Value(callingBenefits),
      smsBenefits: smsBenefits == null && nullToAbsent
          ? const Value.absent()
          : Value(smsBenefits),
      transactionRef: transactionRef == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionRef),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      source: Value(source),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Recharge.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recharge(
      id: serializer.fromJson<String>(json['id']),
      connectionId: serializer.fromJson<String>(json['connectionId']),
      payerId: serializer.fromJson<String?>(json['payerId']),
      amount: serializer.fromJson<int>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      rechargeDate: $RechargesTable.$converterrechargeDate.fromJson(
        serializer.fromJson<String>(json['rechargeDate']),
      ),
      validityKind: $RechargesTable.$convertervalidityKind.fromJson(
        serializer.fromJson<String>(json['validityKind']),
      ),
      validityValue: serializer.fromJson<int?>(json['validityValue']),
      expiryDate: $RechargesTable.$converterexpiryDaten.fromJson(
        serializer.fromJson<String?>(json['expiryDate']),
      ),
      expiryOverridden: serializer.fromJson<bool>(json['expiryOverridden']),
      isUnlimited: serializer.fromJson<bool>(json['isUnlimited']),
      planType: $RechargesTable.$converterplanType.fromJson(
        serializer.fromJson<String>(json['planType']),
      ),
      planName: serializer.fromJson<String?>(json['planName']),
      planDescription: serializer.fromJson<String?>(json['planDescription']),
      autoRenew: serializer.fromJson<bool>(json['autoRenew']),
      expiryMinutes: serializer.fromJson<int?>(json['expiryMinutes']),
      dataAllowance: serializer.fromJson<String?>(json['dataAllowance']),
      callingBenefits: serializer.fromJson<String?>(json['callingBenefits']),
      smsBenefits: serializer.fromJson<String?>(json['smsBenefits']),
      transactionRef: serializer.fromJson<String?>(json['transactionRef']),
      notes: serializer.fromJson<String?>(json['notes']),
      source: $RechargesTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'connectionId': serializer.toJson<String>(connectionId),
      'payerId': serializer.toJson<String?>(payerId),
      'amount': serializer.toJson<int>(amount),
      'currency': serializer.toJson<String>(currency),
      'rechargeDate': serializer.toJson<String>(
        $RechargesTable.$converterrechargeDate.toJson(rechargeDate),
      ),
      'validityKind': serializer.toJson<String>(
        $RechargesTable.$convertervalidityKind.toJson(validityKind),
      ),
      'validityValue': serializer.toJson<int?>(validityValue),
      'expiryDate': serializer.toJson<String?>(
        $RechargesTable.$converterexpiryDaten.toJson(expiryDate),
      ),
      'expiryOverridden': serializer.toJson<bool>(expiryOverridden),
      'isUnlimited': serializer.toJson<bool>(isUnlimited),
      'planType': serializer.toJson<String>(
        $RechargesTable.$converterplanType.toJson(planType),
      ),
      'planName': serializer.toJson<String?>(planName),
      'planDescription': serializer.toJson<String?>(planDescription),
      'autoRenew': serializer.toJson<bool>(autoRenew),
      'expiryMinutes': serializer.toJson<int?>(expiryMinutes),
      'dataAllowance': serializer.toJson<String?>(dataAllowance),
      'callingBenefits': serializer.toJson<String?>(callingBenefits),
      'smsBenefits': serializer.toJson<String?>(smsBenefits),
      'transactionRef': serializer.toJson<String?>(transactionRef),
      'notes': serializer.toJson<String?>(notes),
      'source': serializer.toJson<String>(
        $RechargesTable.$convertersource.toJson(source),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Recharge copyWith({
    String? id,
    String? connectionId,
    Value<String?> payerId = const Value.absent(),
    int? amount,
    String? currency,
    LocalDate? rechargeDate,
    ValidityKind? validityKind,
    Value<int?> validityValue = const Value.absent(),
    Value<LocalDate?> expiryDate = const Value.absent(),
    bool? expiryOverridden,
    bool? isUnlimited,
    RechargePlanType? planType,
    Value<String?> planName = const Value.absent(),
    Value<String?> planDescription = const Value.absent(),
    bool? autoRenew,
    Value<int?> expiryMinutes = const Value.absent(),
    Value<String?> dataAllowance = const Value.absent(),
    Value<String?> callingBenefits = const Value.absent(),
    Value<String?> smsBenefits = const Value.absent(),
    Value<String?> transactionRef = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    RecordSource? source,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Recharge(
    id: id ?? this.id,
    connectionId: connectionId ?? this.connectionId,
    payerId: payerId.present ? payerId.value : this.payerId,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    rechargeDate: rechargeDate ?? this.rechargeDate,
    validityKind: validityKind ?? this.validityKind,
    validityValue: validityValue.present
        ? validityValue.value
        : this.validityValue,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    expiryOverridden: expiryOverridden ?? this.expiryOverridden,
    isUnlimited: isUnlimited ?? this.isUnlimited,
    planType: planType ?? this.planType,
    planName: planName.present ? planName.value : this.planName,
    planDescription: planDescription.present
        ? planDescription.value
        : this.planDescription,
    autoRenew: autoRenew ?? this.autoRenew,
    expiryMinutes: expiryMinutes.present
        ? expiryMinutes.value
        : this.expiryMinutes,
    dataAllowance: dataAllowance.present
        ? dataAllowance.value
        : this.dataAllowance,
    callingBenefits: callingBenefits.present
        ? callingBenefits.value
        : this.callingBenefits,
    smsBenefits: smsBenefits.present ? smsBenefits.value : this.smsBenefits,
    transactionRef: transactionRef.present
        ? transactionRef.value
        : this.transactionRef,
    notes: notes.present ? notes.value : this.notes,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Recharge copyWithCompanion(RechargesCompanion data) {
    return Recharge(
      id: data.id.present ? data.id.value : this.id,
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      payerId: data.payerId.present ? data.payerId.value : this.payerId,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      rechargeDate: data.rechargeDate.present
          ? data.rechargeDate.value
          : this.rechargeDate,
      validityKind: data.validityKind.present
          ? data.validityKind.value
          : this.validityKind,
      validityValue: data.validityValue.present
          ? data.validityValue.value
          : this.validityValue,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      expiryOverridden: data.expiryOverridden.present
          ? data.expiryOverridden.value
          : this.expiryOverridden,
      isUnlimited: data.isUnlimited.present
          ? data.isUnlimited.value
          : this.isUnlimited,
      planType: data.planType.present ? data.planType.value : this.planType,
      planName: data.planName.present ? data.planName.value : this.planName,
      planDescription: data.planDescription.present
          ? data.planDescription.value
          : this.planDescription,
      autoRenew: data.autoRenew.present ? data.autoRenew.value : this.autoRenew,
      expiryMinutes: data.expiryMinutes.present
          ? data.expiryMinutes.value
          : this.expiryMinutes,
      dataAllowance: data.dataAllowance.present
          ? data.dataAllowance.value
          : this.dataAllowance,
      callingBenefits: data.callingBenefits.present
          ? data.callingBenefits.value
          : this.callingBenefits,
      smsBenefits: data.smsBenefits.present
          ? data.smsBenefits.value
          : this.smsBenefits,
      transactionRef: data.transactionRef.present
          ? data.transactionRef.value
          : this.transactionRef,
      notes: data.notes.present ? data.notes.value : this.notes,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recharge(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('payerId: $payerId, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('rechargeDate: $rechargeDate, ')
          ..write('validityKind: $validityKind, ')
          ..write('validityValue: $validityValue, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('expiryOverridden: $expiryOverridden, ')
          ..write('isUnlimited: $isUnlimited, ')
          ..write('planType: $planType, ')
          ..write('planName: $planName, ')
          ..write('planDescription: $planDescription, ')
          ..write('autoRenew: $autoRenew, ')
          ..write('expiryMinutes: $expiryMinutes, ')
          ..write('dataAllowance: $dataAllowance, ')
          ..write('callingBenefits: $callingBenefits, ')
          ..write('smsBenefits: $smsBenefits, ')
          ..write('transactionRef: $transactionRef, ')
          ..write('notes: $notes, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    connectionId,
    payerId,
    amount,
    currency,
    rechargeDate,
    validityKind,
    validityValue,
    expiryDate,
    expiryOverridden,
    isUnlimited,
    planType,
    planName,
    planDescription,
    autoRenew,
    expiryMinutes,
    dataAllowance,
    callingBenefits,
    smsBenefits,
    transactionRef,
    notes,
    source,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recharge &&
          other.id == this.id &&
          other.connectionId == this.connectionId &&
          other.payerId == this.payerId &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.rechargeDate == this.rechargeDate &&
          other.validityKind == this.validityKind &&
          other.validityValue == this.validityValue &&
          other.expiryDate == this.expiryDate &&
          other.expiryOverridden == this.expiryOverridden &&
          other.isUnlimited == this.isUnlimited &&
          other.planType == this.planType &&
          other.planName == this.planName &&
          other.planDescription == this.planDescription &&
          other.autoRenew == this.autoRenew &&
          other.expiryMinutes == this.expiryMinutes &&
          other.dataAllowance == this.dataAllowance &&
          other.callingBenefits == this.callingBenefits &&
          other.smsBenefits == this.smsBenefits &&
          other.transactionRef == this.transactionRef &&
          other.notes == this.notes &&
          other.source == this.source &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RechargesCompanion extends UpdateCompanion<Recharge> {
  final Value<String> id;
  final Value<String> connectionId;
  final Value<String?> payerId;
  final Value<int> amount;
  final Value<String> currency;
  final Value<LocalDate> rechargeDate;
  final Value<ValidityKind> validityKind;
  final Value<int?> validityValue;
  final Value<LocalDate?> expiryDate;
  final Value<bool> expiryOverridden;
  final Value<bool> isUnlimited;
  final Value<RechargePlanType> planType;
  final Value<String?> planName;
  final Value<String?> planDescription;
  final Value<bool> autoRenew;
  final Value<int?> expiryMinutes;
  final Value<String?> dataAllowance;
  final Value<String?> callingBenefits;
  final Value<String?> smsBenefits;
  final Value<String?> transactionRef;
  final Value<String?> notes;
  final Value<RecordSource> source;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RechargesCompanion({
    this.id = const Value.absent(),
    this.connectionId = const Value.absent(),
    this.payerId = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.rechargeDate = const Value.absent(),
    this.validityKind = const Value.absent(),
    this.validityValue = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.expiryOverridden = const Value.absent(),
    this.isUnlimited = const Value.absent(),
    this.planType = const Value.absent(),
    this.planName = const Value.absent(),
    this.planDescription = const Value.absent(),
    this.autoRenew = const Value.absent(),
    this.expiryMinutes = const Value.absent(),
    this.dataAllowance = const Value.absent(),
    this.callingBenefits = const Value.absent(),
    this.smsBenefits = const Value.absent(),
    this.transactionRef = const Value.absent(),
    this.notes = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RechargesCompanion.insert({
    required String id,
    required String connectionId,
    this.payerId = const Value.absent(),
    required int amount,
    this.currency = const Value.absent(),
    required LocalDate rechargeDate,
    required ValidityKind validityKind,
    this.validityValue = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.expiryOverridden = const Value.absent(),
    this.isUnlimited = const Value.absent(),
    this.planType = const Value.absent(),
    this.planName = const Value.absent(),
    this.planDescription = const Value.absent(),
    this.autoRenew = const Value.absent(),
    this.expiryMinutes = const Value.absent(),
    this.dataAllowance = const Value.absent(),
    this.callingBenefits = const Value.absent(),
    this.smsBenefits = const Value.absent(),
    this.transactionRef = const Value.absent(),
    this.notes = const Value.absent(),
    this.source = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       connectionId = Value(connectionId),
       amount = Value(amount),
       rechargeDate = Value(rechargeDate),
       validityKind = Value(validityKind),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Recharge> custom({
    Expression<String>? id,
    Expression<String>? connectionId,
    Expression<String>? payerId,
    Expression<int>? amount,
    Expression<String>? currency,
    Expression<String>? rechargeDate,
    Expression<String>? validityKind,
    Expression<int>? validityValue,
    Expression<String>? expiryDate,
    Expression<bool>? expiryOverridden,
    Expression<bool>? isUnlimited,
    Expression<String>? planType,
    Expression<String>? planName,
    Expression<String>? planDescription,
    Expression<bool>? autoRenew,
    Expression<int>? expiryMinutes,
    Expression<String>? dataAllowance,
    Expression<String>? callingBenefits,
    Expression<String>? smsBenefits,
    Expression<String>? transactionRef,
    Expression<String>? notes,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (connectionId != null) 'connection_id': connectionId,
      if (payerId != null) 'payer_id': payerId,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (rechargeDate != null) 'recharge_date': rechargeDate,
      if (validityKind != null) 'validity_kind': validityKind,
      if (validityValue != null) 'validity_value': validityValue,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (expiryOverridden != null) 'expiry_overridden': expiryOverridden,
      if (isUnlimited != null) 'is_unlimited': isUnlimited,
      if (planType != null) 'plan_type': planType,
      if (planName != null) 'plan_name': planName,
      if (planDescription != null) 'plan_description': planDescription,
      if (autoRenew != null) 'auto_renew': autoRenew,
      if (expiryMinutes != null) 'expiry_minutes': expiryMinutes,
      if (dataAllowance != null) 'data_allowance': dataAllowance,
      if (callingBenefits != null) 'calling_benefits': callingBenefits,
      if (smsBenefits != null) 'sms_benefits': smsBenefits,
      if (transactionRef != null) 'transaction_ref': transactionRef,
      if (notes != null) 'notes': notes,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RechargesCompanion copyWith({
    Value<String>? id,
    Value<String>? connectionId,
    Value<String?>? payerId,
    Value<int>? amount,
    Value<String>? currency,
    Value<LocalDate>? rechargeDate,
    Value<ValidityKind>? validityKind,
    Value<int?>? validityValue,
    Value<LocalDate?>? expiryDate,
    Value<bool>? expiryOverridden,
    Value<bool>? isUnlimited,
    Value<RechargePlanType>? planType,
    Value<String?>? planName,
    Value<String?>? planDescription,
    Value<bool>? autoRenew,
    Value<int?>? expiryMinutes,
    Value<String?>? dataAllowance,
    Value<String?>? callingBenefits,
    Value<String?>? smsBenefits,
    Value<String?>? transactionRef,
    Value<String?>? notes,
    Value<RecordSource>? source,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return RechargesCompanion(
      id: id ?? this.id,
      connectionId: connectionId ?? this.connectionId,
      payerId: payerId ?? this.payerId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      rechargeDate: rechargeDate ?? this.rechargeDate,
      validityKind: validityKind ?? this.validityKind,
      validityValue: validityValue ?? this.validityValue,
      expiryDate: expiryDate ?? this.expiryDate,
      expiryOverridden: expiryOverridden ?? this.expiryOverridden,
      isUnlimited: isUnlimited ?? this.isUnlimited,
      planType: planType ?? this.planType,
      planName: planName ?? this.planName,
      planDescription: planDescription ?? this.planDescription,
      autoRenew: autoRenew ?? this.autoRenew,
      expiryMinutes: expiryMinutes ?? this.expiryMinutes,
      dataAllowance: dataAllowance ?? this.dataAllowance,
      callingBenefits: callingBenefits ?? this.callingBenefits,
      smsBenefits: smsBenefits ?? this.smsBenefits,
      transactionRef: transactionRef ?? this.transactionRef,
      notes: notes ?? this.notes,
      source: source ?? this.source,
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
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (payerId.present) {
      map['payer_id'] = Variable<String>(payerId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rechargeDate.present) {
      map['recharge_date'] = Variable<String>(
        $RechargesTable.$converterrechargeDate.toSql(rechargeDate.value),
      );
    }
    if (validityKind.present) {
      map['validity_kind'] = Variable<String>(
        $RechargesTable.$convertervalidityKind.toSql(validityKind.value),
      );
    }
    if (validityValue.present) {
      map['validity_value'] = Variable<int>(validityValue.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(
        $RechargesTable.$converterexpiryDaten.toSql(expiryDate.value),
      );
    }
    if (expiryOverridden.present) {
      map['expiry_overridden'] = Variable<bool>(expiryOverridden.value);
    }
    if (isUnlimited.present) {
      map['is_unlimited'] = Variable<bool>(isUnlimited.value);
    }
    if (planType.present) {
      map['plan_type'] = Variable<String>(
        $RechargesTable.$converterplanType.toSql(planType.value),
      );
    }
    if (planName.present) {
      map['plan_name'] = Variable<String>(planName.value);
    }
    if (planDescription.present) {
      map['plan_description'] = Variable<String>(planDescription.value);
    }
    if (autoRenew.present) {
      map['auto_renew'] = Variable<bool>(autoRenew.value);
    }
    if (expiryMinutes.present) {
      map['expiry_minutes'] = Variable<int>(expiryMinutes.value);
    }
    if (dataAllowance.present) {
      map['data_allowance'] = Variable<String>(dataAllowance.value);
    }
    if (callingBenefits.present) {
      map['calling_benefits'] = Variable<String>(callingBenefits.value);
    }
    if (smsBenefits.present) {
      map['sms_benefits'] = Variable<String>(smsBenefits.value);
    }
    if (transactionRef.present) {
      map['transaction_ref'] = Variable<String>(transactionRef.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $RechargesTable.$convertersource.toSql(source.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RechargesCompanion(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('payerId: $payerId, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('rechargeDate: $rechargeDate, ')
          ..write('validityKind: $validityKind, ')
          ..write('validityValue: $validityValue, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('expiryOverridden: $expiryOverridden, ')
          ..write('isUnlimited: $isUnlimited, ')
          ..write('planType: $planType, ')
          ..write('planName: $planName, ')
          ..write('planDescription: $planDescription, ')
          ..write('autoRenew: $autoRenew, ')
          ..write('expiryMinutes: $expiryMinutes, ')
          ..write('dataAllowance: $dataAllowance, ')
          ..write('callingBenefits: $callingBenefits, ')
          ..write('smsBenefits: $smsBenefits, ')
          ..write('transactionRef: $transactionRef, ')
          ..write('notes: $notes, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BillsTable extends Bills with TableInfo<$BillsTable, Bill> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> periodStart =
      GeneratedColumn<String>(
        'period_start',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($BillsTable.$converterperiodStartn);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> periodEnd =
      GeneratedColumn<String>(
        'period_end',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($BillsTable.$converterperiodEndn);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> billDate =
      GeneratedColumn<String>(
        'bill_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($BillsTable.$converterbillDaten);
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> dueDate =
      GeneratedColumn<String>(
        'due_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($BillsTable.$converterdueDate);
  static const VerificationMeta _isWaivedMeta = const VerificationMeta(
    'isWaived',
  );
  @override
  late final GeneratedColumn<bool> isWaived = GeneratedColumn<bool>(
    'is_waived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_waived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  late final GeneratedColumnWithTypeConverter<RecordSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(RecordSource.manual.name),
      ).withConverter<RecordSource>($BillsTable.$convertersource);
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
    connectionId,
    amount,
    currency,
    periodStart,
    periodEnd,
    billDate,
    dueDate,
    isWaived,
    notes,
    source,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bills';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bill> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('is_waived')) {
      context.handle(
        _isWaivedMeta,
        isWaived.isAcceptableOrUnknown(data['is_waived']!, _isWaivedMeta),
      );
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
  Bill map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bill(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      periodStart: $BillsTable.$converterperiodStartn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}period_start'],
        ),
      ),
      periodEnd: $BillsTable.$converterperiodEndn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}period_end'],
        ),
      ),
      billDate: $BillsTable.$converterbillDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}bill_date'],
        ),
      ),
      dueDate: $BillsTable.$converterdueDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}due_date'],
        )!,
      ),
      isWaived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_waived'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      source: $BillsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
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
  $BillsTable createAlias(String alias) {
    return $BillsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LocalDate, String, String> $converterperiodStart =
      const LocalDateConverter();
  static JsonTypeConverter2<LocalDate?, String?, String?>
  $converterperiodStartn = JsonTypeConverter2.asNullable($converterperiodStart);
  static JsonTypeConverter2<LocalDate, String, String> $converterperiodEnd =
      const LocalDateConverter();
  static JsonTypeConverter2<LocalDate?, String?, String?> $converterperiodEndn =
      JsonTypeConverter2.asNullable($converterperiodEnd);
  static JsonTypeConverter2<LocalDate, String, String> $converterbillDate =
      const LocalDateConverter();
  static JsonTypeConverter2<LocalDate?, String?, String?> $converterbillDaten =
      JsonTypeConverter2.asNullable($converterbillDate);
  static JsonTypeConverter2<LocalDate, String, String> $converterdueDate =
      const LocalDateConverter();
  static JsonTypeConverter2<RecordSource, String, String> $convertersource =
      const EnumNameConverter<RecordSource>(RecordSource.values);
}

class Bill extends DataClass implements Insertable<Bill> {
  final String id;
  final String connectionId;
  final int amount;
  final String currency;
  final LocalDate? periodStart;
  final LocalDate? periodEnd;
  final LocalDate? billDate;
  final LocalDate dueDate;

  /// The only stored status. Paid / partial / pending / overdue are derived
  /// from payments and the due date.
  final bool isWaived;
  final String? notes;
  final RecordSource source;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Bill({
    required this.id,
    required this.connectionId,
    required this.amount,
    required this.currency,
    this.periodStart,
    this.periodEnd,
    this.billDate,
    required this.dueDate,
    required this.isWaived,
    this.notes,
    required this.source,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['connection_id'] = Variable<String>(connectionId);
    map['amount'] = Variable<int>(amount);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || periodStart != null) {
      map['period_start'] = Variable<String>(
        $BillsTable.$converterperiodStartn.toSql(periodStart),
      );
    }
    if (!nullToAbsent || periodEnd != null) {
      map['period_end'] = Variable<String>(
        $BillsTable.$converterperiodEndn.toSql(periodEnd),
      );
    }
    if (!nullToAbsent || billDate != null) {
      map['bill_date'] = Variable<String>(
        $BillsTable.$converterbillDaten.toSql(billDate),
      );
    }
    {
      map['due_date'] = Variable<String>(
        $BillsTable.$converterdueDate.toSql(dueDate),
      );
    }
    map['is_waived'] = Variable<bool>(isWaived);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    {
      map['source'] = Variable<String>(
        $BillsTable.$convertersource.toSql(source),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BillsCompanion toCompanion(bool nullToAbsent) {
    return BillsCompanion(
      id: Value(id),
      connectionId: Value(connectionId),
      amount: Value(amount),
      currency: Value(currency),
      periodStart: periodStart == null && nullToAbsent
          ? const Value.absent()
          : Value(periodStart),
      periodEnd: periodEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(periodEnd),
      billDate: billDate == null && nullToAbsent
          ? const Value.absent()
          : Value(billDate),
      dueDate: Value(dueDate),
      isWaived: Value(isWaived),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      source: Value(source),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Bill.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bill(
      id: serializer.fromJson<String>(json['id']),
      connectionId: serializer.fromJson<String>(json['connectionId']),
      amount: serializer.fromJson<int>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      periodStart: $BillsTable.$converterperiodStartn.fromJson(
        serializer.fromJson<String?>(json['periodStart']),
      ),
      periodEnd: $BillsTable.$converterperiodEndn.fromJson(
        serializer.fromJson<String?>(json['periodEnd']),
      ),
      billDate: $BillsTable.$converterbillDaten.fromJson(
        serializer.fromJson<String?>(json['billDate']),
      ),
      dueDate: $BillsTable.$converterdueDate.fromJson(
        serializer.fromJson<String>(json['dueDate']),
      ),
      isWaived: serializer.fromJson<bool>(json['isWaived']),
      notes: serializer.fromJson<String?>(json['notes']),
      source: $BillsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'connectionId': serializer.toJson<String>(connectionId),
      'amount': serializer.toJson<int>(amount),
      'currency': serializer.toJson<String>(currency),
      'periodStart': serializer.toJson<String?>(
        $BillsTable.$converterperiodStartn.toJson(periodStart),
      ),
      'periodEnd': serializer.toJson<String?>(
        $BillsTable.$converterperiodEndn.toJson(periodEnd),
      ),
      'billDate': serializer.toJson<String?>(
        $BillsTable.$converterbillDaten.toJson(billDate),
      ),
      'dueDate': serializer.toJson<String>(
        $BillsTable.$converterdueDate.toJson(dueDate),
      ),
      'isWaived': serializer.toJson<bool>(isWaived),
      'notes': serializer.toJson<String?>(notes),
      'source': serializer.toJson<String>(
        $BillsTable.$convertersource.toJson(source),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Bill copyWith({
    String? id,
    String? connectionId,
    int? amount,
    String? currency,
    Value<LocalDate?> periodStart = const Value.absent(),
    Value<LocalDate?> periodEnd = const Value.absent(),
    Value<LocalDate?> billDate = const Value.absent(),
    LocalDate? dueDate,
    bool? isWaived,
    Value<String?> notes = const Value.absent(),
    RecordSource? source,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Bill(
    id: id ?? this.id,
    connectionId: connectionId ?? this.connectionId,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    periodStart: periodStart.present ? periodStart.value : this.periodStart,
    periodEnd: periodEnd.present ? periodEnd.value : this.periodEnd,
    billDate: billDate.present ? billDate.value : this.billDate,
    dueDate: dueDate ?? this.dueDate,
    isWaived: isWaived ?? this.isWaived,
    notes: notes.present ? notes.value : this.notes,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Bill copyWithCompanion(BillsCompanion data) {
    return Bill(
      id: data.id.present ? data.id.value : this.id,
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      billDate: data.billDate.present ? data.billDate.value : this.billDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      isWaived: data.isWaived.present ? data.isWaived.value : this.isWaived,
      notes: data.notes.present ? data.notes.value : this.notes,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bill(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('billDate: $billDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('isWaived: $isWaived, ')
          ..write('notes: $notes, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    connectionId,
    amount,
    currency,
    periodStart,
    periodEnd,
    billDate,
    dueDate,
    isWaived,
    notes,
    source,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bill &&
          other.id == this.id &&
          other.connectionId == this.connectionId &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.billDate == this.billDate &&
          other.dueDate == this.dueDate &&
          other.isWaived == this.isWaived &&
          other.notes == this.notes &&
          other.source == this.source &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BillsCompanion extends UpdateCompanion<Bill> {
  final Value<String> id;
  final Value<String> connectionId;
  final Value<int> amount;
  final Value<String> currency;
  final Value<LocalDate?> periodStart;
  final Value<LocalDate?> periodEnd;
  final Value<LocalDate?> billDate;
  final Value<LocalDate> dueDate;
  final Value<bool> isWaived;
  final Value<String?> notes;
  final Value<RecordSource> source;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const BillsCompanion({
    this.id = const Value.absent(),
    this.connectionId = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.billDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.isWaived = const Value.absent(),
    this.notes = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BillsCompanion.insert({
    required String id,
    required String connectionId,
    required int amount,
    this.currency = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.billDate = const Value.absent(),
    required LocalDate dueDate,
    this.isWaived = const Value.absent(),
    this.notes = const Value.absent(),
    this.source = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       connectionId = Value(connectionId),
       amount = Value(amount),
       dueDate = Value(dueDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Bill> custom({
    Expression<String>? id,
    Expression<String>? connectionId,
    Expression<int>? amount,
    Expression<String>? currency,
    Expression<String>? periodStart,
    Expression<String>? periodEnd,
    Expression<String>? billDate,
    Expression<String>? dueDate,
    Expression<bool>? isWaived,
    Expression<String>? notes,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (connectionId != null) 'connection_id': connectionId,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (billDate != null) 'bill_date': billDate,
      if (dueDate != null) 'due_date': dueDate,
      if (isWaived != null) 'is_waived': isWaived,
      if (notes != null) 'notes': notes,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BillsCompanion copyWith({
    Value<String>? id,
    Value<String>? connectionId,
    Value<int>? amount,
    Value<String>? currency,
    Value<LocalDate?>? periodStart,
    Value<LocalDate?>? periodEnd,
    Value<LocalDate?>? billDate,
    Value<LocalDate>? dueDate,
    Value<bool>? isWaived,
    Value<String?>? notes,
    Value<RecordSource>? source,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return BillsCompanion(
      id: id ?? this.id,
      connectionId: connectionId ?? this.connectionId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      billDate: billDate ?? this.billDate,
      dueDate: dueDate ?? this.dueDate,
      isWaived: isWaived ?? this.isWaived,
      notes: notes ?? this.notes,
      source: source ?? this.source,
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
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<String>(
        $BillsTable.$converterperiodStartn.toSql(periodStart.value),
      );
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<String>(
        $BillsTable.$converterperiodEndn.toSql(periodEnd.value),
      );
    }
    if (billDate.present) {
      map['bill_date'] = Variable<String>(
        $BillsTable.$converterbillDaten.toSql(billDate.value),
      );
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(
        $BillsTable.$converterdueDate.toSql(dueDate.value),
      );
    }
    if (isWaived.present) {
      map['is_waived'] = Variable<bool>(isWaived.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $BillsTable.$convertersource.toSql(source.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillsCompanion(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('billDate: $billDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('isWaived: $isWaived, ')
          ..write('notes: $notes, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaymentsTable extends Payments with TableInfo<$PaymentsTable, Payment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<String> billId = GeneratedColumn<String>(
    'bill_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bills (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _payerIdMeta = const VerificationMeta(
    'payerId',
  );
  @override
  late final GeneratedColumn<String> payerId = GeneratedColumn<String>(
    'payer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES owners (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PaymentKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(PaymentKind.payment.name),
      ).withConverter<PaymentKind>($PaymentsTable.$converterkind);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> paymentDate =
      GeneratedColumn<String>(
        'payment_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($PaymentsTable.$converterpaymentDate);
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  late final GeneratedColumnWithTypeConverter<RecordSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(RecordSource.manual.name),
      ).withConverter<RecordSource>($PaymentsTable.$convertersource);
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
    connectionId,
    billId,
    payerId,
    kind,
    amount,
    currency,
    paymentDate,
    method,
    reference,
    notes,
    source,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Payment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('bill_id')) {
      context.handle(
        _billIdMeta,
        billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta),
      );
    }
    if (data.containsKey('payer_id')) {
      context.handle(
        _payerIdMeta,
        payerId.isAcceptableOrUnknown(data['payer_id']!, _payerIdMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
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
  Payment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Payment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      )!,
      billId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_id'],
      ),
      payerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payer_id'],
      ),
      kind: $PaymentsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      paymentDate: $PaymentsTable.$converterpaymentDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}payment_date'],
        )!,
      ),
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      source: $PaymentsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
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
  $PaymentsTable createAlias(String alias) {
    return $PaymentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PaymentKind, String, String> $converterkind =
      const EnumNameConverter<PaymentKind>(PaymentKind.values);
  static JsonTypeConverter2<LocalDate, String, String> $converterpaymentDate =
      const LocalDateConverter();
  static JsonTypeConverter2<RecordSource, String, String> $convertersource =
      const EnumNameConverter<RecordSource>(RecordSource.values);
}

class Payment extends DataClass implements Insertable<Payment> {
  final String id;
  final String connectionId;
  final String? billId;
  final String? payerId;
  final PaymentKind kind;

  /// Always positive; [kind] says whether it adds or subtracts.
  final int amount;
  final String currency;
  final LocalDate paymentDate;
  final String? method;
  final String? reference;
  final String? notes;
  final RecordSource source;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Payment({
    required this.id,
    required this.connectionId,
    this.billId,
    this.payerId,
    required this.kind,
    required this.amount,
    required this.currency,
    required this.paymentDate,
    this.method,
    this.reference,
    this.notes,
    required this.source,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['connection_id'] = Variable<String>(connectionId);
    if (!nullToAbsent || billId != null) {
      map['bill_id'] = Variable<String>(billId);
    }
    if (!nullToAbsent || payerId != null) {
      map['payer_id'] = Variable<String>(payerId);
    }
    {
      map['kind'] = Variable<String>($PaymentsTable.$converterkind.toSql(kind));
    }
    map['amount'] = Variable<int>(amount);
    map['currency'] = Variable<String>(currency);
    {
      map['payment_date'] = Variable<String>(
        $PaymentsTable.$converterpaymentDate.toSql(paymentDate),
      );
    }
    if (!nullToAbsent || method != null) {
      map['method'] = Variable<String>(method);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    {
      map['source'] = Variable<String>(
        $PaymentsTable.$convertersource.toSql(source),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      id: Value(id),
      connectionId: Value(connectionId),
      billId: billId == null && nullToAbsent
          ? const Value.absent()
          : Value(billId),
      payerId: payerId == null && nullToAbsent
          ? const Value.absent()
          : Value(payerId),
      kind: Value(kind),
      amount: Value(amount),
      currency: Value(currency),
      paymentDate: Value(paymentDate),
      method: method == null && nullToAbsent
          ? const Value.absent()
          : Value(method),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      source: Value(source),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Payment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Payment(
      id: serializer.fromJson<String>(json['id']),
      connectionId: serializer.fromJson<String>(json['connectionId']),
      billId: serializer.fromJson<String?>(json['billId']),
      payerId: serializer.fromJson<String?>(json['payerId']),
      kind: $PaymentsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      amount: serializer.fromJson<int>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      paymentDate: $PaymentsTable.$converterpaymentDate.fromJson(
        serializer.fromJson<String>(json['paymentDate']),
      ),
      method: serializer.fromJson<String?>(json['method']),
      reference: serializer.fromJson<String?>(json['reference']),
      notes: serializer.fromJson<String?>(json['notes']),
      source: $PaymentsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'connectionId': serializer.toJson<String>(connectionId),
      'billId': serializer.toJson<String?>(billId),
      'payerId': serializer.toJson<String?>(payerId),
      'kind': serializer.toJson<String>(
        $PaymentsTable.$converterkind.toJson(kind),
      ),
      'amount': serializer.toJson<int>(amount),
      'currency': serializer.toJson<String>(currency),
      'paymentDate': serializer.toJson<String>(
        $PaymentsTable.$converterpaymentDate.toJson(paymentDate),
      ),
      'method': serializer.toJson<String?>(method),
      'reference': serializer.toJson<String?>(reference),
      'notes': serializer.toJson<String?>(notes),
      'source': serializer.toJson<String>(
        $PaymentsTable.$convertersource.toJson(source),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Payment copyWith({
    String? id,
    String? connectionId,
    Value<String?> billId = const Value.absent(),
    Value<String?> payerId = const Value.absent(),
    PaymentKind? kind,
    int? amount,
    String? currency,
    LocalDate? paymentDate,
    Value<String?> method = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    RecordSource? source,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Payment(
    id: id ?? this.id,
    connectionId: connectionId ?? this.connectionId,
    billId: billId.present ? billId.value : this.billId,
    payerId: payerId.present ? payerId.value : this.payerId,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    paymentDate: paymentDate ?? this.paymentDate,
    method: method.present ? method.value : this.method,
    reference: reference.present ? reference.value : this.reference,
    notes: notes.present ? notes.value : this.notes,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Payment copyWithCompanion(PaymentsCompanion data) {
    return Payment(
      id: data.id.present ? data.id.value : this.id,
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      billId: data.billId.present ? data.billId.value : this.billId,
      payerId: data.payerId.present ? data.payerId.value : this.payerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      paymentDate: data.paymentDate.present
          ? data.paymentDate.value
          : this.paymentDate,
      method: data.method.present ? data.method.value : this.method,
      reference: data.reference.present ? data.reference.value : this.reference,
      notes: data.notes.present ? data.notes.value : this.notes,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Payment(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('billId: $billId, ')
          ..write('payerId: $payerId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('method: $method, ')
          ..write('reference: $reference, ')
          ..write('notes: $notes, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    connectionId,
    billId,
    payerId,
    kind,
    amount,
    currency,
    paymentDate,
    method,
    reference,
    notes,
    source,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Payment &&
          other.id == this.id &&
          other.connectionId == this.connectionId &&
          other.billId == this.billId &&
          other.payerId == this.payerId &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.paymentDate == this.paymentDate &&
          other.method == this.method &&
          other.reference == this.reference &&
          other.notes == this.notes &&
          other.source == this.source &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PaymentsCompanion extends UpdateCompanion<Payment> {
  final Value<String> id;
  final Value<String> connectionId;
  final Value<String?> billId;
  final Value<String?> payerId;
  final Value<PaymentKind> kind;
  final Value<int> amount;
  final Value<String> currency;
  final Value<LocalDate> paymentDate;
  final Value<String?> method;
  final Value<String?> reference;
  final Value<String?> notes;
  final Value<RecordSource> source;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PaymentsCompanion({
    this.id = const Value.absent(),
    this.connectionId = const Value.absent(),
    this.billId = const Value.absent(),
    this.payerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.paymentDate = const Value.absent(),
    this.method = const Value.absent(),
    this.reference = const Value.absent(),
    this.notes = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentsCompanion.insert({
    required String id,
    required String connectionId,
    this.billId = const Value.absent(),
    this.payerId = const Value.absent(),
    this.kind = const Value.absent(),
    required int amount,
    this.currency = const Value.absent(),
    required LocalDate paymentDate,
    this.method = const Value.absent(),
    this.reference = const Value.absent(),
    this.notes = const Value.absent(),
    this.source = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       connectionId = Value(connectionId),
       amount = Value(amount),
       paymentDate = Value(paymentDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Payment> custom({
    Expression<String>? id,
    Expression<String>? connectionId,
    Expression<String>? billId,
    Expression<String>? payerId,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<String>? currency,
    Expression<String>? paymentDate,
    Expression<String>? method,
    Expression<String>? reference,
    Expression<String>? notes,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (connectionId != null) 'connection_id': connectionId,
      if (billId != null) 'bill_id': billId,
      if (payerId != null) 'payer_id': payerId,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (paymentDate != null) 'payment_date': paymentDate,
      if (method != null) 'method': method,
      if (reference != null) 'reference': reference,
      if (notes != null) 'notes': notes,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentsCompanion copyWith({
    Value<String>? id,
    Value<String>? connectionId,
    Value<String?>? billId,
    Value<String?>? payerId,
    Value<PaymentKind>? kind,
    Value<int>? amount,
    Value<String>? currency,
    Value<LocalDate>? paymentDate,
    Value<String?>? method,
    Value<String?>? reference,
    Value<String?>? notes,
    Value<RecordSource>? source,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PaymentsCompanion(
      id: id ?? this.id,
      connectionId: connectionId ?? this.connectionId,
      billId: billId ?? this.billId,
      payerId: payerId ?? this.payerId,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      paymentDate: paymentDate ?? this.paymentDate,
      method: method ?? this.method,
      reference: reference ?? this.reference,
      notes: notes ?? this.notes,
      source: source ?? this.source,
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
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (billId.present) {
      map['bill_id'] = Variable<String>(billId.value);
    }
    if (payerId.present) {
      map['payer_id'] = Variable<String>(payerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $PaymentsTable.$converterkind.toSql(kind.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (paymentDate.present) {
      map['payment_date'] = Variable<String>(
        $PaymentsTable.$converterpaymentDate.toSql(paymentDate.value),
      );
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $PaymentsTable.$convertersource.toSql(source.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('billId: $billId, ')
          ..write('payerId: $payerId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('method: $method, ')
          ..write('reference: $reference, ')
          ..write('notes: $notes, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, Reminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _daysBeforeMeta = const VerificationMeta(
    'daysBefore',
  );
  @override
  late final GeneratedColumn<int> daysBefore = GeneratedColumn<int>(
    'days_before',
    aliasedName,
    false,
    check: () => ComparableExpr(daysBefore).isBetweenValues(0, 365),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notificationTimeMeta = const VerificationMeta(
    'notificationTime',
  );
  @override
  late final GeneratedColumn<int> notificationTime = GeneratedColumn<int>(
    'notification_time',
    aliasedName,
    false,
    check: () => ComparableExpr(notificationTime).isBetweenValues(0, 1439),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(540),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    connectionId,
    daysBefore,
    notificationTime,
    enabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('days_before')) {
      context.handle(
        _daysBeforeMeta,
        daysBefore.isAcceptableOrUnknown(data['days_before']!, _daysBeforeMeta),
      );
    } else if (isInserting) {
      context.missing(_daysBeforeMeta);
    }
    if (data.containsKey('notification_time')) {
      context.handle(
        _notificationTimeMeta,
        notificationTime.isAcceptableOrUnknown(
          data['notification_time']!,
          _notificationTimeMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {connectionId, daysBefore},
  ];
  @override
  Reminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      )!,
      daysBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days_before'],
      )!,
      notificationTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_time'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class Reminder extends DataClass implements Insertable<Reminder> {
  final String id;
  final String connectionId;
  final int daysBefore;

  /// Minutes after local midnight (540 = 09:00).
  final int notificationTime;
  final bool enabled;
  const Reminder({
    required this.id,
    required this.connectionId,
    required this.daysBefore,
    required this.notificationTime,
    required this.enabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['connection_id'] = Variable<String>(connectionId);
    map['days_before'] = Variable<int>(daysBefore);
    map['notification_time'] = Variable<int>(notificationTime);
    map['enabled'] = Variable<bool>(enabled);
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      connectionId: Value(connectionId),
      daysBefore: Value(daysBefore),
      notificationTime: Value(notificationTime),
      enabled: Value(enabled),
    );
  }

  factory Reminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reminder(
      id: serializer.fromJson<String>(json['id']),
      connectionId: serializer.fromJson<String>(json['connectionId']),
      daysBefore: serializer.fromJson<int>(json['daysBefore']),
      notificationTime: serializer.fromJson<int>(json['notificationTime']),
      enabled: serializer.fromJson<bool>(json['enabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'connectionId': serializer.toJson<String>(connectionId),
      'daysBefore': serializer.toJson<int>(daysBefore),
      'notificationTime': serializer.toJson<int>(notificationTime),
      'enabled': serializer.toJson<bool>(enabled),
    };
  }

  Reminder copyWith({
    String? id,
    String? connectionId,
    int? daysBefore,
    int? notificationTime,
    bool? enabled,
  }) => Reminder(
    id: id ?? this.id,
    connectionId: connectionId ?? this.connectionId,
    daysBefore: daysBefore ?? this.daysBefore,
    notificationTime: notificationTime ?? this.notificationTime,
    enabled: enabled ?? this.enabled,
  );
  Reminder copyWithCompanion(RemindersCompanion data) {
    return Reminder(
      id: data.id.present ? data.id.value : this.id,
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      daysBefore: data.daysBefore.present
          ? data.daysBefore.value
          : this.daysBefore,
      notificationTime: data.notificationTime.present
          ? data.notificationTime.value
          : this.notificationTime,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reminder(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('daysBefore: $daysBefore, ')
          ..write('notificationTime: $notificationTime, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, connectionId, daysBefore, notificationTime, enabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reminder &&
          other.id == this.id &&
          other.connectionId == this.connectionId &&
          other.daysBefore == this.daysBefore &&
          other.notificationTime == this.notificationTime &&
          other.enabled == this.enabled);
}

class RemindersCompanion extends UpdateCompanion<Reminder> {
  final Value<String> id;
  final Value<String> connectionId;
  final Value<int> daysBefore;
  final Value<int> notificationTime;
  final Value<bool> enabled;
  final Value<int> rowid;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.connectionId = const Value.absent(),
    this.daysBefore = const Value.absent(),
    this.notificationTime = const Value.absent(),
    this.enabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemindersCompanion.insert({
    required String id,
    required String connectionId,
    required int daysBefore,
    this.notificationTime = const Value.absent(),
    this.enabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       connectionId = Value(connectionId),
       daysBefore = Value(daysBefore);
  static Insertable<Reminder> custom({
    Expression<String>? id,
    Expression<String>? connectionId,
    Expression<int>? daysBefore,
    Expression<int>? notificationTime,
    Expression<bool>? enabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (connectionId != null) 'connection_id': connectionId,
      if (daysBefore != null) 'days_before': daysBefore,
      if (notificationTime != null) 'notification_time': notificationTime,
      if (enabled != null) 'enabled': enabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemindersCompanion copyWith({
    Value<String>? id,
    Value<String>? connectionId,
    Value<int>? daysBefore,
    Value<int>? notificationTime,
    Value<bool>? enabled,
    Value<int>? rowid,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      connectionId: connectionId ?? this.connectionId,
      daysBefore: daysBefore ?? this.daysBefore,
      notificationTime: notificationTime ?? this.notificationTime,
      enabled: enabled ?? this.enabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (daysBefore.present) {
      map['days_before'] = Variable<int>(daysBefore.value);
    }
    if (notificationTime.present) {
      map['notification_time'] = Variable<int>(notificationTime.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('daysBefore: $daysBefore, ')
          ..write('notificationTime: $notificationTime, ')
          ..write('enabled: $enabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomRemindersTable extends CustomReminders
    with TableInfo<$CustomRemindersTable, CustomReminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomRemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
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
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LocalDate>($CustomRemindersTable.$converterdate);
  static const VerificationMeta _notificationTimeMeta = const VerificationMeta(
    'notificationTime',
  );
  @override
  late final GeneratedColumn<int> notificationTime = GeneratedColumn<int>(
    'notification_time',
    aliasedName,
    false,
    check: () => ComparableExpr(notificationTime).isBetweenValues(0, 1439),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(540),
  );
  @override
  late final GeneratedColumnWithTypeConverter<CustomReminderRepeat, String>
  repeat = GeneratedColumn<String>(
    'repeat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(CustomReminderRepeat.none.name),
  ).withConverter<CustomReminderRepeat>($CustomRemindersTable.$converterrepeat);
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  List<GeneratedColumn> get $columns => [
    id,
    connectionId,
    title,
    notes,
    date,
    notificationTime,
    repeat,
    enabled,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomReminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('notification_time')) {
      context.handle(
        _notificationTimeMeta,
        notificationTime.isAcceptableOrUnknown(
          data['notification_time']!,
          _notificationTimeMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomReminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomReminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      date: $CustomRemindersTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      notificationTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_time'],
      )!,
      repeat: $CustomRemindersTable.$converterrepeat.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}repeat'],
        )!,
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CustomRemindersTable createAlias(String alias) {
    return $CustomRemindersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LocalDate, String, String> $converterdate =
      const LocalDateConverter();
  static JsonTypeConverter2<CustomReminderRepeat, String, String>
  $converterrepeat = const EnumNameConverter<CustomReminderRepeat>(
    CustomReminderRepeat.values,
  );
}

class CustomReminder extends DataClass implements Insertable<CustomReminder> {
  final String id;
  final String? connectionId;
  final String title;
  final String? notes;
  final LocalDate date;
  final int notificationTime;
  final CustomReminderRepeat repeat;
  final bool enabled;
  final DateTime createdAt;
  const CustomReminder({
    required this.id,
    this.connectionId,
    required this.title,
    this.notes,
    required this.date,
    required this.notificationTime,
    required this.repeat,
    required this.enabled,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || connectionId != null) {
      map['connection_id'] = Variable<String>(connectionId);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    {
      map['date'] = Variable<String>(
        $CustomRemindersTable.$converterdate.toSql(date),
      );
    }
    map['notification_time'] = Variable<int>(notificationTime);
    {
      map['repeat'] = Variable<String>(
        $CustomRemindersTable.$converterrepeat.toSql(repeat),
      );
    }
    map['enabled'] = Variable<bool>(enabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CustomRemindersCompanion toCompanion(bool nullToAbsent) {
    return CustomRemindersCompanion(
      id: Value(id),
      connectionId: connectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(connectionId),
      title: Value(title),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      date: Value(date),
      notificationTime: Value(notificationTime),
      repeat: Value(repeat),
      enabled: Value(enabled),
      createdAt: Value(createdAt),
    );
  }

  factory CustomReminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomReminder(
      id: serializer.fromJson<String>(json['id']),
      connectionId: serializer.fromJson<String?>(json['connectionId']),
      title: serializer.fromJson<String>(json['title']),
      notes: serializer.fromJson<String?>(json['notes']),
      date: $CustomRemindersTable.$converterdate.fromJson(
        serializer.fromJson<String>(json['date']),
      ),
      notificationTime: serializer.fromJson<int>(json['notificationTime']),
      repeat: $CustomRemindersTable.$converterrepeat.fromJson(
        serializer.fromJson<String>(json['repeat']),
      ),
      enabled: serializer.fromJson<bool>(json['enabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'connectionId': serializer.toJson<String?>(connectionId),
      'title': serializer.toJson<String>(title),
      'notes': serializer.toJson<String?>(notes),
      'date': serializer.toJson<String>(
        $CustomRemindersTable.$converterdate.toJson(date),
      ),
      'notificationTime': serializer.toJson<int>(notificationTime),
      'repeat': serializer.toJson<String>(
        $CustomRemindersTable.$converterrepeat.toJson(repeat),
      ),
      'enabled': serializer.toJson<bool>(enabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CustomReminder copyWith({
    String? id,
    Value<String?> connectionId = const Value.absent(),
    String? title,
    Value<String?> notes = const Value.absent(),
    LocalDate? date,
    int? notificationTime,
    CustomReminderRepeat? repeat,
    bool? enabled,
    DateTime? createdAt,
  }) => CustomReminder(
    id: id ?? this.id,
    connectionId: connectionId.present ? connectionId.value : this.connectionId,
    title: title ?? this.title,
    notes: notes.present ? notes.value : this.notes,
    date: date ?? this.date,
    notificationTime: notificationTime ?? this.notificationTime,
    repeat: repeat ?? this.repeat,
    enabled: enabled ?? this.enabled,
    createdAt: createdAt ?? this.createdAt,
  );
  CustomReminder copyWithCompanion(CustomRemindersCompanion data) {
    return CustomReminder(
      id: data.id.present ? data.id.value : this.id,
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      date: data.date.present ? data.date.value : this.date,
      notificationTime: data.notificationTime.present
          ? data.notificationTime.value
          : this.notificationTime,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomReminder(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('date: $date, ')
          ..write('notificationTime: $notificationTime, ')
          ..write('repeat: $repeat, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    connectionId,
    title,
    notes,
    date,
    notificationTime,
    repeat,
    enabled,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomReminder &&
          other.id == this.id &&
          other.connectionId == this.connectionId &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.date == this.date &&
          other.notificationTime == this.notificationTime &&
          other.repeat == this.repeat &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt);
}

class CustomRemindersCompanion extends UpdateCompanion<CustomReminder> {
  final Value<String> id;
  final Value<String?> connectionId;
  final Value<String> title;
  final Value<String?> notes;
  final Value<LocalDate> date;
  final Value<int> notificationTime;
  final Value<CustomReminderRepeat> repeat;
  final Value<bool> enabled;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CustomRemindersCompanion({
    this.id = const Value.absent(),
    this.connectionId = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.date = const Value.absent(),
    this.notificationTime = const Value.absent(),
    this.repeat = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomRemindersCompanion.insert({
    required String id,
    this.connectionId = const Value.absent(),
    required String title,
    this.notes = const Value.absent(),
    required LocalDate date,
    this.notificationTime = const Value.absent(),
    this.repeat = const Value.absent(),
    this.enabled = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       date = Value(date),
       createdAt = Value(createdAt);
  static Insertable<CustomReminder> custom({
    Expression<String>? id,
    Expression<String>? connectionId,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<String>? date,
    Expression<int>? notificationTime,
    Expression<String>? repeat,
    Expression<bool>? enabled,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (connectionId != null) 'connection_id': connectionId,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (date != null) 'date': date,
      if (notificationTime != null) 'notification_time': notificationTime,
      if (repeat != null) 'repeat': repeat,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomRemindersCompanion copyWith({
    Value<String>? id,
    Value<String?>? connectionId,
    Value<String>? title,
    Value<String?>? notes,
    Value<LocalDate>? date,
    Value<int>? notificationTime,
    Value<CustomReminderRepeat>? repeat,
    Value<bool>? enabled,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CustomRemindersCompanion(
      id: id ?? this.id,
      connectionId: connectionId ?? this.connectionId,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      notificationTime: notificationTime ?? this.notificationTime,
      repeat: repeat ?? this.repeat,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $CustomRemindersTable.$converterdate.toSql(date.value),
      );
    }
    if (notificationTime.present) {
      map['notification_time'] = Variable<int>(notificationTime.value);
    }
    if (repeat.present) {
      map['repeat'] = Variable<String>(
        $CustomRemindersTable.$converterrepeat.toSql(repeat.value),
      );
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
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
    return (StringBuffer('CustomRemindersCompanion(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('date: $date, ')
          ..write('notificationTime: $notificationTime, ')
          ..write('repeat: $repeat, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TimelineEventsTable extends TimelineEvents
    with TableInfo<$TimelineEventsTable, TimelineEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimelineEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TimelineEventType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TimelineEventType>($TimelineEventsTable.$convertertype);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _relatedIdMeta = const VerificationMeta(
    'relatedId',
  );
  @override
  late final GeneratedColumn<String> relatedId = GeneratedColumn<String>(
    'related_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousValueMeta = const VerificationMeta(
    'previousValue',
  );
  @override
  late final GeneratedColumn<String> previousValue = GeneratedColumn<String>(
    'previous_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newValueMeta = const VerificationMeta(
    'newValue',
  );
  @override
  late final GeneratedColumn<String> newValue = GeneratedColumn<String>(
    'new_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _connectionSnapshotMeta =
      const VerificationMeta('connectionSnapshot');
  @override
  late final GeneratedColumn<String> connectionSnapshot =
      GeneratedColumn<String>(
        'connection_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    connectionId,
    type,
    title,
    detail,
    amount,
    currency,
    relatedId,
    previousValue,
    newValue,
    connectionSnapshot,
    occurredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timeline_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimelineEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('related_id')) {
      context.handle(
        _relatedIdMeta,
        relatedId.isAcceptableOrUnknown(data['related_id']!, _relatedIdMeta),
      );
    }
    if (data.containsKey('previous_value')) {
      context.handle(
        _previousValueMeta,
        previousValue.isAcceptableOrUnknown(
          data['previous_value']!,
          _previousValueMeta,
        ),
      );
    }
    if (data.containsKey('new_value')) {
      context.handle(
        _newValueMeta,
        newValue.isAcceptableOrUnknown(data['new_value']!, _newValueMeta),
      );
    }
    if (data.containsKey('connection_snapshot')) {
      context.handle(
        _connectionSnapshotMeta,
        connectionSnapshot.isAcceptableOrUnknown(
          data['connection_snapshot']!,
          _connectionSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimelineEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimelineEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      ),
      type: $TimelineEventsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      ),
      relatedId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}related_id'],
      ),
      previousValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_value'],
      ),
      newValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_value'],
      ),
      connectionSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_snapshot'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
    );
  }

  @override
  $TimelineEventsTable createAlias(String alias) {
    return $TimelineEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TimelineEventType, String, String> $convertertype =
      const EnumNameConverter<TimelineEventType>(TimelineEventType.values);
}

class TimelineEvent extends DataClass implements Insertable<TimelineEvent> {
  final String id;
  final String? connectionId;
  final TimelineEventType type;
  final String title;
  final String? detail;
  final int? amount;
  final String? currency;

  /// Recharge / bill / payment / attachment this event refers to.
  final String? relatedId;

  /// Human-readable before / after values, e.g. owner names.
  final String? previousValue;
  final String? newValue;

  /// "Jio · +91 ••••••3210" at the time of the event.
  final String connectionSnapshot;
  final DateTime occurredAt;
  const TimelineEvent({
    required this.id,
    this.connectionId,
    required this.type,
    required this.title,
    this.detail,
    this.amount,
    this.currency,
    this.relatedId,
    this.previousValue,
    this.newValue,
    required this.connectionSnapshot,
    required this.occurredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || connectionId != null) {
      map['connection_id'] = Variable<String>(connectionId);
    }
    {
      map['type'] = Variable<String>(
        $TimelineEventsTable.$convertertype.toSql(type),
      );
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    if (!nullToAbsent || relatedId != null) {
      map['related_id'] = Variable<String>(relatedId);
    }
    if (!nullToAbsent || previousValue != null) {
      map['previous_value'] = Variable<String>(previousValue);
    }
    if (!nullToAbsent || newValue != null) {
      map['new_value'] = Variable<String>(newValue);
    }
    map['connection_snapshot'] = Variable<String>(connectionSnapshot);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    return map;
  }

  TimelineEventsCompanion toCompanion(bool nullToAbsent) {
    return TimelineEventsCompanion(
      id: Value(id),
      connectionId: connectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(connectionId),
      type: Value(type),
      title: Value(title),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      currency: currency == null && nullToAbsent
          ? const Value.absent()
          : Value(currency),
      relatedId: relatedId == null && nullToAbsent
          ? const Value.absent()
          : Value(relatedId),
      previousValue: previousValue == null && nullToAbsent
          ? const Value.absent()
          : Value(previousValue),
      newValue: newValue == null && nullToAbsent
          ? const Value.absent()
          : Value(newValue),
      connectionSnapshot: Value(connectionSnapshot),
      occurredAt: Value(occurredAt),
    );
  }

  factory TimelineEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimelineEvent(
      id: serializer.fromJson<String>(json['id']),
      connectionId: serializer.fromJson<String?>(json['connectionId']),
      type: $TimelineEventsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      title: serializer.fromJson<String>(json['title']),
      detail: serializer.fromJson<String?>(json['detail']),
      amount: serializer.fromJson<int?>(json['amount']),
      currency: serializer.fromJson<String?>(json['currency']),
      relatedId: serializer.fromJson<String?>(json['relatedId']),
      previousValue: serializer.fromJson<String?>(json['previousValue']),
      newValue: serializer.fromJson<String?>(json['newValue']),
      connectionSnapshot: serializer.fromJson<String>(
        json['connectionSnapshot'],
      ),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'connectionId': serializer.toJson<String?>(connectionId),
      'type': serializer.toJson<String>(
        $TimelineEventsTable.$convertertype.toJson(type),
      ),
      'title': serializer.toJson<String>(title),
      'detail': serializer.toJson<String?>(detail),
      'amount': serializer.toJson<int?>(amount),
      'currency': serializer.toJson<String?>(currency),
      'relatedId': serializer.toJson<String?>(relatedId),
      'previousValue': serializer.toJson<String?>(previousValue),
      'newValue': serializer.toJson<String?>(newValue),
      'connectionSnapshot': serializer.toJson<String>(connectionSnapshot),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
    };
  }

  TimelineEvent copyWith({
    String? id,
    Value<String?> connectionId = const Value.absent(),
    TimelineEventType? type,
    String? title,
    Value<String?> detail = const Value.absent(),
    Value<int?> amount = const Value.absent(),
    Value<String?> currency = const Value.absent(),
    Value<String?> relatedId = const Value.absent(),
    Value<String?> previousValue = const Value.absent(),
    Value<String?> newValue = const Value.absent(),
    String? connectionSnapshot,
    DateTime? occurredAt,
  }) => TimelineEvent(
    id: id ?? this.id,
    connectionId: connectionId.present ? connectionId.value : this.connectionId,
    type: type ?? this.type,
    title: title ?? this.title,
    detail: detail.present ? detail.value : this.detail,
    amount: amount.present ? amount.value : this.amount,
    currency: currency.present ? currency.value : this.currency,
    relatedId: relatedId.present ? relatedId.value : this.relatedId,
    previousValue: previousValue.present
        ? previousValue.value
        : this.previousValue,
    newValue: newValue.present ? newValue.value : this.newValue,
    connectionSnapshot: connectionSnapshot ?? this.connectionSnapshot,
    occurredAt: occurredAt ?? this.occurredAt,
  );
  TimelineEvent copyWithCompanion(TimelineEventsCompanion data) {
    return TimelineEvent(
      id: data.id.present ? data.id.value : this.id,
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      detail: data.detail.present ? data.detail.value : this.detail,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      relatedId: data.relatedId.present ? data.relatedId.value : this.relatedId,
      previousValue: data.previousValue.present
          ? data.previousValue.value
          : this.previousValue,
      newValue: data.newValue.present ? data.newValue.value : this.newValue,
      connectionSnapshot: data.connectionSnapshot.present
          ? data.connectionSnapshot.value
          : this.connectionSnapshot,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimelineEvent(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('detail: $detail, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('relatedId: $relatedId, ')
          ..write('previousValue: $previousValue, ')
          ..write('newValue: $newValue, ')
          ..write('connectionSnapshot: $connectionSnapshot, ')
          ..write('occurredAt: $occurredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    connectionId,
    type,
    title,
    detail,
    amount,
    currency,
    relatedId,
    previousValue,
    newValue,
    connectionSnapshot,
    occurredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimelineEvent &&
          other.id == this.id &&
          other.connectionId == this.connectionId &&
          other.type == this.type &&
          other.title == this.title &&
          other.detail == this.detail &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.relatedId == this.relatedId &&
          other.previousValue == this.previousValue &&
          other.newValue == this.newValue &&
          other.connectionSnapshot == this.connectionSnapshot &&
          other.occurredAt == this.occurredAt);
}

class TimelineEventsCompanion extends UpdateCompanion<TimelineEvent> {
  final Value<String> id;
  final Value<String?> connectionId;
  final Value<TimelineEventType> type;
  final Value<String> title;
  final Value<String?> detail;
  final Value<int?> amount;
  final Value<String?> currency;
  final Value<String?> relatedId;
  final Value<String?> previousValue;
  final Value<String?> newValue;
  final Value<String> connectionSnapshot;
  final Value<DateTime> occurredAt;
  final Value<int> rowid;
  const TimelineEventsCompanion({
    this.id = const Value.absent(),
    this.connectionId = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.detail = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.relatedId = const Value.absent(),
    this.previousValue = const Value.absent(),
    this.newValue = const Value.absent(),
    this.connectionSnapshot = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TimelineEventsCompanion.insert({
    required String id,
    this.connectionId = const Value.absent(),
    required TimelineEventType type,
    required String title,
    this.detail = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.relatedId = const Value.absent(),
    this.previousValue = const Value.absent(),
    this.newValue = const Value.absent(),
    this.connectionSnapshot = const Value.absent(),
    required DateTime occurredAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       title = Value(title),
       occurredAt = Value(occurredAt);
  static Insertable<TimelineEvent> custom({
    Expression<String>? id,
    Expression<String>? connectionId,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? detail,
    Expression<int>? amount,
    Expression<String>? currency,
    Expression<String>? relatedId,
    Expression<String>? previousValue,
    Expression<String>? newValue,
    Expression<String>? connectionSnapshot,
    Expression<DateTime>? occurredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (connectionId != null) 'connection_id': connectionId,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (detail != null) 'detail': detail,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (relatedId != null) 'related_id': relatedId,
      if (previousValue != null) 'previous_value': previousValue,
      if (newValue != null) 'new_value': newValue,
      if (connectionSnapshot != null) 'connection_snapshot': connectionSnapshot,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TimelineEventsCompanion copyWith({
    Value<String>? id,
    Value<String?>? connectionId,
    Value<TimelineEventType>? type,
    Value<String>? title,
    Value<String?>? detail,
    Value<int?>? amount,
    Value<String?>? currency,
    Value<String?>? relatedId,
    Value<String?>? previousValue,
    Value<String?>? newValue,
    Value<String>? connectionSnapshot,
    Value<DateTime>? occurredAt,
    Value<int>? rowid,
  }) {
    return TimelineEventsCompanion(
      id: id ?? this.id,
      connectionId: connectionId ?? this.connectionId,
      type: type ?? this.type,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      relatedId: relatedId ?? this.relatedId,
      previousValue: previousValue ?? this.previousValue,
      newValue: newValue ?? this.newValue,
      connectionSnapshot: connectionSnapshot ?? this.connectionSnapshot,
      occurredAt: occurredAt ?? this.occurredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $TimelineEventsTable.$convertertype.toSql(type.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (relatedId.present) {
      map['related_id'] = Variable<String>(relatedId.value);
    }
    if (previousValue.present) {
      map['previous_value'] = Variable<String>(previousValue.value);
    }
    if (newValue.present) {
      map['new_value'] = Variable<String>(newValue.value);
    }
    if (connectionSnapshot.present) {
      map['connection_snapshot'] = Variable<String>(connectionSnapshot.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimelineEventsCompanion(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('detail: $detail, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('relatedId: $relatedId, ')
          ..write('previousValue: $previousValue, ')
          ..write('newValue: $newValue, ')
          ..write('connectionSnapshot: $connectionSnapshot, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _connectionIdMeta = const VerificationMeta(
    'connectionId',
  );
  @override
  late final GeneratedColumn<String> connectionId = GeneratedColumn<String>(
    'connection_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES connections (id) ON DELETE RESTRICT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AttachmentTarget, String>
  targetType = GeneratedColumn<String>(
    'target_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<AttachmentTarget>($AttachmentsTable.$convertertargetType);
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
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
  static const VerificationMeta _originalFileNameMeta = const VerificationMeta(
    'originalFileName',
  );
  @override
  late final GeneratedColumn<String> originalFileName = GeneratedColumn<String>(
    'original_file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [
    id,
    connectionId,
    targetType,
    targetId,
    displayName,
    originalFileName,
    relativePath,
    mimeType,
    sizeBytes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('connection_id')) {
      context.handle(
        _connectionIdMeta,
        connectionId.isAcceptableOrUnknown(
          data['connection_id']!,
          _connectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_connectionIdMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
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
    if (data.containsKey('original_file_name')) {
      context.handle(
        _originalFileNameMeta,
        originalFileName.isAcceptableOrUnknown(
          data['original_file_name']!,
          _originalFileNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalFileNameMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      connectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}connection_id'],
      )!,
      targetType: $AttachmentsTable.$convertertargetType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}target_type'],
        )!,
      ),
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      originalFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_file_name'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      ),
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AttachmentTarget, String, String>
  $convertertargetType = const EnumNameConverter<AttachmentTarget>(
    AttachmentTarget.values,
  );
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final String id;
  final String connectionId;
  final AttachmentTarget targetType;

  /// Recharge / bill / payment id, or the connection id itself.
  final String targetId;

  /// Display name; can be renamed without touching the file.
  final String displayName;
  final String originalFileName;

  /// Path relative to the app documents directory.
  final String relativePath;
  final String? mimeType;
  final int sizeBytes;
  final DateTime createdAt;
  const Attachment({
    required this.id,
    required this.connectionId,
    required this.targetType,
    required this.targetId,
    required this.displayName,
    required this.originalFileName,
    required this.relativePath,
    this.mimeType,
    required this.sizeBytes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['connection_id'] = Variable<String>(connectionId);
    {
      map['target_type'] = Variable<String>(
        $AttachmentsTable.$convertertargetType.toSql(targetType),
      );
    }
    map['target_id'] = Variable<String>(targetId);
    map['display_name'] = Variable<String>(displayName);
    map['original_file_name'] = Variable<String>(originalFileName);
    map['relative_path'] = Variable<String>(relativePath);
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      connectionId: Value(connectionId),
      targetType: Value(targetType),
      targetId: Value(targetId),
      displayName: Value(displayName),
      originalFileName: Value(originalFileName),
      relativePath: Value(relativePath),
      mimeType: mimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(mimeType),
      sizeBytes: Value(sizeBytes),
      createdAt: Value(createdAt),
    );
  }

  factory Attachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<String>(json['id']),
      connectionId: serializer.fromJson<String>(json['connectionId']),
      targetType: $AttachmentsTable.$convertertargetType.fromJson(
        serializer.fromJson<String>(json['targetType']),
      ),
      targetId: serializer.fromJson<String>(json['targetId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      originalFileName: serializer.fromJson<String>(json['originalFileName']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'connectionId': serializer.toJson<String>(connectionId),
      'targetType': serializer.toJson<String>(
        $AttachmentsTable.$convertertargetType.toJson(targetType),
      ),
      'targetId': serializer.toJson<String>(targetId),
      'displayName': serializer.toJson<String>(displayName),
      'originalFileName': serializer.toJson<String>(originalFileName),
      'relativePath': serializer.toJson<String>(relativePath),
      'mimeType': serializer.toJson<String?>(mimeType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Attachment copyWith({
    String? id,
    String? connectionId,
    AttachmentTarget? targetType,
    String? targetId,
    String? displayName,
    String? originalFileName,
    String? relativePath,
    Value<String?> mimeType = const Value.absent(),
    int? sizeBytes,
    DateTime? createdAt,
  }) => Attachment(
    id: id ?? this.id,
    connectionId: connectionId ?? this.connectionId,
    targetType: targetType ?? this.targetType,
    targetId: targetId ?? this.targetId,
    displayName: displayName ?? this.displayName,
    originalFileName: originalFileName ?? this.originalFileName,
    relativePath: relativePath ?? this.relativePath,
    mimeType: mimeType.present ? mimeType.value : this.mimeType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    createdAt: createdAt ?? this.createdAt,
  );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      connectionId: data.connectionId.present
          ? data.connectionId.value
          : this.connectionId,
      targetType: data.targetType.present
          ? data.targetType.value
          : this.targetType,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      originalFileName: data.originalFileName.present
          ? data.originalFileName.value
          : this.originalFileName,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('displayName: $displayName, ')
          ..write('originalFileName: $originalFileName, ')
          ..write('relativePath: $relativePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    connectionId,
    targetType,
    targetId,
    displayName,
    originalFileName,
    relativePath,
    mimeType,
    sizeBytes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.connectionId == this.connectionId &&
          other.targetType == this.targetType &&
          other.targetId == this.targetId &&
          other.displayName == this.displayName &&
          other.originalFileName == this.originalFileName &&
          other.relativePath == this.relativePath &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.createdAt == this.createdAt);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<String> id;
  final Value<String> connectionId;
  final Value<AttachmentTarget> targetType;
  final Value<String> targetId;
  final Value<String> displayName;
  final Value<String> originalFileName;
  final Value<String> relativePath;
  final Value<String?> mimeType;
  final Value<int> sizeBytes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.connectionId = const Value.absent(),
    this.targetType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.originalFileName = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String id,
    required String connectionId,
    required AttachmentTarget targetType,
    required String targetId,
    required String displayName,
    required String originalFileName,
    required String relativePath,
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       connectionId = Value(connectionId),
       targetType = Value(targetType),
       targetId = Value(targetId),
       displayName = Value(displayName),
       originalFileName = Value(originalFileName),
       relativePath = Value(relativePath),
       createdAt = Value(createdAt);
  static Insertable<Attachment> custom({
    Expression<String>? id,
    Expression<String>? connectionId,
    Expression<String>? targetType,
    Expression<String>? targetId,
    Expression<String>? displayName,
    Expression<String>? originalFileName,
    Expression<String>? relativePath,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (connectionId != null) 'connection_id': connectionId,
      if (targetType != null) 'target_type': targetType,
      if (targetId != null) 'target_id': targetId,
      if (displayName != null) 'display_name': displayName,
      if (originalFileName != null) 'original_file_name': originalFileName,
      if (relativePath != null) 'relative_path': relativePath,
      if (mimeType != null) 'mime_type': mimeType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? connectionId,
    Value<AttachmentTarget>? targetType,
    Value<String>? targetId,
    Value<String>? displayName,
    Value<String>? originalFileName,
    Value<String>? relativePath,
    Value<String?>? mimeType,
    Value<int>? sizeBytes,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      connectionId: connectionId ?? this.connectionId,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      displayName: displayName ?? this.displayName,
      originalFileName: originalFileName ?? this.originalFileName,
      relativePath: relativePath ?? this.relativePath,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (connectionId.present) {
      map['connection_id'] = Variable<String>(connectionId.value);
    }
    if (targetType.present) {
      map['target_type'] = Variable<String>(
        $AttachmentsTable.$convertertargetType.toSql(targetType.value),
      );
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (originalFileName.present) {
      map['original_file_name'] = Variable<String>(originalFileName.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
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
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('connectionId: $connectionId, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('displayName: $displayName, ')
          ..write('originalFileName: $originalFileName, ')
          ..write('relativePath: $relativePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SmsImportsTable extends SmsImports
    with TableInfo<$SmsImportsTable, SmsImport> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SmsImportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageHashMeta = const VerificationMeta(
    'messageHash',
  );
  @override
  late final GeneratedColumn<String> messageHash = GeneratedColumn<String>(
    'message_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _messageContentMeta = const VerificationMeta(
    'messageContent',
  );
  @override
  late final GeneratedColumn<String> messageContent = GeneratedColumn<String>(
    'message_content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parsedAmountMeta = const VerificationMeta(
    'parsedAmount',
  );
  @override
  late final GeneratedColumn<int> parsedAmount = GeneratedColumn<int>(
    'parsed_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> parsedDate =
      GeneratedColumn<String>(
        'parsed_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($SmsImportsTable.$converterparsedDaten);
  static const VerificationMeta _parsedValidityMeta = const VerificationMeta(
    'parsedValidity',
  );
  @override
  late final GeneratedColumn<int> parsedValidity = GeneratedColumn<int>(
    'parsed_validity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LocalDate?, String> parsedExpiry =
      GeneratedColumn<String>(
        'parsed_expiry',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<LocalDate?>($SmsImportsTable.$converterparsedExpiryn);
  static const VerificationMeta _matchedProviderMeta = const VerificationMeta(
    'matchedProvider',
  );
  @override
  late final GeneratedColumn<String> matchedProvider = GeneratedColumn<String>(
    'matched_provider',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matchedConnectionIdMeta =
      const VerificationMeta('matchedConnectionId');
  @override
  late final GeneratedColumn<String> matchedConnectionId =
      GeneratedColumn<String>(
        'matched_connection_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES connections (id) ON DELETE SET NULL',
        ),
      );
  static const VerificationMeta _rechargeIdMeta = const VerificationMeta(
    'rechargeId',
  );
  @override
  late final GeneratedColumn<String> rechargeId = GeneratedColumn<String>(
    'recharge_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recharges (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SmsImportStatus, String>
  confirmationStatus =
      GeneratedColumn<String>(
        'confirmation_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SmsImportStatus>(
        $SmsImportsTable.$converterconfirmationStatus,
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
  List<GeneratedColumn> get $columns => [
    id,
    messageHash,
    messageContent,
    parsedAmount,
    parsedDate,
    parsedValidity,
    parsedExpiry,
    matchedProvider,
    matchedConnectionId,
    rechargeId,
    confirmationStatus,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sms_imports';
  @override
  VerificationContext validateIntegrity(
    Insertable<SmsImport> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('message_hash')) {
      context.handle(
        _messageHashMeta,
        messageHash.isAcceptableOrUnknown(
          data['message_hash']!,
          _messageHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_messageHashMeta);
    }
    if (data.containsKey('message_content')) {
      context.handle(
        _messageContentMeta,
        messageContent.isAcceptableOrUnknown(
          data['message_content']!,
          _messageContentMeta,
        ),
      );
    }
    if (data.containsKey('parsed_amount')) {
      context.handle(
        _parsedAmountMeta,
        parsedAmount.isAcceptableOrUnknown(
          data['parsed_amount']!,
          _parsedAmountMeta,
        ),
      );
    }
    if (data.containsKey('parsed_validity')) {
      context.handle(
        _parsedValidityMeta,
        parsedValidity.isAcceptableOrUnknown(
          data['parsed_validity']!,
          _parsedValidityMeta,
        ),
      );
    }
    if (data.containsKey('matched_provider')) {
      context.handle(
        _matchedProviderMeta,
        matchedProvider.isAcceptableOrUnknown(
          data['matched_provider']!,
          _matchedProviderMeta,
        ),
      );
    }
    if (data.containsKey('matched_connection_id')) {
      context.handle(
        _matchedConnectionIdMeta,
        matchedConnectionId.isAcceptableOrUnknown(
          data['matched_connection_id']!,
          _matchedConnectionIdMeta,
        ),
      );
    }
    if (data.containsKey('recharge_id')) {
      context.handle(
        _rechargeIdMeta,
        rechargeId.isAcceptableOrUnknown(data['recharge_id']!, _rechargeIdMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SmsImport map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SmsImport(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      messageHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_hash'],
      )!,
      messageContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_content'],
      ),
      parsedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parsed_amount'],
      ),
      parsedDate: $SmsImportsTable.$converterparsedDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}parsed_date'],
        ),
      ),
      parsedValidity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parsed_validity'],
      ),
      parsedExpiry: $SmsImportsTable.$converterparsedExpiryn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}parsed_expiry'],
        ),
      ),
      matchedProvider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matched_provider'],
      ),
      matchedConnectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matched_connection_id'],
      ),
      rechargeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recharge_id'],
      ),
      confirmationStatus: $SmsImportsTable.$converterconfirmationStatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}confirmation_status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SmsImportsTable createAlias(String alias) {
    return $SmsImportsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LocalDate, String, String> $converterparsedDate =
      const LocalDateConverter();
  static JsonTypeConverter2<LocalDate?, String?, String?>
  $converterparsedDaten = JsonTypeConverter2.asNullable($converterparsedDate);
  static JsonTypeConverter2<LocalDate, String, String> $converterparsedExpiry =
      const LocalDateConverter();
  static JsonTypeConverter2<LocalDate?, String?, String?>
  $converterparsedExpiryn = JsonTypeConverter2.asNullable(
    $converterparsedExpiry,
  );
  static JsonTypeConverter2<SmsImportStatus, String, String>
  $converterconfirmationStatus = const EnumNameConverter<SmsImportStatus>(
    SmsImportStatus.values,
  );
}

class SmsImport extends DataClass implements Insertable<SmsImport> {
  final String id;
  final String messageHash;
  final String? messageContent;
  final int? parsedAmount;
  final LocalDate? parsedDate;
  final int? parsedValidity;
  final LocalDate? parsedExpiry;
  final String? matchedProvider;
  final String? matchedConnectionId;
  final String? rechargeId;
  final SmsImportStatus confirmationStatus;
  final DateTime createdAt;
  const SmsImport({
    required this.id,
    required this.messageHash,
    this.messageContent,
    this.parsedAmount,
    this.parsedDate,
    this.parsedValidity,
    this.parsedExpiry,
    this.matchedProvider,
    this.matchedConnectionId,
    this.rechargeId,
    required this.confirmationStatus,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['message_hash'] = Variable<String>(messageHash);
    if (!nullToAbsent || messageContent != null) {
      map['message_content'] = Variable<String>(messageContent);
    }
    if (!nullToAbsent || parsedAmount != null) {
      map['parsed_amount'] = Variable<int>(parsedAmount);
    }
    if (!nullToAbsent || parsedDate != null) {
      map['parsed_date'] = Variable<String>(
        $SmsImportsTable.$converterparsedDaten.toSql(parsedDate),
      );
    }
    if (!nullToAbsent || parsedValidity != null) {
      map['parsed_validity'] = Variable<int>(parsedValidity);
    }
    if (!nullToAbsent || parsedExpiry != null) {
      map['parsed_expiry'] = Variable<String>(
        $SmsImportsTable.$converterparsedExpiryn.toSql(parsedExpiry),
      );
    }
    if (!nullToAbsent || matchedProvider != null) {
      map['matched_provider'] = Variable<String>(matchedProvider);
    }
    if (!nullToAbsent || matchedConnectionId != null) {
      map['matched_connection_id'] = Variable<String>(matchedConnectionId);
    }
    if (!nullToAbsent || rechargeId != null) {
      map['recharge_id'] = Variable<String>(rechargeId);
    }
    {
      map['confirmation_status'] = Variable<String>(
        $SmsImportsTable.$converterconfirmationStatus.toSql(confirmationStatus),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SmsImportsCompanion toCompanion(bool nullToAbsent) {
    return SmsImportsCompanion(
      id: Value(id),
      messageHash: Value(messageHash),
      messageContent: messageContent == null && nullToAbsent
          ? const Value.absent()
          : Value(messageContent),
      parsedAmount: parsedAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(parsedAmount),
      parsedDate: parsedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(parsedDate),
      parsedValidity: parsedValidity == null && nullToAbsent
          ? const Value.absent()
          : Value(parsedValidity),
      parsedExpiry: parsedExpiry == null && nullToAbsent
          ? const Value.absent()
          : Value(parsedExpiry),
      matchedProvider: matchedProvider == null && nullToAbsent
          ? const Value.absent()
          : Value(matchedProvider),
      matchedConnectionId: matchedConnectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(matchedConnectionId),
      rechargeId: rechargeId == null && nullToAbsent
          ? const Value.absent()
          : Value(rechargeId),
      confirmationStatus: Value(confirmationStatus),
      createdAt: Value(createdAt),
    );
  }

  factory SmsImport.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SmsImport(
      id: serializer.fromJson<String>(json['id']),
      messageHash: serializer.fromJson<String>(json['messageHash']),
      messageContent: serializer.fromJson<String?>(json['messageContent']),
      parsedAmount: serializer.fromJson<int?>(json['parsedAmount']),
      parsedDate: $SmsImportsTable.$converterparsedDaten.fromJson(
        serializer.fromJson<String?>(json['parsedDate']),
      ),
      parsedValidity: serializer.fromJson<int?>(json['parsedValidity']),
      parsedExpiry: $SmsImportsTable.$converterparsedExpiryn.fromJson(
        serializer.fromJson<String?>(json['parsedExpiry']),
      ),
      matchedProvider: serializer.fromJson<String?>(json['matchedProvider']),
      matchedConnectionId: serializer.fromJson<String?>(
        json['matchedConnectionId'],
      ),
      rechargeId: serializer.fromJson<String?>(json['rechargeId']),
      confirmationStatus: $SmsImportsTable.$converterconfirmationStatus
          .fromJson(serializer.fromJson<String>(json['confirmationStatus'])),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'messageHash': serializer.toJson<String>(messageHash),
      'messageContent': serializer.toJson<String?>(messageContent),
      'parsedAmount': serializer.toJson<int?>(parsedAmount),
      'parsedDate': serializer.toJson<String?>(
        $SmsImportsTable.$converterparsedDaten.toJson(parsedDate),
      ),
      'parsedValidity': serializer.toJson<int?>(parsedValidity),
      'parsedExpiry': serializer.toJson<String?>(
        $SmsImportsTable.$converterparsedExpiryn.toJson(parsedExpiry),
      ),
      'matchedProvider': serializer.toJson<String?>(matchedProvider),
      'matchedConnectionId': serializer.toJson<String?>(matchedConnectionId),
      'rechargeId': serializer.toJson<String?>(rechargeId),
      'confirmationStatus': serializer.toJson<String>(
        $SmsImportsTable.$converterconfirmationStatus.toJson(
          confirmationStatus,
        ),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SmsImport copyWith({
    String? id,
    String? messageHash,
    Value<String?> messageContent = const Value.absent(),
    Value<int?> parsedAmount = const Value.absent(),
    Value<LocalDate?> parsedDate = const Value.absent(),
    Value<int?> parsedValidity = const Value.absent(),
    Value<LocalDate?> parsedExpiry = const Value.absent(),
    Value<String?> matchedProvider = const Value.absent(),
    Value<String?> matchedConnectionId = const Value.absent(),
    Value<String?> rechargeId = const Value.absent(),
    SmsImportStatus? confirmationStatus,
    DateTime? createdAt,
  }) => SmsImport(
    id: id ?? this.id,
    messageHash: messageHash ?? this.messageHash,
    messageContent: messageContent.present
        ? messageContent.value
        : this.messageContent,
    parsedAmount: parsedAmount.present ? parsedAmount.value : this.parsedAmount,
    parsedDate: parsedDate.present ? parsedDate.value : this.parsedDate,
    parsedValidity: parsedValidity.present
        ? parsedValidity.value
        : this.parsedValidity,
    parsedExpiry: parsedExpiry.present ? parsedExpiry.value : this.parsedExpiry,
    matchedProvider: matchedProvider.present
        ? matchedProvider.value
        : this.matchedProvider,
    matchedConnectionId: matchedConnectionId.present
        ? matchedConnectionId.value
        : this.matchedConnectionId,
    rechargeId: rechargeId.present ? rechargeId.value : this.rechargeId,
    confirmationStatus: confirmationStatus ?? this.confirmationStatus,
    createdAt: createdAt ?? this.createdAt,
  );
  SmsImport copyWithCompanion(SmsImportsCompanion data) {
    return SmsImport(
      id: data.id.present ? data.id.value : this.id,
      messageHash: data.messageHash.present
          ? data.messageHash.value
          : this.messageHash,
      messageContent: data.messageContent.present
          ? data.messageContent.value
          : this.messageContent,
      parsedAmount: data.parsedAmount.present
          ? data.parsedAmount.value
          : this.parsedAmount,
      parsedDate: data.parsedDate.present
          ? data.parsedDate.value
          : this.parsedDate,
      parsedValidity: data.parsedValidity.present
          ? data.parsedValidity.value
          : this.parsedValidity,
      parsedExpiry: data.parsedExpiry.present
          ? data.parsedExpiry.value
          : this.parsedExpiry,
      matchedProvider: data.matchedProvider.present
          ? data.matchedProvider.value
          : this.matchedProvider,
      matchedConnectionId: data.matchedConnectionId.present
          ? data.matchedConnectionId.value
          : this.matchedConnectionId,
      rechargeId: data.rechargeId.present
          ? data.rechargeId.value
          : this.rechargeId,
      confirmationStatus: data.confirmationStatus.present
          ? data.confirmationStatus.value
          : this.confirmationStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SmsImport(')
          ..write('id: $id, ')
          ..write('messageHash: $messageHash, ')
          ..write('messageContent: $messageContent, ')
          ..write('parsedAmount: $parsedAmount, ')
          ..write('parsedDate: $parsedDate, ')
          ..write('parsedValidity: $parsedValidity, ')
          ..write('parsedExpiry: $parsedExpiry, ')
          ..write('matchedProvider: $matchedProvider, ')
          ..write('matchedConnectionId: $matchedConnectionId, ')
          ..write('rechargeId: $rechargeId, ')
          ..write('confirmationStatus: $confirmationStatus, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    messageHash,
    messageContent,
    parsedAmount,
    parsedDate,
    parsedValidity,
    parsedExpiry,
    matchedProvider,
    matchedConnectionId,
    rechargeId,
    confirmationStatus,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SmsImport &&
          other.id == this.id &&
          other.messageHash == this.messageHash &&
          other.messageContent == this.messageContent &&
          other.parsedAmount == this.parsedAmount &&
          other.parsedDate == this.parsedDate &&
          other.parsedValidity == this.parsedValidity &&
          other.parsedExpiry == this.parsedExpiry &&
          other.matchedProvider == this.matchedProvider &&
          other.matchedConnectionId == this.matchedConnectionId &&
          other.rechargeId == this.rechargeId &&
          other.confirmationStatus == this.confirmationStatus &&
          other.createdAt == this.createdAt);
}

class SmsImportsCompanion extends UpdateCompanion<SmsImport> {
  final Value<String> id;
  final Value<String> messageHash;
  final Value<String?> messageContent;
  final Value<int?> parsedAmount;
  final Value<LocalDate?> parsedDate;
  final Value<int?> parsedValidity;
  final Value<LocalDate?> parsedExpiry;
  final Value<String?> matchedProvider;
  final Value<String?> matchedConnectionId;
  final Value<String?> rechargeId;
  final Value<SmsImportStatus> confirmationStatus;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SmsImportsCompanion({
    this.id = const Value.absent(),
    this.messageHash = const Value.absent(),
    this.messageContent = const Value.absent(),
    this.parsedAmount = const Value.absent(),
    this.parsedDate = const Value.absent(),
    this.parsedValidity = const Value.absent(),
    this.parsedExpiry = const Value.absent(),
    this.matchedProvider = const Value.absent(),
    this.matchedConnectionId = const Value.absent(),
    this.rechargeId = const Value.absent(),
    this.confirmationStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SmsImportsCompanion.insert({
    required String id,
    required String messageHash,
    this.messageContent = const Value.absent(),
    this.parsedAmount = const Value.absent(),
    this.parsedDate = const Value.absent(),
    this.parsedValidity = const Value.absent(),
    this.parsedExpiry = const Value.absent(),
    this.matchedProvider = const Value.absent(),
    this.matchedConnectionId = const Value.absent(),
    this.rechargeId = const Value.absent(),
    required SmsImportStatus confirmationStatus,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       messageHash = Value(messageHash),
       confirmationStatus = Value(confirmationStatus),
       createdAt = Value(createdAt);
  static Insertable<SmsImport> custom({
    Expression<String>? id,
    Expression<String>? messageHash,
    Expression<String>? messageContent,
    Expression<int>? parsedAmount,
    Expression<String>? parsedDate,
    Expression<int>? parsedValidity,
    Expression<String>? parsedExpiry,
    Expression<String>? matchedProvider,
    Expression<String>? matchedConnectionId,
    Expression<String>? rechargeId,
    Expression<String>? confirmationStatus,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (messageHash != null) 'message_hash': messageHash,
      if (messageContent != null) 'message_content': messageContent,
      if (parsedAmount != null) 'parsed_amount': parsedAmount,
      if (parsedDate != null) 'parsed_date': parsedDate,
      if (parsedValidity != null) 'parsed_validity': parsedValidity,
      if (parsedExpiry != null) 'parsed_expiry': parsedExpiry,
      if (matchedProvider != null) 'matched_provider': matchedProvider,
      if (matchedConnectionId != null)
        'matched_connection_id': matchedConnectionId,
      if (rechargeId != null) 'recharge_id': rechargeId,
      if (confirmationStatus != null) 'confirmation_status': confirmationStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SmsImportsCompanion copyWith({
    Value<String>? id,
    Value<String>? messageHash,
    Value<String?>? messageContent,
    Value<int?>? parsedAmount,
    Value<LocalDate?>? parsedDate,
    Value<int?>? parsedValidity,
    Value<LocalDate?>? parsedExpiry,
    Value<String?>? matchedProvider,
    Value<String?>? matchedConnectionId,
    Value<String?>? rechargeId,
    Value<SmsImportStatus>? confirmationStatus,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SmsImportsCompanion(
      id: id ?? this.id,
      messageHash: messageHash ?? this.messageHash,
      messageContent: messageContent ?? this.messageContent,
      parsedAmount: parsedAmount ?? this.parsedAmount,
      parsedDate: parsedDate ?? this.parsedDate,
      parsedValidity: parsedValidity ?? this.parsedValidity,
      parsedExpiry: parsedExpiry ?? this.parsedExpiry,
      matchedProvider: matchedProvider ?? this.matchedProvider,
      matchedConnectionId: matchedConnectionId ?? this.matchedConnectionId,
      rechargeId: rechargeId ?? this.rechargeId,
      confirmationStatus: confirmationStatus ?? this.confirmationStatus,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (messageHash.present) {
      map['message_hash'] = Variable<String>(messageHash.value);
    }
    if (messageContent.present) {
      map['message_content'] = Variable<String>(messageContent.value);
    }
    if (parsedAmount.present) {
      map['parsed_amount'] = Variable<int>(parsedAmount.value);
    }
    if (parsedDate.present) {
      map['parsed_date'] = Variable<String>(
        $SmsImportsTable.$converterparsedDaten.toSql(parsedDate.value),
      );
    }
    if (parsedValidity.present) {
      map['parsed_validity'] = Variable<int>(parsedValidity.value);
    }
    if (parsedExpiry.present) {
      map['parsed_expiry'] = Variable<String>(
        $SmsImportsTable.$converterparsedExpiryn.toSql(parsedExpiry.value),
      );
    }
    if (matchedProvider.present) {
      map['matched_provider'] = Variable<String>(matchedProvider.value);
    }
    if (matchedConnectionId.present) {
      map['matched_connection_id'] = Variable<String>(
        matchedConnectionId.value,
      );
    }
    if (rechargeId.present) {
      map['recharge_id'] = Variable<String>(rechargeId.value);
    }
    if (confirmationStatus.present) {
      map['confirmation_status'] = Variable<String>(
        $SmsImportsTable.$converterconfirmationStatus.toSql(
          confirmationStatus.value,
        ),
      );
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
    return (StringBuffer('SmsImportsCompanion(')
          ..write('id: $id, ')
          ..write('messageHash: $messageHash, ')
          ..write('messageContent: $messageContent, ')
          ..write('parsedAmount: $parsedAmount, ')
          ..write('parsedDate: $parsedDate, ')
          ..write('parsedValidity: $parsedValidity, ')
          ..write('parsedExpiry: $parsedExpiry, ')
          ..write('matchedProvider: $matchedProvider, ')
          ..write('matchedConnectionId: $matchedConnectionId, ')
          ..write('rechargeId: $rechargeId, ')
          ..write('confirmationStatus: $confirmationStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanPresetsTable extends PlanPresets
    with TableInfo<$PlanPresetsTable, PlanPreset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanPresetsTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ServiceModel, String>
  serviceModel = GeneratedColumn<String>(
    'service_model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ServiceModel>($PlanPresetsTable.$converterserviceModel);
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES providers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _basePriceMeta = const VerificationMeta(
    'basePrice',
  );
  @override
  late final GeneratedColumn<int> basePrice = GeneratedColumn<int>(
    'base_price',
    aliasedName,
    false,
    check: () => ComparableExpr(basePrice).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  static const VerificationMeta _addGstMeta = const VerificationMeta('addGst');
  @override
  late final GeneratedColumn<bool> addGst = GeneratedColumn<bool>(
    'add_gst',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("add_gst" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _gstPercentMeta = const VerificationMeta(
    'gstPercent',
  );
  @override
  late final GeneratedColumn<int> gstPercent = GeneratedColumn<int>(
    'gst_percent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(18),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RechargePlanType, String>
  planType = GeneratedColumn<String>(
    'plan_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(RechargePlanType.combo.name),
  ).withConverter<RechargePlanType>($PlanPresetsTable.$converterplanType);
  @override
  late final GeneratedColumnWithTypeConverter<ValidityKind, String>
  validityKind = GeneratedColumn<String>(
    'validity_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(ValidityKind.days.name),
  ).withConverter<ValidityKind>($PlanPresetsTable.$convertervalidityKind);
  static const VerificationMeta _validityValueMeta = const VerificationMeta(
    'validityValue',
  );
  @override
  late final GeneratedColumn<int> validityValue = GeneratedColumn<int>(
    'validity_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BillingCycle, String>
  billingCycle = GeneratedColumn<String>(
    'billing_cycle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(BillingCycle.monthly.name),
  ).withConverter<BillingCycle>($PlanPresetsTable.$converterbillingCycle);
  static const VerificationMeta _dataAllowanceMeta = const VerificationMeta(
    'dataAllowance',
  );
  @override
  late final GeneratedColumn<String> dataAllowance = GeneratedColumn<String>(
    'data_allowance',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _callingBenefitsMeta = const VerificationMeta(
    'callingBenefits',
  );
  @override
  late final GeneratedColumn<String> callingBenefits = GeneratedColumn<String>(
    'calling_benefits',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _smsBenefitsMeta = const VerificationMeta(
    'smsBenefits',
  );
  @override
  late final GeneratedColumn<String> smsBenefits = GeneratedColumn<String>(
    'sms_benefits',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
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
    name,
    serviceModel,
    providerId,
    basePrice,
    currency,
    addGst,
    gstPercent,
    planType,
    validityKind,
    validityValue,
    billingCycle,
    dataAllowance,
    callingBenefits,
    smsBenefits,
    description,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_presets';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanPreset> instance, {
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
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    }
    if (data.containsKey('base_price')) {
      context.handle(
        _basePriceMeta,
        basePrice.isAcceptableOrUnknown(data['base_price']!, _basePriceMeta),
      );
    } else if (isInserting) {
      context.missing(_basePriceMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('add_gst')) {
      context.handle(
        _addGstMeta,
        addGst.isAcceptableOrUnknown(data['add_gst']!, _addGstMeta),
      );
    }
    if (data.containsKey('gst_percent')) {
      context.handle(
        _gstPercentMeta,
        gstPercent.isAcceptableOrUnknown(data['gst_percent']!, _gstPercentMeta),
      );
    }
    if (data.containsKey('validity_value')) {
      context.handle(
        _validityValueMeta,
        validityValue.isAcceptableOrUnknown(
          data['validity_value']!,
          _validityValueMeta,
        ),
      );
    }
    if (data.containsKey('data_allowance')) {
      context.handle(
        _dataAllowanceMeta,
        dataAllowance.isAcceptableOrUnknown(
          data['data_allowance']!,
          _dataAllowanceMeta,
        ),
      );
    }
    if (data.containsKey('calling_benefits')) {
      context.handle(
        _callingBenefitsMeta,
        callingBenefits.isAcceptableOrUnknown(
          data['calling_benefits']!,
          _callingBenefitsMeta,
        ),
      );
    }
    if (data.containsKey('sms_benefits')) {
      context.handle(
        _smsBenefitsMeta,
        smsBenefits.isAcceptableOrUnknown(
          data['sms_benefits']!,
          _smsBenefitsMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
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
  PlanPreset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanPreset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      serviceModel: $PlanPresetsTable.$converterserviceModel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}service_model'],
        )!,
      ),
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      ),
      basePrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_price'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      addGst: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}add_gst'],
      )!,
      gstPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gst_percent'],
      )!,
      planType: $PlanPresetsTable.$converterplanType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}plan_type'],
        )!,
      ),
      validityKind: $PlanPresetsTable.$convertervalidityKind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}validity_kind'],
        )!,
      ),
      validityValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}validity_value'],
      ),
      billingCycle: $PlanPresetsTable.$converterbillingCycle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}billing_cycle'],
        )!,
      ),
      dataAllowance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_allowance'],
      ),
      callingBenefits: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calling_benefits'],
      ),
      smsBenefits: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sms_benefits'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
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
  $PlanPresetsTable createAlias(String alias) {
    return $PlanPresetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ServiceModel, String, String>
  $converterserviceModel = const EnumNameConverter<ServiceModel>(
    ServiceModel.values,
  );
  static JsonTypeConverter2<RechargePlanType, String, String>
  $converterplanType = const EnumNameConverter<RechargePlanType>(
    RechargePlanType.values,
  );
  static JsonTypeConverter2<ValidityKind, String, String>
  $convertervalidityKind = const EnumNameConverter<ValidityKind>(
    ValidityKind.values,
  );
  static JsonTypeConverter2<BillingCycle, String, String>
  $converterbillingCycle = const EnumNameConverter<BillingCycle>(
    BillingCycle.values,
  );
}

class PlanPreset extends DataClass implements Insertable<PlanPreset> {
  final String id;
  final String name;

  /// prepaid (recharges) or billing (postpaid bills).
  final ServiceModel serviceModel;

  /// Operator the plan belongs to; null = any operator.
  final String? providerId;

  /// Price before tax, in minor units.
  final int basePrice;
  final String currency;

  /// Add GST on top of [basePrice].
  final bool addGst;
  final int gstPercent;
  final RechargePlanType planType;

  /// Prepaid validity.
  final ValidityKind validityKind;
  final int? validityValue;

  /// Postpaid billing cycle.
  final BillingCycle billingCycle;
  final String? dataAllowance;
  final String? callingBenefits;
  final String? smsBenefits;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PlanPreset({
    required this.id,
    required this.name,
    required this.serviceModel,
    this.providerId,
    required this.basePrice,
    required this.currency,
    required this.addGst,
    required this.gstPercent,
    required this.planType,
    required this.validityKind,
    this.validityValue,
    required this.billingCycle,
    this.dataAllowance,
    this.callingBenefits,
    this.smsBenefits,
    this.description,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['service_model'] = Variable<String>(
        $PlanPresetsTable.$converterserviceModel.toSql(serviceModel),
      );
    }
    if (!nullToAbsent || providerId != null) {
      map['provider_id'] = Variable<String>(providerId);
    }
    map['base_price'] = Variable<int>(basePrice);
    map['currency'] = Variable<String>(currency);
    map['add_gst'] = Variable<bool>(addGst);
    map['gst_percent'] = Variable<int>(gstPercent);
    {
      map['plan_type'] = Variable<String>(
        $PlanPresetsTable.$converterplanType.toSql(planType),
      );
    }
    {
      map['validity_kind'] = Variable<String>(
        $PlanPresetsTable.$convertervalidityKind.toSql(validityKind),
      );
    }
    if (!nullToAbsent || validityValue != null) {
      map['validity_value'] = Variable<int>(validityValue);
    }
    {
      map['billing_cycle'] = Variable<String>(
        $PlanPresetsTable.$converterbillingCycle.toSql(billingCycle),
      );
    }
    if (!nullToAbsent || dataAllowance != null) {
      map['data_allowance'] = Variable<String>(dataAllowance);
    }
    if (!nullToAbsent || callingBenefits != null) {
      map['calling_benefits'] = Variable<String>(callingBenefits);
    }
    if (!nullToAbsent || smsBenefits != null) {
      map['sms_benefits'] = Variable<String>(smsBenefits);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PlanPresetsCompanion toCompanion(bool nullToAbsent) {
    return PlanPresetsCompanion(
      id: Value(id),
      name: Value(name),
      serviceModel: Value(serviceModel),
      providerId: providerId == null && nullToAbsent
          ? const Value.absent()
          : Value(providerId),
      basePrice: Value(basePrice),
      currency: Value(currency),
      addGst: Value(addGst),
      gstPercent: Value(gstPercent),
      planType: Value(planType),
      validityKind: Value(validityKind),
      validityValue: validityValue == null && nullToAbsent
          ? const Value.absent()
          : Value(validityValue),
      billingCycle: Value(billingCycle),
      dataAllowance: dataAllowance == null && nullToAbsent
          ? const Value.absent()
          : Value(dataAllowance),
      callingBenefits: callingBenefits == null && nullToAbsent
          ? const Value.absent()
          : Value(callingBenefits),
      smsBenefits: smsBenefits == null && nullToAbsent
          ? const Value.absent()
          : Value(smsBenefits),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlanPreset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanPreset(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      serviceModel: $PlanPresetsTable.$converterserviceModel.fromJson(
        serializer.fromJson<String>(json['serviceModel']),
      ),
      providerId: serializer.fromJson<String?>(json['providerId']),
      basePrice: serializer.fromJson<int>(json['basePrice']),
      currency: serializer.fromJson<String>(json['currency']),
      addGst: serializer.fromJson<bool>(json['addGst']),
      gstPercent: serializer.fromJson<int>(json['gstPercent']),
      planType: $PlanPresetsTable.$converterplanType.fromJson(
        serializer.fromJson<String>(json['planType']),
      ),
      validityKind: $PlanPresetsTable.$convertervalidityKind.fromJson(
        serializer.fromJson<String>(json['validityKind']),
      ),
      validityValue: serializer.fromJson<int?>(json['validityValue']),
      billingCycle: $PlanPresetsTable.$converterbillingCycle.fromJson(
        serializer.fromJson<String>(json['billingCycle']),
      ),
      dataAllowance: serializer.fromJson<String?>(json['dataAllowance']),
      callingBenefits: serializer.fromJson<String?>(json['callingBenefits']),
      smsBenefits: serializer.fromJson<String?>(json['smsBenefits']),
      description: serializer.fromJson<String?>(json['description']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'serviceModel': serializer.toJson<String>(
        $PlanPresetsTable.$converterserviceModel.toJson(serviceModel),
      ),
      'providerId': serializer.toJson<String?>(providerId),
      'basePrice': serializer.toJson<int>(basePrice),
      'currency': serializer.toJson<String>(currency),
      'addGst': serializer.toJson<bool>(addGst),
      'gstPercent': serializer.toJson<int>(gstPercent),
      'planType': serializer.toJson<String>(
        $PlanPresetsTable.$converterplanType.toJson(planType),
      ),
      'validityKind': serializer.toJson<String>(
        $PlanPresetsTable.$convertervalidityKind.toJson(validityKind),
      ),
      'validityValue': serializer.toJson<int?>(validityValue),
      'billingCycle': serializer.toJson<String>(
        $PlanPresetsTable.$converterbillingCycle.toJson(billingCycle),
      ),
      'dataAllowance': serializer.toJson<String?>(dataAllowance),
      'callingBenefits': serializer.toJson<String?>(callingBenefits),
      'smsBenefits': serializer.toJson<String?>(smsBenefits),
      'description': serializer.toJson<String?>(description),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PlanPreset copyWith({
    String? id,
    String? name,
    ServiceModel? serviceModel,
    Value<String?> providerId = const Value.absent(),
    int? basePrice,
    String? currency,
    bool? addGst,
    int? gstPercent,
    RechargePlanType? planType,
    ValidityKind? validityKind,
    Value<int?> validityValue = const Value.absent(),
    BillingCycle? billingCycle,
    Value<String?> dataAllowance = const Value.absent(),
    Value<String?> callingBenefits = const Value.absent(),
    Value<String?> smsBenefits = const Value.absent(),
    Value<String?> description = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PlanPreset(
    id: id ?? this.id,
    name: name ?? this.name,
    serviceModel: serviceModel ?? this.serviceModel,
    providerId: providerId.present ? providerId.value : this.providerId,
    basePrice: basePrice ?? this.basePrice,
    currency: currency ?? this.currency,
    addGst: addGst ?? this.addGst,
    gstPercent: gstPercent ?? this.gstPercent,
    planType: planType ?? this.planType,
    validityKind: validityKind ?? this.validityKind,
    validityValue: validityValue.present
        ? validityValue.value
        : this.validityValue,
    billingCycle: billingCycle ?? this.billingCycle,
    dataAllowance: dataAllowance.present
        ? dataAllowance.value
        : this.dataAllowance,
    callingBenefits: callingBenefits.present
        ? callingBenefits.value
        : this.callingBenefits,
    smsBenefits: smsBenefits.present ? smsBenefits.value : this.smsBenefits,
    description: description.present ? description.value : this.description,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlanPreset copyWithCompanion(PlanPresetsCompanion data) {
    return PlanPreset(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      serviceModel: data.serviceModel.present
          ? data.serviceModel.value
          : this.serviceModel,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      basePrice: data.basePrice.present ? data.basePrice.value : this.basePrice,
      currency: data.currency.present ? data.currency.value : this.currency,
      addGst: data.addGst.present ? data.addGst.value : this.addGst,
      gstPercent: data.gstPercent.present
          ? data.gstPercent.value
          : this.gstPercent,
      planType: data.planType.present ? data.planType.value : this.planType,
      validityKind: data.validityKind.present
          ? data.validityKind.value
          : this.validityKind,
      validityValue: data.validityValue.present
          ? data.validityValue.value
          : this.validityValue,
      billingCycle: data.billingCycle.present
          ? data.billingCycle.value
          : this.billingCycle,
      dataAllowance: data.dataAllowance.present
          ? data.dataAllowance.value
          : this.dataAllowance,
      callingBenefits: data.callingBenefits.present
          ? data.callingBenefits.value
          : this.callingBenefits,
      smsBenefits: data.smsBenefits.present
          ? data.smsBenefits.value
          : this.smsBenefits,
      description: data.description.present
          ? data.description.value
          : this.description,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanPreset(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('serviceModel: $serviceModel, ')
          ..write('providerId: $providerId, ')
          ..write('basePrice: $basePrice, ')
          ..write('currency: $currency, ')
          ..write('addGst: $addGst, ')
          ..write('gstPercent: $gstPercent, ')
          ..write('planType: $planType, ')
          ..write('validityKind: $validityKind, ')
          ..write('validityValue: $validityValue, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('dataAllowance: $dataAllowance, ')
          ..write('callingBenefits: $callingBenefits, ')
          ..write('smsBenefits: $smsBenefits, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    serviceModel,
    providerId,
    basePrice,
    currency,
    addGst,
    gstPercent,
    planType,
    validityKind,
    validityValue,
    billingCycle,
    dataAllowance,
    callingBenefits,
    smsBenefits,
    description,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanPreset &&
          other.id == this.id &&
          other.name == this.name &&
          other.serviceModel == this.serviceModel &&
          other.providerId == this.providerId &&
          other.basePrice == this.basePrice &&
          other.currency == this.currency &&
          other.addGst == this.addGst &&
          other.gstPercent == this.gstPercent &&
          other.planType == this.planType &&
          other.validityKind == this.validityKind &&
          other.validityValue == this.validityValue &&
          other.billingCycle == this.billingCycle &&
          other.dataAllowance == this.dataAllowance &&
          other.callingBenefits == this.callingBenefits &&
          other.smsBenefits == this.smsBenefits &&
          other.description == this.description &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PlanPresetsCompanion extends UpdateCompanion<PlanPreset> {
  final Value<String> id;
  final Value<String> name;
  final Value<ServiceModel> serviceModel;
  final Value<String?> providerId;
  final Value<int> basePrice;
  final Value<String> currency;
  final Value<bool> addGst;
  final Value<int> gstPercent;
  final Value<RechargePlanType> planType;
  final Value<ValidityKind> validityKind;
  final Value<int?> validityValue;
  final Value<BillingCycle> billingCycle;
  final Value<String?> dataAllowance;
  final Value<String?> callingBenefits;
  final Value<String?> smsBenefits;
  final Value<String?> description;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PlanPresetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.serviceModel = const Value.absent(),
    this.providerId = const Value.absent(),
    this.basePrice = const Value.absent(),
    this.currency = const Value.absent(),
    this.addGst = const Value.absent(),
    this.gstPercent = const Value.absent(),
    this.planType = const Value.absent(),
    this.validityKind = const Value.absent(),
    this.validityValue = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.dataAllowance = const Value.absent(),
    this.callingBenefits = const Value.absent(),
    this.smsBenefits = const Value.absent(),
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanPresetsCompanion.insert({
    required String id,
    required String name,
    required ServiceModel serviceModel,
    this.providerId = const Value.absent(),
    required int basePrice,
    this.currency = const Value.absent(),
    this.addGst = const Value.absent(),
    this.gstPercent = const Value.absent(),
    this.planType = const Value.absent(),
    this.validityKind = const Value.absent(),
    this.validityValue = const Value.absent(),
    this.billingCycle = const Value.absent(),
    this.dataAllowance = const Value.absent(),
    this.callingBenefits = const Value.absent(),
    this.smsBenefits = const Value.absent(),
    this.description = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       serviceModel = Value(serviceModel),
       basePrice = Value(basePrice),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PlanPreset> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? serviceModel,
    Expression<String>? providerId,
    Expression<int>? basePrice,
    Expression<String>? currency,
    Expression<bool>? addGst,
    Expression<int>? gstPercent,
    Expression<String>? planType,
    Expression<String>? validityKind,
    Expression<int>? validityValue,
    Expression<String>? billingCycle,
    Expression<String>? dataAllowance,
    Expression<String>? callingBenefits,
    Expression<String>? smsBenefits,
    Expression<String>? description,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (serviceModel != null) 'service_model': serviceModel,
      if (providerId != null) 'provider_id': providerId,
      if (basePrice != null) 'base_price': basePrice,
      if (currency != null) 'currency': currency,
      if (addGst != null) 'add_gst': addGst,
      if (gstPercent != null) 'gst_percent': gstPercent,
      if (planType != null) 'plan_type': planType,
      if (validityKind != null) 'validity_kind': validityKind,
      if (validityValue != null) 'validity_value': validityValue,
      if (billingCycle != null) 'billing_cycle': billingCycle,
      if (dataAllowance != null) 'data_allowance': dataAllowance,
      if (callingBenefits != null) 'calling_benefits': callingBenefits,
      if (smsBenefits != null) 'sms_benefits': smsBenefits,
      if (description != null) 'description': description,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanPresetsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<ServiceModel>? serviceModel,
    Value<String?>? providerId,
    Value<int>? basePrice,
    Value<String>? currency,
    Value<bool>? addGst,
    Value<int>? gstPercent,
    Value<RechargePlanType>? planType,
    Value<ValidityKind>? validityKind,
    Value<int?>? validityValue,
    Value<BillingCycle>? billingCycle,
    Value<String?>? dataAllowance,
    Value<String?>? callingBenefits,
    Value<String?>? smsBenefits,
    Value<String?>? description,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlanPresetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      serviceModel: serviceModel ?? this.serviceModel,
      providerId: providerId ?? this.providerId,
      basePrice: basePrice ?? this.basePrice,
      currency: currency ?? this.currency,
      addGst: addGst ?? this.addGst,
      gstPercent: gstPercent ?? this.gstPercent,
      planType: planType ?? this.planType,
      validityKind: validityKind ?? this.validityKind,
      validityValue: validityValue ?? this.validityValue,
      billingCycle: billingCycle ?? this.billingCycle,
      dataAllowance: dataAllowance ?? this.dataAllowance,
      callingBenefits: callingBenefits ?? this.callingBenefits,
      smsBenefits: smsBenefits ?? this.smsBenefits,
      description: description ?? this.description,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (serviceModel.present) {
      map['service_model'] = Variable<String>(
        $PlanPresetsTable.$converterserviceModel.toSql(serviceModel.value),
      );
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (basePrice.present) {
      map['base_price'] = Variable<int>(basePrice.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (addGst.present) {
      map['add_gst'] = Variable<bool>(addGst.value);
    }
    if (gstPercent.present) {
      map['gst_percent'] = Variable<int>(gstPercent.value);
    }
    if (planType.present) {
      map['plan_type'] = Variable<String>(
        $PlanPresetsTable.$converterplanType.toSql(planType.value),
      );
    }
    if (validityKind.present) {
      map['validity_kind'] = Variable<String>(
        $PlanPresetsTable.$convertervalidityKind.toSql(validityKind.value),
      );
    }
    if (validityValue.present) {
      map['validity_value'] = Variable<int>(validityValue.value);
    }
    if (billingCycle.present) {
      map['billing_cycle'] = Variable<String>(
        $PlanPresetsTable.$converterbillingCycle.toSql(billingCycle.value),
      );
    }
    if (dataAllowance.present) {
      map['data_allowance'] = Variable<String>(dataAllowance.value);
    }
    if (callingBenefits.present) {
      map['calling_benefits'] = Variable<String>(callingBenefits.value);
    }
    if (smsBenefits.present) {
      map['sms_benefits'] = Variable<String>(smsBenefits.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanPresetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('serviceModel: $serviceModel, ')
          ..write('providerId: $providerId, ')
          ..write('basePrice: $basePrice, ')
          ..write('currency: $currency, ')
          ..write('addGst: $addGst, ')
          ..write('gstPercent: $gstPercent, ')
          ..write('planType: $planType, ')
          ..write('validityKind: $validityKind, ')
          ..write('validityValue: $validityValue, ')
          ..write('billingCycle: $billingCycle, ')
          ..write('dataAllowance: $dataAllowance, ')
          ..write('callingBenefits: $callingBenefits, ')
          ..write('smsBenefits: $smsBenefits, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $OwnersTable owners = $OwnersTable(this);
  late final $DevicesTable devices = $DevicesTable(this);
  late final $ProvidersTable providers = $ProvidersTable(this);
  late final $ConnectionsTable connections = $ConnectionsTable(this);
  late final $SimDetailsTable simDetails = $SimDetailsTable(this);
  late final $LineDetailsTable lineDetails = $LineDetailsTable(this);
  late final $BillingPlansTable billingPlans = $BillingPlansTable(this);
  late final $RechargesTable recharges = $RechargesTable(this);
  late final $BillsTable bills = $BillsTable(this);
  late final $PaymentsTable payments = $PaymentsTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $CustomRemindersTable customReminders = $CustomRemindersTable(
    this,
  );
  late final $TimelineEventsTable timelineEvents = $TimelineEventsTable(this);
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $SmsImportsTable smsImports = $SmsImportsTable(this);
  late final $PlanPresetsTable planPresets = $PlanPresetsTable(this);
  late final Index idxConnOwner = Index(
    'idx_conn_owner',
    'CREATE INDEX idx_conn_owner ON connections (owner_id)',
  );
  late final Index idxConnPayer = Index(
    'idx_conn_payer',
    'CREATE INDEX idx_conn_payer ON connections (payer_id)',
  );
  late final Index idxConnDevice = Index(
    'idx_conn_device',
    'CREATE INDEX idx_conn_device ON connections (device_id)',
  );
  late final Index idxConnProvider = Index(
    'idx_conn_provider',
    'CREATE INDEX idx_conn_provider ON connections (provider_id)',
  );
  late final Index idxConnKind = Index(
    'idx_conn_kind',
    'CREATE INDEX idx_conn_kind ON connections (kind)',
  );
  late final Index idxRechargeConn = Index(
    'idx_recharge_conn',
    'CREATE INDEX idx_recharge_conn ON recharges (connection_id)',
  );
  late final Index idxRechargeExpiry = Index(
    'idx_recharge_expiry',
    'CREATE INDEX idx_recharge_expiry ON recharges (expiry_date)',
  );
  late final Index idxRechargeDate = Index(
    'idx_recharge_date',
    'CREATE INDEX idx_recharge_date ON recharges (recharge_date)',
  );
  late final Index idxBillConn = Index(
    'idx_bill_conn',
    'CREATE INDEX idx_bill_conn ON bills (connection_id)',
  );
  late final Index idxBillDue = Index(
    'idx_bill_due',
    'CREATE INDEX idx_bill_due ON bills (due_date)',
  );
  late final Index idxPaymentConn = Index(
    'idx_payment_conn',
    'CREATE INDEX idx_payment_conn ON payments (connection_id)',
  );
  late final Index idxPaymentBill = Index(
    'idx_payment_bill',
    'CREATE INDEX idx_payment_bill ON payments (bill_id)',
  );
  late final Index idxPaymentDate = Index(
    'idx_payment_date',
    'CREATE INDEX idx_payment_date ON payments (payment_date)',
  );
  late final Index idxReminderConn = Index(
    'idx_reminder_conn',
    'CREATE INDEX idx_reminder_conn ON reminders (connection_id)',
  );
  late final Index idxTimelineConn = Index(
    'idx_timeline_conn',
    'CREATE INDEX idx_timeline_conn ON timeline_events (connection_id)',
  );
  late final Index idxTimelineTime = Index(
    'idx_timeline_time',
    'CREATE INDEX idx_timeline_time ON timeline_events (occurred_at)',
  );
  late final Index idxAttachmentConn = Index(
    'idx_attachment_conn',
    'CREATE INDEX idx_attachment_conn ON attachments (connection_id)',
  );
  late final Index idxAttachmentTarget = Index(
    'idx_attachment_target',
    'CREATE INDEX idx_attachment_target ON attachments (target_type, target_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    owners,
    devices,
    providers,
    connections,
    simDetails,
    lineDetails,
    billingPlans,
    recharges,
    bills,
    payments,
    reminders,
    customReminders,
    timelineEvents,
    attachments,
    smsImports,
    planPresets,
    idxConnOwner,
    idxConnPayer,
    idxConnDevice,
    idxConnProvider,
    idxConnKind,
    idxRechargeConn,
    idxRechargeExpiry,
    idxRechargeDate,
    idxBillConn,
    idxBillDue,
    idxPaymentConn,
    idxPaymentBill,
    idxPaymentDate,
    idxReminderConn,
    idxTimelineConn,
    idxTimelineTime,
    idxAttachmentConn,
    idxAttachmentTarget,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'owners',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('connections', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'owners',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('connections', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'devices',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('connections', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'providers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('connections', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'connections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sim_details', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'connections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('line_details', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'connections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('billing_plans', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'owners',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recharges', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'owners',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('payments', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'connections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'connections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('custom_reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'connections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('timeline_events', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'connections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sms_imports', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recharges',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sms_imports', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'providers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('plan_presets', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$OwnersTableCreateCompanionBuilder = OwnersCompanion Function({
  required String id,
  required String name,
  required Relationship relationship,
  Value<String?> customRelationship,
  Value<String?> photoPath,
  Value<String?> contactNumber,
  Value<String?> countryIso,
  Value<String?> notes,
  Value<int?> colorValue,
  Value<bool> isPrimary,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$OwnersTableUpdateCompanionBuilder = OwnersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<Relationship> relationship,
  Value<String?> customRelationship,
  Value<String?> photoPath,
  Value<String?> contactNumber,
  Value<String?> countryIso,
  Value<String?> notes,
  Value<int?> colorValue,
  Value<bool> isPrimary,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$OwnersTableReferences
    extends BaseReferences<_$AppDatabase, $OwnersTable, Owner> {
  $$OwnersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RechargesTable, List<Recharge>>
  _rechargesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recharges,
    aliasName: 'owners__id__recharges__payer_id',
  );

  $$RechargesTableProcessedTableManager get rechargesRefs {
    final manager = $$RechargesTableTableManager(
      $_db,
      $_db.recharges,
    ).filter((f) => f.payerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_rechargesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PaymentsTable, List<Payment>> _paymentsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'owners__id__payments__payer_id',
  );

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.payerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OwnersTableFilterComposer
    extends Composer<_$AppDatabase, $OwnersTable> {
  $$OwnersTableFilterComposer({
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

  ColumnWithTypeConverterFilters<Relationship, Relationship, String>
  get relationship => $composableBuilder(
    column: $table.relationship,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get customRelationship => $composableBuilder(
    column: $table.customRelationship,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactNumber => $composableBuilder(
    column: $table.contactNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryIso => $composableBuilder(
    column: $table.countryIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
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

  Expression<bool> rechargesRefs(
    Expression<bool> Function($$RechargesTableFilterComposer f) f,
  ) {
    final $$RechargesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recharges,
      getReferencedColumn: (t) => t.payerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RechargesTableFilterComposer(
            $db: $db,
            $table: $db.recharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paymentsRefs(
    Expression<bool> Function($$PaymentsTableFilterComposer f) f,
  ) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.payerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OwnersTableOrderingComposer
    extends Composer<_$AppDatabase, $OwnersTable> {
  $$OwnersTableOrderingComposer({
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

  ColumnOrderings<String> get relationship => $composableBuilder(
    column: $table.relationship,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customRelationship => $composableBuilder(
    column: $table.customRelationship,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactNumber => $composableBuilder(
    column: $table.contactNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryIso => $composableBuilder(
    column: $table.countryIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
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

class $$OwnersTableAnnotationComposer
    extends Composer<_$AppDatabase, $OwnersTable> {
  $$OwnersTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<Relationship, String> get relationship =>
      $composableBuilder(
        column: $table.relationship,
        builder: (column) => column,
      );

  GeneratedColumn<String> get customRelationship => $composableBuilder(
    column: $table.customRelationship,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get contactNumber => $composableBuilder(
    column: $table.contactNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get countryIso => $composableBuilder(
    column: $table.countryIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> rechargesRefs<T extends Object>(
    Expression<T> Function($$RechargesTableAnnotationComposer a) f,
  ) {
    final $$RechargesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recharges,
      getReferencedColumn: (t) => t.payerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RechargesTableAnnotationComposer(
            $db: $db,
            $table: $db.recharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($$PaymentsTableAnnotationComposer a) f,
  ) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.payerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OwnersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OwnersTable,
          Owner,
          $$OwnersTableFilterComposer,
          $$OwnersTableOrderingComposer,
          $$OwnersTableAnnotationComposer,
          $$OwnersTableCreateCompanionBuilder,
          $$OwnersTableUpdateCompanionBuilder,
          (Owner, $$OwnersTableReferences),
          Owner,
          PrefetchHooks Function({bool rechargesRefs, bool paymentsRefs})
        > {
  $$OwnersTableTableManager(_$AppDatabase db, $OwnersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OwnersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OwnersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OwnersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Relationship> relationship = const Value.absent(),
                Value<String?> customRelationship = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> contactNumber = const Value.absent(),
                Value<String?> countryIso = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> colorValue = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwnersCompanion(
                id: id,
                name: name,
                relationship: relationship,
                customRelationship: customRelationship,
                photoPath: photoPath,
                contactNumber: contactNumber,
                countryIso: countryIso,
                notes: notes,
                colorValue: colorValue,
                isPrimary: isPrimary,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required Relationship relationship,
                Value<String?> customRelationship = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String?> contactNumber = const Value.absent(),
                Value<String?> countryIso = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int?> colorValue = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OwnersCompanion.insert(
                id: id,
                name: name,
                relationship: relationship,
                customRelationship: customRelationship,
                photoPath: photoPath,
                contactNumber: contactNumber,
                countryIso: countryIso,
                notes: notes,
                colorValue: colorValue,
                isPrimary: isPrimary,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OwnersTable, Owner>(table),
                  $$OwnersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({rechargesRefs = false, paymentsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (rechargesRefs) db.recharges,
                    if (paymentsRefs) db.payments,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (rechargesRefs)
                        await $_getPrefetchedDataByColumns<
                          Owner,
                          $OwnersTable,
                          Recharge,
                          $RechargesTable
                        >(
                          currentTable: table,
                          referencedTable: $$OwnersTableReferences
                              ._rechargesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OwnersTableReferences(
                                db,
                                table,
                                p0,
                              ).rechargesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'payer_id',
                          typedResults: items,
                        ),
                      if (paymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Owner,
                          $OwnersTable,
                          Payment,
                          $PaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$OwnersTableReferences
                              ._paymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OwnersTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'payer_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OwnersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OwnersTable,
      Owner,
      $$OwnersTableFilterComposer,
      $$OwnersTableOrderingComposer,
      $$OwnersTableAnnotationComposer,
      $$OwnersTableCreateCompanionBuilder,
      $$OwnersTableUpdateCompanionBuilder,
      (Owner, $$OwnersTableReferences),
      Owner,
      PrefetchHooks Function({bool rechargesRefs, bool paymentsRefs})
    >;
typedef $$DevicesTableCreateCompanionBuilder = DevicesCompanion Function({
  required String id,
  required String name,
  Value<String> manufacturer,
  Value<String?> model,
  required DevicePlatform platform,
  required DeviceType deviceType,
  Value<String?> osVersion,
  Value<String?> description,
  Value<int> simSlotCount,
  Value<String?> notes,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$DevicesTableUpdateCompanionBuilder = DevicesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> manufacturer,
  Value<String?> model,
  Value<DevicePlatform> platform,
  Value<DeviceType> deviceType,
  Value<String?> osVersion,
  Value<String?> description,
  Value<int> simSlotCount,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$DevicesTableReferences
    extends BaseReferences<_$AppDatabase, $DevicesTable, Device> {
  $$DevicesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ConnectionsTable, List<Connection>>
  _connectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.connections,
    aliasName: 'devices__id__connections__device_id',
  );

  $$ConnectionsTableProcessedTableManager get connectionsRefs {
    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.deviceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_connectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DevicesTableFilterComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableFilterComposer({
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

  ColumnFilters<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DevicePlatform, DevicePlatform, String>
  get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DeviceType, DeviceType, String>
  get deviceType => $composableBuilder(
    column: $table.deviceType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get osVersion => $composableBuilder(
    column: $table.osVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get simSlotCount => $composableBuilder(
    column: $table.simSlotCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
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

  Expression<bool> connectionsRefs(
    Expression<bool> Function($$ConnectionsTableFilterComposer f) f,
  ) {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.deviceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DevicesTableOrderingComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableOrderingComposer({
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

  ColumnOrderings<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platform => $composableBuilder(
    column: $table.platform,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceType => $composableBuilder(
    column: $table.deviceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get osVersion => $composableBuilder(
    column: $table.osVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get simSlotCount => $composableBuilder(
    column: $table.simSlotCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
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

class $$DevicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableAnnotationComposer({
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

  GeneratedColumn<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DevicePlatform, String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DeviceType, String> get deviceType =>
      $composableBuilder(
        column: $table.deviceType,
        builder: (column) => column,
      );

  GeneratedColumn<String> get osVersion =>
      $composableBuilder(column: $table.osVersion, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get simSlotCount => $composableBuilder(
    column: $table.simSlotCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> connectionsRefs<T extends Object>(
    Expression<T> Function($$ConnectionsTableAnnotationComposer a) f,
  ) {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.deviceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DevicesTable,
          Device,
          $$DevicesTableFilterComposer,
          $$DevicesTableOrderingComposer,
          $$DevicesTableAnnotationComposer,
          $$DevicesTableCreateCompanionBuilder,
          $$DevicesTableUpdateCompanionBuilder,
          (Device, $$DevicesTableReferences),
          Device,
          PrefetchHooks Function({bool connectionsRefs})
        > {
  $$DevicesTableTableManager(_$AppDatabase db, $DevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> manufacturer = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<DevicePlatform> platform = const Value.absent(),
                Value<DeviceType> deviceType = const Value.absent(),
                Value<String?> osVersion = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> simSlotCount = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion(
                id: id,
                name: name,
                manufacturer: manufacturer,
                model: model,
                platform: platform,
                deviceType: deviceType,
                osVersion: osVersion,
                description: description,
                simSlotCount: simSlotCount,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> manufacturer = const Value.absent(),
                Value<String?> model = const Value.absent(),
                required DevicePlatform platform,
                required DeviceType deviceType,
                Value<String?> osVersion = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> simSlotCount = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion.insert(
                id: id,
                name: name,
                manufacturer: manufacturer,
                model: model,
                platform: platform,
                deviceType: deviceType,
                osVersion: osVersion,
                description: description,
                simSlotCount: simSlotCount,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DevicesTable, Device>(table),
                  $$DevicesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({connectionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (connectionsRefs) db.connections],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (connectionsRefs)
                    await $_getPrefetchedDataByColumns<
                      Device,
                      $DevicesTable,
                      Connection,
                      $ConnectionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$DevicesTableReferences
                          ._connectionsRefsTable(db),
                      managerFromTypedResult: (p0) => $$DevicesTableReferences(
                        db,
                        table,
                        p0,
                      ).connectionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'device_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DevicesTable,
      Device,
      $$DevicesTableFilterComposer,
      $$DevicesTableOrderingComposer,
      $$DevicesTableAnnotationComposer,
      $$DevicesTableCreateCompanionBuilder,
      $$DevicesTableUpdateCompanionBuilder,
      (Device, $$DevicesTableReferences),
      Device,
      PrefetchHooks Function({bool connectionsRefs})
    >;
typedef $$ProvidersTableCreateCompanionBuilder = ProvidersCompanion Function({
  required String id,
  required String name,
  required String countryIso,
  Value<String?> logoAsset,
  Value<int?> brandColor,
  Value<String> serviceKinds,
  Value<String?> customLogoPath,
  Value<bool> isArchived,
  Value<bool> isCustom,
  Value<int> rowid,
});
typedef $$ProvidersTableUpdateCompanionBuilder = ProvidersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> countryIso,
  Value<String?> logoAsset,
  Value<int?> brandColor,
  Value<String> serviceKinds,
  Value<String?> customLogoPath,
  Value<bool> isArchived,
  Value<bool> isCustom,
  Value<int> rowid,
});

final class $$ProvidersTableReferences
    extends BaseReferences<_$AppDatabase, $ProvidersTable, TelecomProvider> {
  $$ProvidersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ConnectionsTable, List<Connection>>
  _connectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.connections,
    aliasName: 'providers__id__connections__provider_id',
  );

  $$ConnectionsTableProcessedTableManager get connectionsRefs {
    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.providerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_connectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlanPresetsTable, List<PlanPreset>>
  _planPresetsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planPresets,
    aliasName: 'providers__id__plan_presets__provider_id',
  );

  $$PlanPresetsTableProcessedTableManager get planPresetsRefs {
    final manager = $$PlanPresetsTableTableManager(
      $_db,
      $_db.planPresets,
    ).filter((f) => f.providerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planPresetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProvidersTableFilterComposer
    extends Composer<_$AppDatabase, $ProvidersTable> {
  $$ProvidersTableFilterComposer({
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

  ColumnFilters<String> get countryIso => $composableBuilder(
    column: $table.countryIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logoAsset => $composableBuilder(
    column: $table.logoAsset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get brandColor => $composableBuilder(
    column: $table.brandColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serviceKinds => $composableBuilder(
    column: $table.serviceKinds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customLogoPath => $composableBuilder(
    column: $table.customLogoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> connectionsRefs(
    Expression<bool> Function($$ConnectionsTableFilterComposer f) f,
  ) {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planPresetsRefs(
    Expression<bool> Function($$PlanPresetsTableFilterComposer f) f,
  ) {
    final $$PlanPresetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planPresets,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanPresetsTableFilterComposer(
            $db: $db,
            $table: $db.planPresets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProvidersTableOrderingComposer
    extends Composer<_$AppDatabase, $ProvidersTable> {
  $$ProvidersTableOrderingComposer({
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

  ColumnOrderings<String> get countryIso => $composableBuilder(
    column: $table.countryIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logoAsset => $composableBuilder(
    column: $table.logoAsset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get brandColor => $composableBuilder(
    column: $table.brandColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serviceKinds => $composableBuilder(
    column: $table.serviceKinds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customLogoPath => $composableBuilder(
    column: $table.customLogoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProvidersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProvidersTable> {
  $$ProvidersTableAnnotationComposer({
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

  GeneratedColumn<String> get countryIso => $composableBuilder(
    column: $table.countryIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get logoAsset =>
      $composableBuilder(column: $table.logoAsset, builder: (column) => column);

  GeneratedColumn<int> get brandColor => $composableBuilder(
    column: $table.brandColor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serviceKinds => $composableBuilder(
    column: $table.serviceKinds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customLogoPath => $composableBuilder(
    column: $table.customLogoPath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  Expression<T> connectionsRefs<T extends Object>(
    Expression<T> Function($$ConnectionsTableAnnotationComposer a) f,
  ) {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planPresetsRefs<T extends Object>(
    Expression<T> Function($$PlanPresetsTableAnnotationComposer a) f,
  ) {
    final $$PlanPresetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planPresets,
      getReferencedColumn: (t) => t.providerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanPresetsTableAnnotationComposer(
            $db: $db,
            $table: $db.planPresets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProvidersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProvidersTable,
          TelecomProvider,
          $$ProvidersTableFilterComposer,
          $$ProvidersTableOrderingComposer,
          $$ProvidersTableAnnotationComposer,
          $$ProvidersTableCreateCompanionBuilder,
          $$ProvidersTableUpdateCompanionBuilder,
          (TelecomProvider, $$ProvidersTableReferences),
          TelecomProvider,
          PrefetchHooks Function({bool connectionsRefs, bool planPresetsRefs})
        > {
  $$ProvidersTableTableManager(_$AppDatabase db, $ProvidersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProvidersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProvidersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProvidersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> countryIso = const Value.absent(),
                Value<String?> logoAsset = const Value.absent(),
                Value<int?> brandColor = const Value.absent(),
                Value<String> serviceKinds = const Value.absent(),
                Value<String?> customLogoPath = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProvidersCompanion(
                id: id,
                name: name,
                countryIso: countryIso,
                logoAsset: logoAsset,
                brandColor: brandColor,
                serviceKinds: serviceKinds,
                customLogoPath: customLogoPath,
                isArchived: isArchived,
                isCustom: isCustom,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String countryIso,
                Value<String?> logoAsset = const Value.absent(),
                Value<int?> brandColor = const Value.absent(),
                Value<String> serviceKinds = const Value.absent(),
                Value<String?> customLogoPath = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProvidersCompanion.insert(
                id: id,
                name: name,
                countryIso: countryIso,
                logoAsset: logoAsset,
                brandColor: brandColor,
                serviceKinds: serviceKinds,
                customLogoPath: customLogoPath,
                isArchived: isArchived,
                isCustom: isCustom,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProvidersTable, TelecomProvider>(table),
                  $$ProvidersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({connectionsRefs = false, planPresetsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (connectionsRefs) db.connections,
                    if (planPresetsRefs) db.planPresets,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (connectionsRefs)
                        await $_getPrefetchedDataByColumns<
                          TelecomProvider,
                          $ProvidersTable,
                          Connection,
                          $ConnectionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProvidersTableReferences
                              ._connectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProvidersTableReferences(
                                db,
                                table,
                                p0,
                              ).connectionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'provider_id',
                          typedResults: items,
                        ),
                      if (planPresetsRefs)
                        await $_getPrefetchedDataByColumns<
                          TelecomProvider,
                          $ProvidersTable,
                          PlanPreset,
                          $PlanPresetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProvidersTableReferences
                              ._planPresetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProvidersTableReferences(
                                db,
                                table,
                                p0,
                              ).planPresetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'provider_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProvidersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProvidersTable,
      TelecomProvider,
      $$ProvidersTableFilterComposer,
      $$ProvidersTableOrderingComposer,
      $$ProvidersTableAnnotationComposer,
      $$ProvidersTableCreateCompanionBuilder,
      $$ProvidersTableUpdateCompanionBuilder,
      (TelecomProvider, $$ProvidersTableReferences),
      TelecomProvider,
      PrefetchHooks Function({bool connectionsRefs, bool planPresetsRefs})
    >;
typedef $$ConnectionsTableCreateCompanionBuilder =
    ConnectionsCompanion Function({
      required String id,
      required ConnectionKind kind,
      required ServiceModel serviceModel,
      Value<String?> label,
      Value<String?> ownerId,
      Value<String?> payerId,
      Value<String?> deviceId,
      Value<String?> providerId,
      required String countryIso,
      Value<ServiceStatus> serviceStatus,
      Value<String?> description,
      Value<ConnectionCategory> category,
      Value<bool> isImportant,
      Value<bool> isFavourite,
      Value<int?> colorValue,
      Value<String?> notes,
      Value<String?> portabilityNotes,
      Value<bool> excludeFromExpenses,
      Value<bool> isArchived,
      Value<DateTime?> archivedAt,
      Value<bool> remindersEnabled,
      Value<int> repeatAfterDays,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ConnectionsTableUpdateCompanionBuilder =
    ConnectionsCompanion Function({
      Value<String> id,
      Value<ConnectionKind> kind,
      Value<ServiceModel> serviceModel,
      Value<String?> label,
      Value<String?> ownerId,
      Value<String?> payerId,
      Value<String?> deviceId,
      Value<String?> providerId,
      Value<String> countryIso,
      Value<ServiceStatus> serviceStatus,
      Value<String?> description,
      Value<ConnectionCategory> category,
      Value<bool> isImportant,
      Value<bool> isFavourite,
      Value<int?> colorValue,
      Value<String?> notes,
      Value<String?> portabilityNotes,
      Value<bool> excludeFromExpenses,
      Value<bool> isArchived,
      Value<DateTime?> archivedAt,
      Value<bool> remindersEnabled,
      Value<int> repeatAfterDays,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ConnectionsTableReferences
    extends BaseReferences<_$AppDatabase, $ConnectionsTable, Connection> {
  $$ConnectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OwnersTable _ownerIdTable(_$AppDatabase db) =>
      db.owners.createAlias('connections__owner_id__owners__id');

  $$OwnersTableProcessedTableManager? get ownerId {
    final $_column = $_itemColumn<String>('owner_id');
    if ($_column == null) return null;
    final manager = $$OwnersTableTableManager(
      $_db,
      $_db.owners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $OwnersTable _payerIdTable(_$AppDatabase db) =>
      db.owners.createAlias('connections__payer_id__owners__id');

  $$OwnersTableProcessedTableManager? get payerId {
    final $_column = $_itemColumn<String>('payer_id');
    if ($_column == null) return null;
    final manager = $$OwnersTableTableManager(
      $_db,
      $_db.owners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_payerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DevicesTable _deviceIdTable(_$AppDatabase db) =>
      db.devices.createAlias('connections__device_id__devices__id');

  $$DevicesTableProcessedTableManager? get deviceId {
    final $_column = $_itemColumn<String>('device_id');
    if ($_column == null) return null;
    final manager = $$DevicesTableTableManager(
      $_db,
      $_db.devices,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deviceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProvidersTable _providerIdTable(_$AppDatabase db) =>
      db.providers.createAlias('connections__provider_id__providers__id');

  $$ProvidersTableProcessedTableManager? get providerId {
    final $_column = $_itemColumn<String>('provider_id');
    if ($_column == null) return null;
    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_providerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SimDetailsTable, List<SimDetail>>
  _simDetailsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.simDetails,
    aliasName: 'connections__id__sim_details__connection_id',
  );

  $$SimDetailsTableProcessedTableManager get simDetailsRefs {
    final manager = $$SimDetailsTableTableManager(
      $_db,
      $_db.simDetails,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_simDetailsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LineDetailsTable, List<LineDetail>>
  _lineDetailsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lineDetails,
    aliasName: 'connections__id__line_details__connection_id',
  );

  $$LineDetailsTableProcessedTableManager get lineDetailsRefs {
    final manager = $$LineDetailsTableTableManager(
      $_db,
      $_db.lineDetails,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lineDetailsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BillingPlansTable, List<BillingPlan>>
  _billingPlansRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.billingPlans,
    aliasName: 'connections__id__billing_plans__connection_id',
  );

  $$BillingPlansTableProcessedTableManager get billingPlansRefs {
    final manager = $$BillingPlansTableTableManager(
      $_db,
      $_db.billingPlans,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_billingPlansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RechargesTable, List<Recharge>>
  _rechargesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recharges,
    aliasName: 'connections__id__recharges__connection_id',
  );

  $$RechargesTableProcessedTableManager get rechargesRefs {
    final manager = $$RechargesTableTableManager(
      $_db,
      $_db.recharges,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_rechargesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BillsTable, List<Bill>> _billsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bills,
    aliasName: 'connections__id__bills__connection_id',
  );

  $$BillsTableProcessedTableManager get billsRefs {
    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_billsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PaymentsTable, List<Payment>> _paymentsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'connections__id__payments__connection_id',
  );

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<Reminder>>
  _remindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'connections__id__reminders__connection_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CustomRemindersTable, List<CustomReminder>>
  _customRemindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.customReminders,
    aliasName: 'connections__id__custom_reminders__connection_id',
  );

  $$CustomRemindersTableProcessedTableManager get customRemindersRefs {
    final manager = $$CustomRemindersTableTableManager(
      $_db,
      $_db.customReminders,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _customRemindersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TimelineEventsTable, List<TimelineEvent>>
  _timelineEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.timelineEvents,
    aliasName: 'connections__id__timeline_events__connection_id',
  );

  $$TimelineEventsTableProcessedTableManager get timelineEventsRefs {
    final manager = $$TimelineEventsTableTableManager(
      $_db,
      $_db.timelineEvents,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_timelineEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'connections__id__attachments__connection_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.connectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SmsImportsTable, List<SmsImport>>
  _smsImportsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.smsImports,
    aliasName: 'connections__id__sms_imports__matched_connection_id',
  );

  $$SmsImportsTableProcessedTableManager get smsImportsRefs {
    final manager = $$SmsImportsTableTableManager($_db, $_db.smsImports).filter(
      (f) => f.matchedConnectionId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_smsImportsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ConnectionsTableFilterComposer
    extends Composer<_$AppDatabase, $ConnectionsTable> {
  $$ConnectionsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ConnectionKind, ConnectionKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ServiceModel, ServiceModel, String>
  get serviceModel => $composableBuilder(
    column: $table.serviceModel,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryIso => $composableBuilder(
    column: $table.countryIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ServiceStatus, ServiceStatus, String>
  get serviceStatus => $composableBuilder(
    column: $table.serviceStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ConnectionCategory, ConnectionCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isImportant => $composableBuilder(
    column: $table.isImportant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavourite => $composableBuilder(
    column: $table.isFavourite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get portabilityNotes => $composableBuilder(
    column: $table.portabilityNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get excludeFromExpenses => $composableBuilder(
    column: $table.excludeFromExpenses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatAfterDays => $composableBuilder(
    column: $table.repeatAfterDays,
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

  $$OwnersTableFilterComposer get ownerId {
    final $$OwnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableFilterComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnersTableFilterComposer get payerId {
    final $$OwnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableFilterComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DevicesTableFilterComposer get deviceId {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deviceId,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableFilterComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableFilterComposer get providerId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> simDetailsRefs(
    Expression<bool> Function($$SimDetailsTableFilterComposer f) f,
  ) {
    final $$SimDetailsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.simDetails,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SimDetailsTableFilterComposer(
            $db: $db,
            $table: $db.simDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lineDetailsRefs(
    Expression<bool> Function($$LineDetailsTableFilterComposer f) f,
  ) {
    final $$LineDetailsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineDetails,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineDetailsTableFilterComposer(
            $db: $db,
            $table: $db.lineDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> billingPlansRefs(
    Expression<bool> Function($$BillingPlansTableFilterComposer f) f,
  ) {
    final $$BillingPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billingPlans,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillingPlansTableFilterComposer(
            $db: $db,
            $table: $db.billingPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> rechargesRefs(
    Expression<bool> Function($$RechargesTableFilterComposer f) f,
  ) {
    final $$RechargesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recharges,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RechargesTableFilterComposer(
            $db: $db,
            $table: $db.recharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> billsRefs(
    Expression<bool> Function($$BillsTableFilterComposer f) f,
  ) {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paymentsRefs(
    Expression<bool> Function($$PaymentsTableFilterComposer f) f,
  ) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> customRemindersRefs(
    Expression<bool> Function($$CustomRemindersTableFilterComposer f) f,
  ) {
    final $$CustomRemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customReminders,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomRemindersTableFilterComposer(
            $db: $db,
            $table: $db.customReminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> timelineEventsRefs(
    Expression<bool> Function($$TimelineEventsTableFilterComposer f) f,
  ) {
    final $$TimelineEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timelineEvents,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimelineEventsTableFilterComposer(
            $db: $db,
            $table: $db.timelineEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> smsImportsRefs(
    Expression<bool> Function($$SmsImportsTableFilterComposer f) f,
  ) {
    final $$SmsImportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.smsImports,
      getReferencedColumn: (t) => t.matchedConnectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SmsImportsTableFilterComposer(
            $db: $db,
            $table: $db.smsImports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConnectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConnectionsTable> {
  $$ConnectionsTableOrderingComposer({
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

  ColumnOrderings<String> get serviceModel => $composableBuilder(
    column: $table.serviceModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryIso => $composableBuilder(
    column: $table.countryIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serviceStatus => $composableBuilder(
    column: $table.serviceStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isImportant => $composableBuilder(
    column: $table.isImportant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavourite => $composableBuilder(
    column: $table.isFavourite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get portabilityNotes => $composableBuilder(
    column: $table.portabilityNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get excludeFromExpenses => $composableBuilder(
    column: $table.excludeFromExpenses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatAfterDays => $composableBuilder(
    column: $table.repeatAfterDays,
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

  $$OwnersTableOrderingComposer get ownerId {
    final $$OwnersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableOrderingComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnersTableOrderingComposer get payerId {
    final $$OwnersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableOrderingComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DevicesTableOrderingComposer get deviceId {
    final $$DevicesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deviceId,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableOrderingComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableOrderingComposer get providerId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConnectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConnectionsTable> {
  $$ConnectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ConnectionKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ServiceModel, String> get serviceModel =>
      $composableBuilder(
        column: $table.serviceModel,
        builder: (column) => column,
      );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get countryIso => $composableBuilder(
    column: $table.countryIso,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ServiceStatus, String> get serviceStatus =>
      $composableBuilder(
        column: $table.serviceStatus,
        builder: (column) => column,
      );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ConnectionCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get isImportant => $composableBuilder(
    column: $table.isImportant,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavourite => $composableBuilder(
    column: $table.isFavourite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get portabilityNotes => $composableBuilder(
    column: $table.portabilityNotes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get excludeFromExpenses => $composableBuilder(
    column: $table.excludeFromExpenses,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatAfterDays => $composableBuilder(
    column: $table.repeatAfterDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$OwnersTableAnnotationComposer get ownerId {
    final $$OwnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableAnnotationComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnersTableAnnotationComposer get payerId {
    final $$OwnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableAnnotationComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DevicesTableAnnotationComposer get deviceId {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deviceId,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableAnnotationComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProvidersTableAnnotationComposer get providerId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> simDetailsRefs<T extends Object>(
    Expression<T> Function($$SimDetailsTableAnnotationComposer a) f,
  ) {
    final $$SimDetailsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.simDetails,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SimDetailsTableAnnotationComposer(
            $db: $db,
            $table: $db.simDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lineDetailsRefs<T extends Object>(
    Expression<T> Function($$LineDetailsTableAnnotationComposer a) f,
  ) {
    final $$LineDetailsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lineDetails,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LineDetailsTableAnnotationComposer(
            $db: $db,
            $table: $db.lineDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> billingPlansRefs<T extends Object>(
    Expression<T> Function($$BillingPlansTableAnnotationComposer a) f,
  ) {
    final $$BillingPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billingPlans,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillingPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.billingPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> rechargesRefs<T extends Object>(
    Expression<T> Function($$RechargesTableAnnotationComposer a) f,
  ) {
    final $$RechargesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recharges,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RechargesTableAnnotationComposer(
            $db: $db,
            $table: $db.recharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> billsRefs<T extends Object>(
    Expression<T> Function($$BillsTableAnnotationComposer a) f,
  ) {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($$PaymentsTableAnnotationComposer a) f,
  ) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> customRemindersRefs<T extends Object>(
    Expression<T> Function($$CustomRemindersTableAnnotationComposer a) f,
  ) {
    final $$CustomRemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customReminders,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomRemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.customReminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> timelineEventsRefs<T extends Object>(
    Expression<T> Function($$TimelineEventsTableAnnotationComposer a) f,
  ) {
    final $$TimelineEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timelineEvents,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimelineEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.timelineEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.connectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> smsImportsRefs<T extends Object>(
    Expression<T> Function($$SmsImportsTableAnnotationComposer a) f,
  ) {
    final $$SmsImportsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.smsImports,
      getReferencedColumn: (t) => t.matchedConnectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SmsImportsTableAnnotationComposer(
            $db: $db,
            $table: $db.smsImports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConnectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConnectionsTable,
          Connection,
          $$ConnectionsTableFilterComposer,
          $$ConnectionsTableOrderingComposer,
          $$ConnectionsTableAnnotationComposer,
          $$ConnectionsTableCreateCompanionBuilder,
          $$ConnectionsTableUpdateCompanionBuilder,
          (Connection, $$ConnectionsTableReferences),
          Connection,
          PrefetchHooks Function({
            bool ownerId,
            bool payerId,
            bool deviceId,
            bool providerId,
            bool simDetailsRefs,
            bool lineDetailsRefs,
            bool billingPlansRefs,
            bool rechargesRefs,
            bool billsRefs,
            bool paymentsRefs,
            bool remindersRefs,
            bool customRemindersRefs,
            bool timelineEventsRefs,
            bool attachmentsRefs,
            bool smsImportsRefs,
          })
        > {
  $$ConnectionsTableTableManager(_$AppDatabase db, $ConnectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConnectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConnectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConnectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<ConnectionKind> kind = const Value.absent(),
                Value<ServiceModel> serviceModel = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String?> payerId = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> providerId = const Value.absent(),
                Value<String> countryIso = const Value.absent(),
                Value<ServiceStatus> serviceStatus = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<ConnectionCategory> category = const Value.absent(),
                Value<bool> isImportant = const Value.absent(),
                Value<bool> isFavourite = const Value.absent(),
                Value<int?> colorValue = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> portabilityNotes = const Value.absent(),
                Value<bool> excludeFromExpenses = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                Value<int> repeatAfterDays = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConnectionsCompanion(
                id: id,
                kind: kind,
                serviceModel: serviceModel,
                label: label,
                ownerId: ownerId,
                payerId: payerId,
                deviceId: deviceId,
                providerId: providerId,
                countryIso: countryIso,
                serviceStatus: serviceStatus,
                description: description,
                category: category,
                isImportant: isImportant,
                isFavourite: isFavourite,
                colorValue: colorValue,
                notes: notes,
                portabilityNotes: portabilityNotes,
                excludeFromExpenses: excludeFromExpenses,
                isArchived: isArchived,
                archivedAt: archivedAt,
                remindersEnabled: remindersEnabled,
                repeatAfterDays: repeatAfterDays,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required ConnectionKind kind,
                required ServiceModel serviceModel,
                Value<String?> label = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<String?> payerId = const Value.absent(),
                Value<String?> deviceId = const Value.absent(),
                Value<String?> providerId = const Value.absent(),
                required String countryIso,
                Value<ServiceStatus> serviceStatus = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<ConnectionCategory> category = const Value.absent(),
                Value<bool> isImportant = const Value.absent(),
                Value<bool> isFavourite = const Value.absent(),
                Value<int?> colorValue = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> portabilityNotes = const Value.absent(),
                Value<bool> excludeFromExpenses = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                Value<int> repeatAfterDays = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ConnectionsCompanion.insert(
                id: id,
                kind: kind,
                serviceModel: serviceModel,
                label: label,
                ownerId: ownerId,
                payerId: payerId,
                deviceId: deviceId,
                providerId: providerId,
                countryIso: countryIso,
                serviceStatus: serviceStatus,
                description: description,
                category: category,
                isImportant: isImportant,
                isFavourite: isFavourite,
                colorValue: colorValue,
                notes: notes,
                portabilityNotes: portabilityNotes,
                excludeFromExpenses: excludeFromExpenses,
                isArchived: isArchived,
                archivedAt: archivedAt,
                remindersEnabled: remindersEnabled,
                repeatAfterDays: repeatAfterDays,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConnectionsTable, Connection>(table),
                  $$ConnectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                ownerId = false,
                payerId = false,
                deviceId = false,
                providerId = false,
                simDetailsRefs = false,
                lineDetailsRefs = false,
                billingPlansRefs = false,
                rechargesRefs = false,
                billsRefs = false,
                paymentsRefs = false,
                remindersRefs = false,
                customRemindersRefs = false,
                timelineEventsRefs = false,
                attachmentsRefs = false,
                smsImportsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (simDetailsRefs) db.simDetails,
                    if (lineDetailsRefs) db.lineDetails,
                    if (billingPlansRefs) db.billingPlans,
                    if (rechargesRefs) db.recharges,
                    if (billsRefs) db.bills,
                    if (paymentsRefs) db.payments,
                    if (remindersRefs) db.reminders,
                    if (customRemindersRefs) db.customReminders,
                    if (timelineEventsRefs) db.timelineEvents,
                    if (attachmentsRefs) db.attachments,
                    if (smsImportsRefs) db.smsImports,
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
                        if (ownerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.ownerId,
                            referencedTable: $$ConnectionsTableReferences
                                ._ownerIdTable(db),
                            referencedColumn: $$ConnectionsTableReferences
                                ._ownerIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (payerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.payerId,
                            referencedTable: $$ConnectionsTableReferences
                                ._payerIdTable(db),
                            referencedColumn: $$ConnectionsTableReferences
                                ._payerIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (deviceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.deviceId,
                            referencedTable: $$ConnectionsTableReferences
                                ._deviceIdTable(db),
                            referencedColumn: $$ConnectionsTableReferences
                                ._deviceIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (providerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.providerId,
                            referencedTable: $$ConnectionsTableReferences
                                ._providerIdTable(db),
                            referencedColumn: $$ConnectionsTableReferences
                                ._providerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (simDetailsRefs)
                        await $_getPrefetchedDataByColumns<
                          Connection,
                          $ConnectionsTable,
                          SimDetail,
                          $SimDetailsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._simDetailsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).simDetailsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                      if (lineDetailsRefs)
                        await $_getPrefetchedDataByColumns<
                          Connection,
                          $ConnectionsTable,
                          LineDetail,
                          $LineDetailsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._lineDetailsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).lineDetailsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                      if (billingPlansRefs)
                        await $_getPrefetchedDataByColumns<
                          Connection,
                          $ConnectionsTable,
                          BillingPlan,
                          $BillingPlansTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._billingPlansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).billingPlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                      if (rechargesRefs)
                        await $_getPrefetchedDataByColumns<
                          Connection,
                          $ConnectionsTable,
                          Recharge,
                          $RechargesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._rechargesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).rechargesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                      if (billsRefs)
                        await $_getPrefetchedDataByColumns<
                          Connection,
                          $ConnectionsTable,
                          Bill,
                          $BillsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._billsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).billsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                      if (paymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Connection,
                          $ConnectionsTable,
                          Payment,
                          $PaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._paymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                      if (remindersRefs)
                        await $_getPrefetchedDataByColumns<
                          Connection,
                          $ConnectionsTable,
                          Reminder,
                          $RemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).remindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                      if (customRemindersRefs)
                        await $_getPrefetchedDataByColumns<
                          Connection,
                          $ConnectionsTable,
                          CustomReminder,
                          $CustomRemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._customRemindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).customRemindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                      if (timelineEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Connection,
                          $ConnectionsTable,
                          TimelineEvent,
                          $TimelineEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._timelineEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).timelineEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Connection,
                          $ConnectionsTable,
                          Attachment,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'connection_id',
                          typedResults: items,
                        ),
                      if (smsImportsRefs)
                        await $_getPrefetchedDataByColumns<
                          Connection,
                          $ConnectionsTable,
                          SmsImport,
                          $SmsImportsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ConnectionsTableReferences
                              ._smsImportsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ConnectionsTableReferences(
                                db,
                                table,
                                p0,
                              ).smsImportsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'matched_connection_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ConnectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConnectionsTable,
      Connection,
      $$ConnectionsTableFilterComposer,
      $$ConnectionsTableOrderingComposer,
      $$ConnectionsTableAnnotationComposer,
      $$ConnectionsTableCreateCompanionBuilder,
      $$ConnectionsTableUpdateCompanionBuilder,
      (Connection, $$ConnectionsTableReferences),
      Connection,
      PrefetchHooks Function({
        bool ownerId,
        bool payerId,
        bool deviceId,
        bool providerId,
        bool simDetailsRefs,
        bool lineDetailsRefs,
        bool billingPlansRefs,
        bool rechargesRefs,
        bool billsRefs,
        bool paymentsRefs,
        bool remindersRefs,
        bool customRemindersRefs,
        bool timelineEventsRefs,
        bool attachmentsRefs,
        bool smsImportsRefs,
      })
    >;
typedef $$SimDetailsTableCreateCompanionBuilder = SimDetailsCompanion Function({
  required String connectionId,
  required String phoneNumber,
  required String callingCode,
  Value<SimSlot> simSlot,
  Value<SimForm> simForm,
  Value<SimUsage> usage,
  Value<String?> iccidSuffix,
  Value<LocalDate?> registrationDate,
  Value<bool> isVerified,
  Value<int> rowid,
});
typedef $$SimDetailsTableUpdateCompanionBuilder = SimDetailsCompanion Function({
  Value<String> connectionId,
  Value<String> phoneNumber,
  Value<String> callingCode,
  Value<SimSlot> simSlot,
  Value<SimForm> simForm,
  Value<SimUsage> usage,
  Value<String?> iccidSuffix,
  Value<LocalDate?> registrationDate,
  Value<bool> isVerified,
  Value<int> rowid,
});

final class $$SimDetailsTableReferences
    extends BaseReferences<_$AppDatabase, $SimDetailsTable, SimDetail> {
  $$SimDetailsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) =>
      db.connections.createAlias('sim_details__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager get connectionId {
    final $_column = $_itemColumn<String>('connection_id')!;

    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SimDetailsTableFilterComposer
    extends Composer<_$AppDatabase, $SimDetailsTable> {
  $$SimDetailsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get callingCode => $composableBuilder(
    column: $table.callingCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SimSlot, SimSlot, String> get simSlot =>
      $composableBuilder(
        column: $table.simSlot,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<SimForm, SimForm, String> get simForm =>
      $composableBuilder(
        column: $table.simForm,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<SimUsage, SimUsage, String> get usage =>
      $composableBuilder(
        column: $table.usage,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get iccidSuffix => $composableBuilder(
    column: $table.iccidSuffix,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get registrationDate => $composableBuilder(
    column: $table.registrationDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isVerified => $composableBuilder(
    column: $table.isVerified,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SimDetailsTableOrderingComposer
    extends Composer<_$AppDatabase, $SimDetailsTable> {
  $$SimDetailsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get callingCode => $composableBuilder(
    column: $table.callingCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get simSlot => $composableBuilder(
    column: $table.simSlot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get simForm => $composableBuilder(
    column: $table.simForm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usage => $composableBuilder(
    column: $table.usage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iccidSuffix => $composableBuilder(
    column: $table.iccidSuffix,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registrationDate => $composableBuilder(
    column: $table.registrationDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVerified => $composableBuilder(
    column: $table.isVerified,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SimDetailsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SimDetailsTable> {
  $$SimDetailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get callingCode => $composableBuilder(
    column: $table.callingCode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SimSlot, String> get simSlot =>
      $composableBuilder(column: $table.simSlot, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SimForm, String> get simForm =>
      $composableBuilder(column: $table.simForm, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SimUsage, String> get usage =>
      $composableBuilder(column: $table.usage, builder: (column) => column);

  GeneratedColumn<String> get iccidSuffix => $composableBuilder(
    column: $table.iccidSuffix,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get registrationDate =>
      $composableBuilder(
        column: $table.registrationDate,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get isVerified => $composableBuilder(
    column: $table.isVerified,
    builder: (column) => column,
  );

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SimDetailsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SimDetailsTable,
          SimDetail,
          $$SimDetailsTableFilterComposer,
          $$SimDetailsTableOrderingComposer,
          $$SimDetailsTableAnnotationComposer,
          $$SimDetailsTableCreateCompanionBuilder,
          $$SimDetailsTableUpdateCompanionBuilder,
          (SimDetail, $$SimDetailsTableReferences),
          SimDetail,
          PrefetchHooks Function({bool connectionId})
        > {
  $$SimDetailsTableTableManager(_$AppDatabase db, $SimDetailsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SimDetailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SimDetailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SimDetailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> connectionId = const Value.absent(),
                Value<String> phoneNumber = const Value.absent(),
                Value<String> callingCode = const Value.absent(),
                Value<SimSlot> simSlot = const Value.absent(),
                Value<SimForm> simForm = const Value.absent(),
                Value<SimUsage> usage = const Value.absent(),
                Value<String?> iccidSuffix = const Value.absent(),
                Value<LocalDate?> registrationDate = const Value.absent(),
                Value<bool> isVerified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SimDetailsCompanion(
                connectionId: connectionId,
                phoneNumber: phoneNumber,
                callingCode: callingCode,
                simSlot: simSlot,
                simForm: simForm,
                usage: usage,
                iccidSuffix: iccidSuffix,
                registrationDate: registrationDate,
                isVerified: isVerified,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String connectionId,
                required String phoneNumber,
                required String callingCode,
                Value<SimSlot> simSlot = const Value.absent(),
                Value<SimForm> simForm = const Value.absent(),
                Value<SimUsage> usage = const Value.absent(),
                Value<String?> iccidSuffix = const Value.absent(),
                Value<LocalDate?> registrationDate = const Value.absent(),
                Value<bool> isVerified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SimDetailsCompanion.insert(
                connectionId: connectionId,
                phoneNumber: phoneNumber,
                callingCode: callingCode,
                simSlot: simSlot,
                simForm: simForm,
                usage: usage,
                iccidSuffix: iccidSuffix,
                registrationDate: registrationDate,
                isVerified: isVerified,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SimDetailsTable, SimDetail>(table),
                  $$SimDetailsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({connectionId = false}) {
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
                    if (connectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.connectionId,
                        referencedTable: $$SimDetailsTableReferences
                            ._connectionIdTable(db),
                        referencedColumn: $$SimDetailsTableReferences
                            ._connectionIdTable(db)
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

typedef $$SimDetailsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SimDetailsTable,
      SimDetail,
      $$SimDetailsTableFilterComposer,
      $$SimDetailsTableOrderingComposer,
      $$SimDetailsTableAnnotationComposer,
      $$SimDetailsTableCreateCompanionBuilder,
      $$SimDetailsTableUpdateCompanionBuilder,
      (SimDetail, $$SimDetailsTableReferences),
      SimDetail,
      PrefetchHooks Function({bool connectionId})
    >;
typedef $$LineDetailsTableCreateCompanionBuilder =
    LineDetailsCompanion Function({
      required String connectionId,
      Value<LineTechnology> technology,
      Value<String?> accountNumber,
      Value<String?> registeredMobile,
      Value<String?> serviceAddress,
      Value<String?> planName,
      Value<String?> downloadSpeed,
      Value<String?> uploadSpeed,
      Value<String?> dataAllowance,
      Value<bool> unlimitedData,
      Value<String?> routerDetails,
      Value<LocalDate?> installationDate,
      Value<int> rowid,
    });
typedef $$LineDetailsTableUpdateCompanionBuilder =
    LineDetailsCompanion Function({
      Value<String> connectionId,
      Value<LineTechnology> technology,
      Value<String?> accountNumber,
      Value<String?> registeredMobile,
      Value<String?> serviceAddress,
      Value<String?> planName,
      Value<String?> downloadSpeed,
      Value<String?> uploadSpeed,
      Value<String?> dataAllowance,
      Value<bool> unlimitedData,
      Value<String?> routerDetails,
      Value<LocalDate?> installationDate,
      Value<int> rowid,
    });

final class $$LineDetailsTableReferences
    extends BaseReferences<_$AppDatabase, $LineDetailsTable, LineDetail> {
  $$LineDetailsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) => db
      .connections
      .createAlias('line_details__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager get connectionId {
    final $_column = $_itemColumn<String>('connection_id')!;

    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LineDetailsTableFilterComposer
    extends Composer<_$AppDatabase, $LineDetailsTable> {
  $$LineDetailsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<LineTechnology, LineTechnology, String>
  get technology => $composableBuilder(
    column: $table.technology,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registeredMobile => $composableBuilder(
    column: $table.registeredMobile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serviceAddress => $composableBuilder(
    column: $table.serviceAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planName => $composableBuilder(
    column: $table.planName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get downloadSpeed => $composableBuilder(
    column: $table.downloadSpeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadSpeed => $composableBuilder(
    column: $table.uploadSpeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataAllowance => $composableBuilder(
    column: $table.dataAllowance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get unlimitedData => $composableBuilder(
    column: $table.unlimitedData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routerDetails => $composableBuilder(
    column: $table.routerDetails,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get installationDate => $composableBuilder(
    column: $table.installationDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineDetailsTableOrderingComposer
    extends Composer<_$AppDatabase, $LineDetailsTable> {
  $$LineDetailsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get technology => $composableBuilder(
    column: $table.technology,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registeredMobile => $composableBuilder(
    column: $table.registeredMobile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serviceAddress => $composableBuilder(
    column: $table.serviceAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planName => $composableBuilder(
    column: $table.planName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get downloadSpeed => $composableBuilder(
    column: $table.downloadSpeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadSpeed => $composableBuilder(
    column: $table.uploadSpeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataAllowance => $composableBuilder(
    column: $table.dataAllowance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get unlimitedData => $composableBuilder(
    column: $table.unlimitedData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routerDetails => $composableBuilder(
    column: $table.routerDetails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get installationDate => $composableBuilder(
    column: $table.installationDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineDetailsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LineDetailsTable> {
  $$LineDetailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<LineTechnology, String> get technology =>
      $composableBuilder(
        column: $table.technology,
        builder: (column) => column,
      );

  GeneratedColumn<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get registeredMobile => $composableBuilder(
    column: $table.registeredMobile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serviceAddress => $composableBuilder(
    column: $table.serviceAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get planName =>
      $composableBuilder(column: $table.planName, builder: (column) => column);

  GeneratedColumn<String> get downloadSpeed => $composableBuilder(
    column: $table.downloadSpeed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uploadSpeed => $composableBuilder(
    column: $table.uploadSpeed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dataAllowance => $composableBuilder(
    column: $table.dataAllowance,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get unlimitedData => $composableBuilder(
    column: $table.unlimitedData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get routerDetails => $composableBuilder(
    column: $table.routerDetails,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get installationDate =>
      $composableBuilder(
        column: $table.installationDate,
        builder: (column) => column,
      );

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LineDetailsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LineDetailsTable,
          LineDetail,
          $$LineDetailsTableFilterComposer,
          $$LineDetailsTableOrderingComposer,
          $$LineDetailsTableAnnotationComposer,
          $$LineDetailsTableCreateCompanionBuilder,
          $$LineDetailsTableUpdateCompanionBuilder,
          (LineDetail, $$LineDetailsTableReferences),
          LineDetail,
          PrefetchHooks Function({bool connectionId})
        > {
  $$LineDetailsTableTableManager(_$AppDatabase db, $LineDetailsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LineDetailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LineDetailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LineDetailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> connectionId = const Value.absent(),
                Value<LineTechnology> technology = const Value.absent(),
                Value<String?> accountNumber = const Value.absent(),
                Value<String?> registeredMobile = const Value.absent(),
                Value<String?> serviceAddress = const Value.absent(),
                Value<String?> planName = const Value.absent(),
                Value<String?> downloadSpeed = const Value.absent(),
                Value<String?> uploadSpeed = const Value.absent(),
                Value<String?> dataAllowance = const Value.absent(),
                Value<bool> unlimitedData = const Value.absent(),
                Value<String?> routerDetails = const Value.absent(),
                Value<LocalDate?> installationDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LineDetailsCompanion(
                connectionId: connectionId,
                technology: technology,
                accountNumber: accountNumber,
                registeredMobile: registeredMobile,
                serviceAddress: serviceAddress,
                planName: planName,
                downloadSpeed: downloadSpeed,
                uploadSpeed: uploadSpeed,
                dataAllowance: dataAllowance,
                unlimitedData: unlimitedData,
                routerDetails: routerDetails,
                installationDate: installationDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String connectionId,
                Value<LineTechnology> technology = const Value.absent(),
                Value<String?> accountNumber = const Value.absent(),
                Value<String?> registeredMobile = const Value.absent(),
                Value<String?> serviceAddress = const Value.absent(),
                Value<String?> planName = const Value.absent(),
                Value<String?> downloadSpeed = const Value.absent(),
                Value<String?> uploadSpeed = const Value.absent(),
                Value<String?> dataAllowance = const Value.absent(),
                Value<bool> unlimitedData = const Value.absent(),
                Value<String?> routerDetails = const Value.absent(),
                Value<LocalDate?> installationDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LineDetailsCompanion.insert(
                connectionId: connectionId,
                technology: technology,
                accountNumber: accountNumber,
                registeredMobile: registeredMobile,
                serviceAddress: serviceAddress,
                planName: planName,
                downloadSpeed: downloadSpeed,
                uploadSpeed: uploadSpeed,
                dataAllowance: dataAllowance,
                unlimitedData: unlimitedData,
                routerDetails: routerDetails,
                installationDate: installationDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LineDetailsTable, LineDetail>(table),
                  $$LineDetailsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({connectionId = false}) {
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
                    if (connectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.connectionId,
                        referencedTable: $$LineDetailsTableReferences
                            ._connectionIdTable(db),
                        referencedColumn: $$LineDetailsTableReferences
                            ._connectionIdTable(db)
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

typedef $$LineDetailsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LineDetailsTable,
      LineDetail,
      $$LineDetailsTableFilterComposer,
      $$LineDetailsTableOrderingComposer,
      $$LineDetailsTableAnnotationComposer,
      $$LineDetailsTableCreateCompanionBuilder,
      $$LineDetailsTableUpdateCompanionBuilder,
      (LineDetail, $$LineDetailsTableReferences),
      LineDetail,
      PrefetchHooks Function({bool connectionId})
    >;
typedef $$BillingPlansTableCreateCompanionBuilder =
    BillingPlansCompanion Function({
      required String connectionId,
      required int amount,
      Value<String> currency,
      required BillingCycle cycle,
      Value<int?> cycleDays,
      required LocalDate nextDueDate,
      Value<int> billLeadDays,
      Value<LocalDate?> renewalDate,
      Value<bool> autoPay,
      Value<int> rowid,
    });
typedef $$BillingPlansTableUpdateCompanionBuilder =
    BillingPlansCompanion Function({
      Value<String> connectionId,
      Value<int> amount,
      Value<String> currency,
      Value<BillingCycle> cycle,
      Value<int?> cycleDays,
      Value<LocalDate> nextDueDate,
      Value<int> billLeadDays,
      Value<LocalDate?> renewalDate,
      Value<bool> autoPay,
      Value<int> rowid,
    });

final class $$BillingPlansTableReferences
    extends BaseReferences<_$AppDatabase, $BillingPlansTable, BillingPlan> {
  $$BillingPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) => db
      .connections
      .createAlias('billing_plans__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager get connectionId {
    final $_column = $_itemColumn<String>('connection_id')!;

    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BillingPlansTableFilterComposer
    extends Composer<_$AppDatabase, $BillingPlansTable> {
  $$BillingPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BillingCycle, BillingCycle, String>
  get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get cycleDays => $composableBuilder(
    column: $table.cycleDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String>
  get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get billLeadDays => $composableBuilder(
    column: $table.billLeadDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get renewalDate => $composableBuilder(
    column: $table.renewalDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get autoPay => $composableBuilder(
    column: $table.autoPay,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillingPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $BillingPlansTable> {
  $$BillingPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cycle => $composableBuilder(
    column: $table.cycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycleDays => $composableBuilder(
    column: $table.cycleDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get billLeadDays => $composableBuilder(
    column: $table.billLeadDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get renewalDate => $composableBuilder(
    column: $table.renewalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoPay => $composableBuilder(
    column: $table.autoPay,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillingPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillingPlansTable> {
  $$BillingPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BillingCycle, String> get cycle =>
      $composableBuilder(column: $table.cycle, builder: (column) => column);

  GeneratedColumn<int> get cycleDays =>
      $composableBuilder(column: $table.cycleDays, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get nextDueDate =>
      $composableBuilder(
        column: $table.nextDueDate,
        builder: (column) => column,
      );

  GeneratedColumn<int> get billLeadDays => $composableBuilder(
    column: $table.billLeadDays,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get renewalDate =>
      $composableBuilder(
        column: $table.renewalDate,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get autoPay =>
      $composableBuilder(column: $table.autoPay, builder: (column) => column);

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillingPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillingPlansTable,
          BillingPlan,
          $$BillingPlansTableFilterComposer,
          $$BillingPlansTableOrderingComposer,
          $$BillingPlansTableAnnotationComposer,
          $$BillingPlansTableCreateCompanionBuilder,
          $$BillingPlansTableUpdateCompanionBuilder,
          (BillingPlan, $$BillingPlansTableReferences),
          BillingPlan,
          PrefetchHooks Function({bool connectionId})
        > {
  $$BillingPlansTableTableManager(_$AppDatabase db, $BillingPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillingPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillingPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillingPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> connectionId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<BillingCycle> cycle = const Value.absent(),
                Value<int?> cycleDays = const Value.absent(),
                Value<LocalDate> nextDueDate = const Value.absent(),
                Value<int> billLeadDays = const Value.absent(),
                Value<LocalDate?> renewalDate = const Value.absent(),
                Value<bool> autoPay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillingPlansCompanion(
                connectionId: connectionId,
                amount: amount,
                currency: currency,
                cycle: cycle,
                cycleDays: cycleDays,
                nextDueDate: nextDueDate,
                billLeadDays: billLeadDays,
                renewalDate: renewalDate,
                autoPay: autoPay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String connectionId,
                required int amount,
                Value<String> currency = const Value.absent(),
                required BillingCycle cycle,
                Value<int?> cycleDays = const Value.absent(),
                required LocalDate nextDueDate,
                Value<int> billLeadDays = const Value.absent(),
                Value<LocalDate?> renewalDate = const Value.absent(),
                Value<bool> autoPay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillingPlansCompanion.insert(
                connectionId: connectionId,
                amount: amount,
                currency: currency,
                cycle: cycle,
                cycleDays: cycleDays,
                nextDueDate: nextDueDate,
                billLeadDays: billLeadDays,
                renewalDate: renewalDate,
                autoPay: autoPay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillingPlansTable, BillingPlan>(table),
                  $$BillingPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({connectionId = false}) {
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
                    if (connectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.connectionId,
                        referencedTable: $$BillingPlansTableReferences
                            ._connectionIdTable(db),
                        referencedColumn: $$BillingPlansTableReferences
                            ._connectionIdTable(db)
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

typedef $$BillingPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillingPlansTable,
      BillingPlan,
      $$BillingPlansTableFilterComposer,
      $$BillingPlansTableOrderingComposer,
      $$BillingPlansTableAnnotationComposer,
      $$BillingPlansTableCreateCompanionBuilder,
      $$BillingPlansTableUpdateCompanionBuilder,
      (BillingPlan, $$BillingPlansTableReferences),
      BillingPlan,
      PrefetchHooks Function({bool connectionId})
    >;
typedef $$RechargesTableCreateCompanionBuilder = RechargesCompanion Function({
  required String id,
  required String connectionId,
  Value<String?> payerId,
  required int amount,
  Value<String> currency,
  required LocalDate rechargeDate,
  required ValidityKind validityKind,
  Value<int?> validityValue,
  Value<LocalDate?> expiryDate,
  Value<bool> expiryOverridden,
  Value<bool> isUnlimited,
  Value<RechargePlanType> planType,
  Value<String?> planName,
  Value<String?> planDescription,
  Value<bool> autoRenew,
  Value<int?> expiryMinutes,
  Value<String?> dataAllowance,
  Value<String?> callingBenefits,
  Value<String?> smsBenefits,
  Value<String?> transactionRef,
  Value<String?> notes,
  Value<RecordSource> source,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$RechargesTableUpdateCompanionBuilder = RechargesCompanion Function({
  Value<String> id,
  Value<String> connectionId,
  Value<String?> payerId,
  Value<int> amount,
  Value<String> currency,
  Value<LocalDate> rechargeDate,
  Value<ValidityKind> validityKind,
  Value<int?> validityValue,
  Value<LocalDate?> expiryDate,
  Value<bool> expiryOverridden,
  Value<bool> isUnlimited,
  Value<RechargePlanType> planType,
  Value<String?> planName,
  Value<String?> planDescription,
  Value<bool> autoRenew,
  Value<int?> expiryMinutes,
  Value<String?> dataAllowance,
  Value<String?> callingBenefits,
  Value<String?> smsBenefits,
  Value<String?> transactionRef,
  Value<String?> notes,
  Value<RecordSource> source,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$RechargesTableReferences
    extends BaseReferences<_$AppDatabase, $RechargesTable, Recharge> {
  $$RechargesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) =>
      db.connections.createAlias('recharges__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager get connectionId {
    final $_column = $_itemColumn<String>('connection_id')!;

    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $OwnersTable _payerIdTable(_$AppDatabase db) =>
      db.owners.createAlias('recharges__payer_id__owners__id');

  $$OwnersTableProcessedTableManager? get payerId {
    final $_column = $_itemColumn<String>('payer_id');
    if ($_column == null) return null;
    final manager = $$OwnersTableTableManager(
      $_db,
      $_db.owners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_payerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SmsImportsTable, List<SmsImport>>
  _smsImportsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.smsImports,
    aliasName: 'recharges__id__sms_imports__recharge_id',
  );

  $$SmsImportsTableProcessedTableManager get smsImportsRefs {
    final manager = $$SmsImportsTableTableManager(
      $_db,
      $_db.smsImports,
    ).filter((f) => f.rechargeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_smsImportsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RechargesTableFilterComposer
    extends Composer<_$AppDatabase, $RechargesTable> {
  $$RechargesTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String>
  get rechargeDate => $composableBuilder(
    column: $table.rechargeDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ValidityKind, ValidityKind, String>
  get validityKind => $composableBuilder(
    column: $table.validityKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get validityValue => $composableBuilder(
    column: $table.validityValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get expiryOverridden => $composableBuilder(
    column: $table.expiryOverridden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUnlimited => $composableBuilder(
    column: $table.isUnlimited,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RechargePlanType, RechargePlanType, String>
  get planType => $composableBuilder(
    column: $table.planType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get planName => $composableBuilder(
    column: $table.planName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planDescription => $composableBuilder(
    column: $table.planDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoRenew => $composableBuilder(
    column: $table.autoRenew,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiryMinutes => $composableBuilder(
    column: $table.expiryMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataAllowance => $composableBuilder(
    column: $table.dataAllowance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get callingBenefits => $composableBuilder(
    column: $table.callingBenefits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smsBenefits => $composableBuilder(
    column: $table.smsBenefits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionRef => $composableBuilder(
    column: $table.transactionRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordSource, RecordSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnersTableFilterComposer get payerId {
    final $$OwnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableFilterComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> smsImportsRefs(
    Expression<bool> Function($$SmsImportsTableFilterComposer f) f,
  ) {
    final $$SmsImportsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.smsImports,
      getReferencedColumn: (t) => t.rechargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SmsImportsTableFilterComposer(
            $db: $db,
            $table: $db.smsImports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RechargesTableOrderingComposer
    extends Composer<_$AppDatabase, $RechargesTable> {
  $$RechargesTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rechargeDate => $composableBuilder(
    column: $table.rechargeDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get validityKind => $composableBuilder(
    column: $table.validityKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validityValue => $composableBuilder(
    column: $table.validityValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get expiryOverridden => $composableBuilder(
    column: $table.expiryOverridden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUnlimited => $composableBuilder(
    column: $table.isUnlimited,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planType => $composableBuilder(
    column: $table.planType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planName => $composableBuilder(
    column: $table.planName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planDescription => $composableBuilder(
    column: $table.planDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoRenew => $composableBuilder(
    column: $table.autoRenew,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiryMinutes => $composableBuilder(
    column: $table.expiryMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataAllowance => $composableBuilder(
    column: $table.dataAllowance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get callingBenefits => $composableBuilder(
    column: $table.callingBenefits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smsBenefits => $composableBuilder(
    column: $table.smsBenefits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionRef => $composableBuilder(
    column: $table.transactionRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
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

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnersTableOrderingComposer get payerId {
    final $$OwnersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableOrderingComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RechargesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RechargesTable> {
  $$RechargesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get rechargeDate =>
      $composableBuilder(
        column: $table.rechargeDate,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<ValidityKind, String> get validityKind =>
      $composableBuilder(
        column: $table.validityKind,
        builder: (column) => column,
      );

  GeneratedColumn<int> get validityValue => $composableBuilder(
    column: $table.validityValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get expiryDate =>
      $composableBuilder(
        column: $table.expiryDate,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get expiryOverridden => $composableBuilder(
    column: $table.expiryOverridden,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUnlimited => $composableBuilder(
    column: $table.isUnlimited,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RechargePlanType, String> get planType =>
      $composableBuilder(column: $table.planType, builder: (column) => column);

  GeneratedColumn<String> get planName =>
      $composableBuilder(column: $table.planName, builder: (column) => column);

  GeneratedColumn<String> get planDescription => $composableBuilder(
    column: $table.planDescription,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoRenew =>
      $composableBuilder(column: $table.autoRenew, builder: (column) => column);

  GeneratedColumn<int> get expiryMinutes => $composableBuilder(
    column: $table.expiryMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dataAllowance => $composableBuilder(
    column: $table.dataAllowance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get callingBenefits => $composableBuilder(
    column: $table.callingBenefits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smsBenefits => $composableBuilder(
    column: $table.smsBenefits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transactionRef => $composableBuilder(
    column: $table.transactionRef,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnersTableAnnotationComposer get payerId {
    final $$OwnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableAnnotationComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> smsImportsRefs<T extends Object>(
    Expression<T> Function($$SmsImportsTableAnnotationComposer a) f,
  ) {
    final $$SmsImportsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.smsImports,
      getReferencedColumn: (t) => t.rechargeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SmsImportsTableAnnotationComposer(
            $db: $db,
            $table: $db.smsImports,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RechargesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RechargesTable,
          Recharge,
          $$RechargesTableFilterComposer,
          $$RechargesTableOrderingComposer,
          $$RechargesTableAnnotationComposer,
          $$RechargesTableCreateCompanionBuilder,
          $$RechargesTableUpdateCompanionBuilder,
          (Recharge, $$RechargesTableReferences),
          Recharge,
          PrefetchHooks Function({
            bool connectionId,
            bool payerId,
            bool smsImportsRefs,
          })
        > {
  $$RechargesTableTableManager(_$AppDatabase db, $RechargesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RechargesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RechargesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RechargesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> connectionId = const Value.absent(),
                Value<String?> payerId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<LocalDate> rechargeDate = const Value.absent(),
                Value<ValidityKind> validityKind = const Value.absent(),
                Value<int?> validityValue = const Value.absent(),
                Value<LocalDate?> expiryDate = const Value.absent(),
                Value<bool> expiryOverridden = const Value.absent(),
                Value<bool> isUnlimited = const Value.absent(),
                Value<RechargePlanType> planType = const Value.absent(),
                Value<String?> planName = const Value.absent(),
                Value<String?> planDescription = const Value.absent(),
                Value<bool> autoRenew = const Value.absent(),
                Value<int?> expiryMinutes = const Value.absent(),
                Value<String?> dataAllowance = const Value.absent(),
                Value<String?> callingBenefits = const Value.absent(),
                Value<String?> smsBenefits = const Value.absent(),
                Value<String?> transactionRef = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<RecordSource> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RechargesCompanion(
                id: id,
                connectionId: connectionId,
                payerId: payerId,
                amount: amount,
                currency: currency,
                rechargeDate: rechargeDate,
                validityKind: validityKind,
                validityValue: validityValue,
                expiryDate: expiryDate,
                expiryOverridden: expiryOverridden,
                isUnlimited: isUnlimited,
                planType: planType,
                planName: planName,
                planDescription: planDescription,
                autoRenew: autoRenew,
                expiryMinutes: expiryMinutes,
                dataAllowance: dataAllowance,
                callingBenefits: callingBenefits,
                smsBenefits: smsBenefits,
                transactionRef: transactionRef,
                notes: notes,
                source: source,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String connectionId,
                Value<String?> payerId = const Value.absent(),
                required int amount,
                Value<String> currency = const Value.absent(),
                required LocalDate rechargeDate,
                required ValidityKind validityKind,
                Value<int?> validityValue = const Value.absent(),
                Value<LocalDate?> expiryDate = const Value.absent(),
                Value<bool> expiryOverridden = const Value.absent(),
                Value<bool> isUnlimited = const Value.absent(),
                Value<RechargePlanType> planType = const Value.absent(),
                Value<String?> planName = const Value.absent(),
                Value<String?> planDescription = const Value.absent(),
                Value<bool> autoRenew = const Value.absent(),
                Value<int?> expiryMinutes = const Value.absent(),
                Value<String?> dataAllowance = const Value.absent(),
                Value<String?> callingBenefits = const Value.absent(),
                Value<String?> smsBenefits = const Value.absent(),
                Value<String?> transactionRef = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<RecordSource> source = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => RechargesCompanion.insert(
                id: id,
                connectionId: connectionId,
                payerId: payerId,
                amount: amount,
                currency: currency,
                rechargeDate: rechargeDate,
                validityKind: validityKind,
                validityValue: validityValue,
                expiryDate: expiryDate,
                expiryOverridden: expiryOverridden,
                isUnlimited: isUnlimited,
                planType: planType,
                planName: planName,
                planDescription: planDescription,
                autoRenew: autoRenew,
                expiryMinutes: expiryMinutes,
                dataAllowance: dataAllowance,
                callingBenefits: callingBenefits,
                smsBenefits: smsBenefits,
                transactionRef: transactionRef,
                notes: notes,
                source: source,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RechargesTable, Recharge>(table),
                  $$RechargesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                connectionId = false,
                payerId = false,
                smsImportsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (smsImportsRefs) db.smsImports],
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
                        if (connectionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.connectionId,
                            referencedTable: $$RechargesTableReferences
                                ._connectionIdTable(db),
                            referencedColumn: $$RechargesTableReferences
                                ._connectionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (payerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.payerId,
                            referencedTable: $$RechargesTableReferences
                                ._payerIdTable(db),
                            referencedColumn: $$RechargesTableReferences
                                ._payerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (smsImportsRefs)
                        await $_getPrefetchedDataByColumns<
                          Recharge,
                          $RechargesTable,
                          SmsImport,
                          $SmsImportsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RechargesTableReferences
                              ._smsImportsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RechargesTableReferences(
                                db,
                                table,
                                p0,
                              ).smsImportsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recharge_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RechargesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RechargesTable,
      Recharge,
      $$RechargesTableFilterComposer,
      $$RechargesTableOrderingComposer,
      $$RechargesTableAnnotationComposer,
      $$RechargesTableCreateCompanionBuilder,
      $$RechargesTableUpdateCompanionBuilder,
      (Recharge, $$RechargesTableReferences),
      Recharge,
      PrefetchHooks Function({
        bool connectionId,
        bool payerId,
        bool smsImportsRefs,
      })
    >;
typedef $$BillsTableCreateCompanionBuilder = BillsCompanion Function({
  required String id,
  required String connectionId,
  required int amount,
  Value<String> currency,
  Value<LocalDate?> periodStart,
  Value<LocalDate?> periodEnd,
  Value<LocalDate?> billDate,
  required LocalDate dueDate,
  Value<bool> isWaived,
  Value<String?> notes,
  Value<RecordSource> source,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$BillsTableUpdateCompanionBuilder = BillsCompanion Function({
  Value<String> id,
  Value<String> connectionId,
  Value<int> amount,
  Value<String> currency,
  Value<LocalDate?> periodStart,
  Value<LocalDate?> periodEnd,
  Value<LocalDate?> billDate,
  Value<LocalDate> dueDate,
  Value<bool> isWaived,
  Value<String?> notes,
  Value<RecordSource> source,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$BillsTableReferences
    extends BaseReferences<_$AppDatabase, $BillsTable, Bill> {
  $$BillsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) =>
      db.connections.createAlias('bills__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager get connectionId {
    final $_column = $_itemColumn<String>('connection_id')!;

    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PaymentsTable, List<Payment>> _paymentsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'bills__id__payments__bill_id',
  );

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.billId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BillsTableFilterComposer extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String> get periodEnd =>
      $composableBuilder(
        column: $table.periodEnd,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String> get billDate =>
      $composableBuilder(
        column: $table.billDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get dueDate =>
      $composableBuilder(
        column: $table.dueDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isWaived => $composableBuilder(
    column: $table.isWaived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordSource, RecordSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paymentsRefs(
    Expression<bool> Function($$PaymentsTableFilterComposer f) f,
  ) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BillsTableOrderingComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billDate => $composableBuilder(
    column: $table.billDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isWaived => $composableBuilder(
    column: $table.isWaived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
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

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, String> get periodStart =>
      $composableBuilder(
        column: $table.periodStart,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate?, String> get billDate =>
      $composableBuilder(column: $table.billDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<bool> get isWaived =>
      $composableBuilder(column: $table.isWaived, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($$PaymentsTableAnnotationComposer a) f,
  ) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillsTable,
          Bill,
          $$BillsTableFilterComposer,
          $$BillsTableOrderingComposer,
          $$BillsTableAnnotationComposer,
          $$BillsTableCreateCompanionBuilder,
          $$BillsTableUpdateCompanionBuilder,
          (Bill, $$BillsTableReferences),
          Bill,
          PrefetchHooks Function({bool connectionId, bool paymentsRefs})
        > {
  $$BillsTableTableManager(_$AppDatabase db, $BillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> connectionId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<LocalDate?> periodStart = const Value.absent(),
                Value<LocalDate?> periodEnd = const Value.absent(),
                Value<LocalDate?> billDate = const Value.absent(),
                Value<LocalDate> dueDate = const Value.absent(),
                Value<bool> isWaived = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<RecordSource> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BillsCompanion(
                id: id,
                connectionId: connectionId,
                amount: amount,
                currency: currency,
                periodStart: periodStart,
                periodEnd: periodEnd,
                billDate: billDate,
                dueDate: dueDate,
                isWaived: isWaived,
                notes: notes,
                source: source,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String connectionId,
                required int amount,
                Value<String> currency = const Value.absent(),
                Value<LocalDate?> periodStart = const Value.absent(),
                Value<LocalDate?> periodEnd = const Value.absent(),
                Value<LocalDate?> billDate = const Value.absent(),
                required LocalDate dueDate,
                Value<bool> isWaived = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<RecordSource> source = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BillsCompanion.insert(
                id: id,
                connectionId: connectionId,
                amount: amount,
                currency: currency,
                periodStart: periodStart,
                periodEnd: periodEnd,
                billDate: billDate,
                dueDate: dueDate,
                isWaived: isWaived,
                notes: notes,
                source: source,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillsTable, Bill>(table),
                  $$BillsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({connectionId = false, paymentsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (paymentsRefs) db.payments],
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
                        if (connectionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.connectionId,
                            referencedTable: $$BillsTableReferences
                                ._connectionIdTable(db),
                            referencedColumn: $$BillsTableReferences
                                ._connectionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (paymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Bill,
                          $BillsTable,
                          Payment,
                          $PaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BillsTableReferences
                              ._paymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BillsTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bill_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillsTable,
      Bill,
      $$BillsTableFilterComposer,
      $$BillsTableOrderingComposer,
      $$BillsTableAnnotationComposer,
      $$BillsTableCreateCompanionBuilder,
      $$BillsTableUpdateCompanionBuilder,
      (Bill, $$BillsTableReferences),
      Bill,
      PrefetchHooks Function({bool connectionId, bool paymentsRefs})
    >;
typedef $$PaymentsTableCreateCompanionBuilder = PaymentsCompanion Function({
  required String id,
  required String connectionId,
  Value<String?> billId,
  Value<String?> payerId,
  Value<PaymentKind> kind,
  required int amount,
  Value<String> currency,
  required LocalDate paymentDate,
  Value<String?> method,
  Value<String?> reference,
  Value<String?> notes,
  Value<RecordSource> source,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$PaymentsTableUpdateCompanionBuilder = PaymentsCompanion Function({
  Value<String> id,
  Value<String> connectionId,
  Value<String?> billId,
  Value<String?> payerId,
  Value<PaymentKind> kind,
  Value<int> amount,
  Value<String> currency,
  Value<LocalDate> paymentDate,
  Value<String?> method,
  Value<String?> reference,
  Value<String?> notes,
  Value<RecordSource> source,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$PaymentsTableReferences
    extends BaseReferences<_$AppDatabase, $PaymentsTable, Payment> {
  $$PaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) =>
      db.connections.createAlias('payments__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager get connectionId {
    final $_column = $_itemColumn<String>('connection_id')!;

    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BillsTable _billIdTable(_$AppDatabase db) =>
      db.bills.createAlias('payments__bill_id__bills__id');

  $$BillsTableProcessedTableManager? get billId {
    final $_column = $_itemColumn<String>('bill_id');
    if ($_column == null) return null;
    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_billIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $OwnersTable _payerIdTable(_$AppDatabase db) =>
      db.owners.createAlias('payments__payer_id__owners__id');

  $$OwnersTableProcessedTableManager? get payerId {
    final $_column = $_itemColumn<String>('payer_id');
    if ($_column == null) return null;
    final manager = $$OwnersTableTableManager(
      $_db,
      $_db.owners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_payerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<PaymentKind, PaymentKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String>
  get paymentDate => $composableBuilder(
    column: $table.paymentDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecordSource, RecordSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BillsTableFilterComposer get billId {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnersTableFilterComposer get payerId {
    final $$OwnersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableFilterComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentDate => $composableBuilder(
    column: $table.paymentDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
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

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BillsTableOrderingComposer get billId {
    final $$BillsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableOrderingComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnersTableOrderingComposer get payerId {
    final $$OwnersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableOrderingComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PaymentKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get paymentDate =>
      $composableBuilder(
        column: $table.paymentDate,
        builder: (column) => column,
      );

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecordSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BillsTableAnnotationComposer get billId {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OwnersTableAnnotationComposer get payerId {
    final $$OwnersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.owners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OwnersTableAnnotationComposer(
            $db: $db,
            $table: $db.owners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaymentsTable,
          Payment,
          $$PaymentsTableFilterComposer,
          $$PaymentsTableOrderingComposer,
          $$PaymentsTableAnnotationComposer,
          $$PaymentsTableCreateCompanionBuilder,
          $$PaymentsTableUpdateCompanionBuilder,
          (Payment, $$PaymentsTableReferences),
          Payment,
          PrefetchHooks Function({bool connectionId, bool billId, bool payerId})
        > {
  $$PaymentsTableTableManager(_$AppDatabase db, $PaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> connectionId = const Value.absent(),
                Value<String?> billId = const Value.absent(),
                Value<String?> payerId = const Value.absent(),
                Value<PaymentKind> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<LocalDate> paymentDate = const Value.absent(),
                Value<String?> method = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<RecordSource> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion(
                id: id,
                connectionId: connectionId,
                billId: billId,
                payerId: payerId,
                kind: kind,
                amount: amount,
                currency: currency,
                paymentDate: paymentDate,
                method: method,
                reference: reference,
                notes: notes,
                source: source,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String connectionId,
                Value<String?> billId = const Value.absent(),
                Value<String?> payerId = const Value.absent(),
                Value<PaymentKind> kind = const Value.absent(),
                required int amount,
                Value<String> currency = const Value.absent(),
                required LocalDate paymentDate,
                Value<String?> method = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<RecordSource> source = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion.insert(
                id: id,
                connectionId: connectionId,
                billId: billId,
                payerId: payerId,
                kind: kind,
                amount: amount,
                currency: currency,
                paymentDate: paymentDate,
                method: method,
                reference: reference,
                notes: notes,
                source: source,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentsTable, Payment>(table),
                  $$PaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({connectionId = false, billId = false, payerId = false}) {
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
                        if (connectionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.connectionId,
                            referencedTable: $$PaymentsTableReferences
                                ._connectionIdTable(db),
                            referencedColumn: $$PaymentsTableReferences
                                ._connectionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (billId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.billId,
                            referencedTable: $$PaymentsTableReferences
                                ._billIdTable(db),
                            referencedColumn: $$PaymentsTableReferences
                                ._billIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (payerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.payerId,
                            referencedTable: $$PaymentsTableReferences
                                ._payerIdTable(db),
                            referencedColumn: $$PaymentsTableReferences
                                ._payerIdTable(db)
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

typedef $$PaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaymentsTable,
      Payment,
      $$PaymentsTableFilterComposer,
      $$PaymentsTableOrderingComposer,
      $$PaymentsTableAnnotationComposer,
      $$PaymentsTableCreateCompanionBuilder,
      $$PaymentsTableUpdateCompanionBuilder,
      (Payment, $$PaymentsTableReferences),
      Payment,
      PrefetchHooks Function({bool connectionId, bool billId, bool payerId})
    >;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  required String id,
  required String connectionId,
  required int daysBefore,
  Value<int> notificationTime,
  Value<bool> enabled,
  Value<int> rowid,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<String> id,
  Value<String> connectionId,
  Value<int> daysBefore,
  Value<int> notificationTime,
  Value<bool> enabled,
  Value<int> rowid,
});

final class $$RemindersTableReferences
    extends BaseReferences<_$AppDatabase, $RemindersTable, Reminder> {
  $$RemindersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) =>
      db.connections.createAlias('reminders__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager get connectionId {
    final $_column = $_itemColumn<String>('connection_id')!;

    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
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

  ColumnFilters<int> get daysBefore => $composableBuilder(
    column: $table.daysBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notificationTime => $composableBuilder(
    column: $table.notificationTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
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

  ColumnOrderings<int> get daysBefore => $composableBuilder(
    column: $table.daysBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationTime => $composableBuilder(
    column: $table.notificationTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get daysBefore => $composableBuilder(
    column: $table.daysBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notificationTime => $composableBuilder(
    column: $table.notificationTime,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          Reminder,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (Reminder, $$RemindersTableReferences),
          Reminder,
          PrefetchHooks Function({bool connectionId})
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> connectionId = const Value.absent(),
                Value<int> daysBefore = const Value.absent(),
                Value<int> notificationTime = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                connectionId: connectionId,
                daysBefore: daysBefore,
                notificationTime: notificationTime,
                enabled: enabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String connectionId,
                required int daysBefore,
                Value<int> notificationTime = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                connectionId: connectionId,
                daysBefore: daysBefore,
                notificationTime: notificationTime,
                enabled: enabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, Reminder>(table),
                  $$RemindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({connectionId = false}) {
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
                    if (connectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.connectionId,
                        referencedTable: $$RemindersTableReferences
                            ._connectionIdTable(db),
                        referencedColumn: $$RemindersTableReferences
                            ._connectionIdTable(db)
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

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      Reminder,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (Reminder, $$RemindersTableReferences),
      Reminder,
      PrefetchHooks Function({bool connectionId})
    >;
typedef $$CustomRemindersTableCreateCompanionBuilder =
    CustomRemindersCompanion Function({
      required String id,
      Value<String?> connectionId,
      required String title,
      Value<String?> notes,
      required LocalDate date,
      Value<int> notificationTime,
      Value<CustomReminderRepeat> repeat,
      Value<bool> enabled,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CustomRemindersTableUpdateCompanionBuilder =
    CustomRemindersCompanion Function({
      Value<String> id,
      Value<String?> connectionId,
      Value<String> title,
      Value<String?> notes,
      Value<LocalDate> date,
      Value<int> notificationTime,
      Value<CustomReminderRepeat> repeat,
      Value<bool> enabled,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$CustomRemindersTableReferences
    extends
        BaseReferences<_$AppDatabase, $CustomRemindersTable, CustomReminder> {
  $$CustomRemindersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) => db
      .connections
      .createAlias('custom_reminders__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager? get connectionId {
    final $_column = $_itemColumn<String>('connection_id');
    if ($_column == null) return null;
    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CustomRemindersTableFilterComposer
    extends Composer<_$AppDatabase, $CustomRemindersTable> {
  $$CustomRemindersTableFilterComposer({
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

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate, LocalDate, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get notificationTime => $composableBuilder(
    column: $table.notificationTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    CustomReminderRepeat,
    CustomReminderRepeat,
    String
  >
  get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomRemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomRemindersTable> {
  $$CustomRemindersTableOrderingComposer({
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

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationTime => $composableBuilder(
    column: $table.notificationTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomRemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomRemindersTable> {
  $$CustomRemindersTableAnnotationComposer({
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

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalDate, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get notificationTime => $composableBuilder(
    column: $table.notificationTime,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<CustomReminderRepeat, String> get repeat =>
      $composableBuilder(column: $table.repeat, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomRemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomRemindersTable,
          CustomReminder,
          $$CustomRemindersTableFilterComposer,
          $$CustomRemindersTableOrderingComposer,
          $$CustomRemindersTableAnnotationComposer,
          $$CustomRemindersTableCreateCompanionBuilder,
          $$CustomRemindersTableUpdateCompanionBuilder,
          (CustomReminder, $$CustomRemindersTableReferences),
          CustomReminder,
          PrefetchHooks Function({bool connectionId})
        > {
  $$CustomRemindersTableTableManager(
    _$AppDatabase db,
    $CustomRemindersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomRemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomRemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomRemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> connectionId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<LocalDate> date = const Value.absent(),
                Value<int> notificationTime = const Value.absent(),
                Value<CustomReminderRepeat> repeat = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomRemindersCompanion(
                id: id,
                connectionId: connectionId,
                title: title,
                notes: notes,
                date: date,
                notificationTime: notificationTime,
                repeat: repeat,
                enabled: enabled,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> connectionId = const Value.absent(),
                required String title,
                Value<String?> notes = const Value.absent(),
                required LocalDate date,
                Value<int> notificationTime = const Value.absent(),
                Value<CustomReminderRepeat> repeat = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomRemindersCompanion.insert(
                id: id,
                connectionId: connectionId,
                title: title,
                notes: notes,
                date: date,
                notificationTime: notificationTime,
                repeat: repeat,
                enabled: enabled,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomRemindersTable, CustomReminder>(table),
                  $$CustomRemindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({connectionId = false}) {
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
                    if (connectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.connectionId,
                        referencedTable: $$CustomRemindersTableReferences
                            ._connectionIdTable(db),
                        referencedColumn: $$CustomRemindersTableReferences
                            ._connectionIdTable(db)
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

typedef $$CustomRemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomRemindersTable,
      CustomReminder,
      $$CustomRemindersTableFilterComposer,
      $$CustomRemindersTableOrderingComposer,
      $$CustomRemindersTableAnnotationComposer,
      $$CustomRemindersTableCreateCompanionBuilder,
      $$CustomRemindersTableUpdateCompanionBuilder,
      (CustomReminder, $$CustomRemindersTableReferences),
      CustomReminder,
      PrefetchHooks Function({bool connectionId})
    >;
typedef $$TimelineEventsTableCreateCompanionBuilder =
    TimelineEventsCompanion Function({
      required String id,
      Value<String?> connectionId,
      required TimelineEventType type,
      required String title,
      Value<String?> detail,
      Value<int?> amount,
      Value<String?> currency,
      Value<String?> relatedId,
      Value<String?> previousValue,
      Value<String?> newValue,
      Value<String> connectionSnapshot,
      required DateTime occurredAt,
      Value<int> rowid,
    });
typedef $$TimelineEventsTableUpdateCompanionBuilder =
    TimelineEventsCompanion Function({
      Value<String> id,
      Value<String?> connectionId,
      Value<TimelineEventType> type,
      Value<String> title,
      Value<String?> detail,
      Value<int?> amount,
      Value<String?> currency,
      Value<String?> relatedId,
      Value<String?> previousValue,
      Value<String?> newValue,
      Value<String> connectionSnapshot,
      Value<DateTime> occurredAt,
      Value<int> rowid,
    });

final class $$TimelineEventsTableReferences
    extends BaseReferences<_$AppDatabase, $TimelineEventsTable, TimelineEvent> {
  $$TimelineEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) => db
      .connections
      .createAlias('timeline_events__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager? get connectionId {
    final $_column = $_itemColumn<String>('connection_id');
    if ($_column == null) return null;
    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TimelineEventsTableFilterComposer
    extends Composer<_$AppDatabase, $TimelineEventsTable> {
  $$TimelineEventsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<TimelineEventType, TimelineEventType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relatedId => $composableBuilder(
    column: $table.relatedId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousValue => $composableBuilder(
    column: $table.previousValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get connectionSnapshot => $composableBuilder(
    column: $table.connectionSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimelineEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $TimelineEventsTable> {
  $$TimelineEventsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relatedId => $composableBuilder(
    column: $table.relatedId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousValue => $composableBuilder(
    column: $table.previousValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get connectionSnapshot => $composableBuilder(
    column: $table.connectionSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimelineEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimelineEventsTable> {
  $$TimelineEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TimelineEventType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get relatedId =>
      $composableBuilder(column: $table.relatedId, builder: (column) => column);

  GeneratedColumn<String> get previousValue => $composableBuilder(
    column: $table.previousValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get newValue =>
      $composableBuilder(column: $table.newValue, builder: (column) => column);

  GeneratedColumn<String> get connectionSnapshot => $composableBuilder(
    column: $table.connectionSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimelineEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimelineEventsTable,
          TimelineEvent,
          $$TimelineEventsTableFilterComposer,
          $$TimelineEventsTableOrderingComposer,
          $$TimelineEventsTableAnnotationComposer,
          $$TimelineEventsTableCreateCompanionBuilder,
          $$TimelineEventsTableUpdateCompanionBuilder,
          (TimelineEvent, $$TimelineEventsTableReferences),
          TimelineEvent,
          PrefetchHooks Function({bool connectionId})
        > {
  $$TimelineEventsTableTableManager(
    _$AppDatabase db,
    $TimelineEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimelineEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimelineEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimelineEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> connectionId = const Value.absent(),
                Value<TimelineEventType> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String?> relatedId = const Value.absent(),
                Value<String?> previousValue = const Value.absent(),
                Value<String?> newValue = const Value.absent(),
                Value<String> connectionSnapshot = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimelineEventsCompanion(
                id: id,
                connectionId: connectionId,
                type: type,
                title: title,
                detail: detail,
                amount: amount,
                currency: currency,
                relatedId: relatedId,
                previousValue: previousValue,
                newValue: newValue,
                connectionSnapshot: connectionSnapshot,
                occurredAt: occurredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> connectionId = const Value.absent(),
                required TimelineEventType type,
                required String title,
                Value<String?> detail = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<String?> relatedId = const Value.absent(),
                Value<String?> previousValue = const Value.absent(),
                Value<String?> newValue = const Value.absent(),
                Value<String> connectionSnapshot = const Value.absent(),
                required DateTime occurredAt,
                Value<int> rowid = const Value.absent(),
              }) => TimelineEventsCompanion.insert(
                id: id,
                connectionId: connectionId,
                type: type,
                title: title,
                detail: detail,
                amount: amount,
                currency: currency,
                relatedId: relatedId,
                previousValue: previousValue,
                newValue: newValue,
                connectionSnapshot: connectionSnapshot,
                occurredAt: occurredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimelineEventsTable, TimelineEvent>(table),
                  $$TimelineEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({connectionId = false}) {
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
                    if (connectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.connectionId,
                        referencedTable: $$TimelineEventsTableReferences
                            ._connectionIdTable(db),
                        referencedColumn: $$TimelineEventsTableReferences
                            ._connectionIdTable(db)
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

typedef $$TimelineEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimelineEventsTable,
      TimelineEvent,
      $$TimelineEventsTableFilterComposer,
      $$TimelineEventsTableOrderingComposer,
      $$TimelineEventsTableAnnotationComposer,
      $$TimelineEventsTableCreateCompanionBuilder,
      $$TimelineEventsTableUpdateCompanionBuilder,
      (TimelineEvent, $$TimelineEventsTableReferences),
      TimelineEvent,
      PrefetchHooks Function({bool connectionId})
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String id,
      required String connectionId,
      required AttachmentTarget targetType,
      required String targetId,
      required String displayName,
      required String originalFileName,
      required String relativePath,
      Value<String?> mimeType,
      Value<int> sizeBytes,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      Value<String> connectionId,
      Value<AttachmentTarget> targetType,
      Value<String> targetId,
      Value<String> displayName,
      Value<String> originalFileName,
      Value<String> relativePath,
      Value<String?> mimeType,
      Value<int> sizeBytes,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$AttachmentsTableReferences
    extends BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment> {
  $$AttachmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConnectionsTable _connectionIdTable(_$AppDatabase db) =>
      db.connections.createAlias('attachments__connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager get connectionId {
    final $_column = $_itemColumn<String>('connection_id')!;

    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_connectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<AttachmentTarget, AttachmentTarget, String>
  get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalFileName => $composableBuilder(
    column: $table.originalFileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get connectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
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

  ColumnOrderings<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalFileName => $composableBuilder(
    column: $table.originalFileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConnectionsTableOrderingComposer get connectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AttachmentTarget, String> get targetType =>
      $composableBuilder(
        column: $table.targetType,
        builder: (column) => column,
      );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalFileName => $composableBuilder(
    column: $table.originalFileName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ConnectionsTableAnnotationComposer get connectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.connectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          Attachment,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (Attachment, $$AttachmentsTableReferences),
          Attachment,
          PrefetchHooks Function({bool connectionId})
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> connectionId = const Value.absent(),
                Value<AttachmentTarget> targetType = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> originalFileName = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                connectionId: connectionId,
                targetType: targetType,
                targetId: targetId,
                displayName: displayName,
                originalFileName: originalFileName,
                relativePath: relativePath,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String connectionId,
                required AttachmentTarget targetType,
                required String targetId,
                required String displayName,
                required String originalFileName,
                required String relativePath,
                Value<String?> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                connectionId: connectionId,
                targetType: targetType,
                targetId: targetId,
                displayName: displayName,
                originalFileName: originalFileName,
                relativePath: relativePath,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttachmentsTable, Attachment>(table),
                  $$AttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({connectionId = false}) {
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
                    if (connectionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.connectionId,
                        referencedTable: $$AttachmentsTableReferences
                            ._connectionIdTable(db),
                        referencedColumn: $$AttachmentsTableReferences
                            ._connectionIdTable(db)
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

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      Attachment,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (Attachment, $$AttachmentsTableReferences),
      Attachment,
      PrefetchHooks Function({bool connectionId})
    >;
typedef $$SmsImportsTableCreateCompanionBuilder = SmsImportsCompanion Function({
  required String id,
  required String messageHash,
  Value<String?> messageContent,
  Value<int?> parsedAmount,
  Value<LocalDate?> parsedDate,
  Value<int?> parsedValidity,
  Value<LocalDate?> parsedExpiry,
  Value<String?> matchedProvider,
  Value<String?> matchedConnectionId,
  Value<String?> rechargeId,
  required SmsImportStatus confirmationStatus,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$SmsImportsTableUpdateCompanionBuilder = SmsImportsCompanion Function({
  Value<String> id,
  Value<String> messageHash,
  Value<String?> messageContent,
  Value<int?> parsedAmount,
  Value<LocalDate?> parsedDate,
  Value<int?> parsedValidity,
  Value<LocalDate?> parsedExpiry,
  Value<String?> matchedProvider,
  Value<String?> matchedConnectionId,
  Value<String?> rechargeId,
  Value<SmsImportStatus> confirmationStatus,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$SmsImportsTableReferences
    extends BaseReferences<_$AppDatabase, $SmsImportsTable, SmsImport> {
  $$SmsImportsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConnectionsTable _matchedConnectionIdTable(_$AppDatabase db) => db
      .connections
      .createAlias('sms_imports__matched_connection_id__connections__id');

  $$ConnectionsTableProcessedTableManager? get matchedConnectionId {
    final $_column = $_itemColumn<String>('matched_connection_id');
    if ($_column == null) return null;
    final manager = $$ConnectionsTableTableManager(
      $_db,
      $_db.connections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchedConnectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RechargesTable _rechargeIdTable(_$AppDatabase db) =>
      db.recharges.createAlias('sms_imports__recharge_id__recharges__id');

  $$RechargesTableProcessedTableManager? get rechargeId {
    final $_column = $_itemColumn<String>('recharge_id');
    if ($_column == null) return null;
    final manager = $$RechargesTableTableManager(
      $_db,
      $_db.recharges,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rechargeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SmsImportsTableFilterComposer
    extends Composer<_$AppDatabase, $SmsImportsTable> {
  $$SmsImportsTableFilterComposer({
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

  ColumnFilters<String> get messageHash => $composableBuilder(
    column: $table.messageHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageContent => $composableBuilder(
    column: $table.messageContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parsedAmount => $composableBuilder(
    column: $table.parsedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get parsedDate => $composableBuilder(
    column: $table.parsedDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get parsedValidity => $composableBuilder(
    column: $table.parsedValidity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LocalDate?, LocalDate, String>
  get parsedExpiry => $composableBuilder(
    column: $table.parsedExpiry,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get matchedProvider => $composableBuilder(
    column: $table.matchedProvider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SmsImportStatus, SmsImportStatus, String>
  get confirmationStatus => $composableBuilder(
    column: $table.confirmationStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConnectionsTableFilterComposer get matchedConnectionId {
    final $$ConnectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchedConnectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableFilterComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RechargesTableFilterComposer get rechargeId {
    final $$RechargesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rechargeId,
      referencedTable: $db.recharges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RechargesTableFilterComposer(
            $db: $db,
            $table: $db.recharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SmsImportsTableOrderingComposer
    extends Composer<_$AppDatabase, $SmsImportsTable> {
  $$SmsImportsTableOrderingComposer({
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

  ColumnOrderings<String> get messageHash => $composableBuilder(
    column: $table.messageHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageContent => $composableBuilder(
    column: $table.messageContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parsedAmount => $composableBuilder(
    column: $table.parsedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parsedDate => $composableBuilder(
    column: $table.parsedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parsedValidity => $composableBuilder(
    column: $table.parsedValidity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parsedExpiry => $composableBuilder(
    column: $table.parsedExpiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchedProvider => $composableBuilder(
    column: $table.matchedProvider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confirmationStatus => $composableBuilder(
    column: $table.confirmationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConnectionsTableOrderingComposer get matchedConnectionId {
    final $$ConnectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchedConnectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableOrderingComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RechargesTableOrderingComposer get rechargeId {
    final $$RechargesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rechargeId,
      referencedTable: $db.recharges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RechargesTableOrderingComposer(
            $db: $db,
            $table: $db.recharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SmsImportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SmsImportsTable> {
  $$SmsImportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get messageHash => $composableBuilder(
    column: $table.messageHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get messageContent => $composableBuilder(
    column: $table.messageContent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get parsedAmount => $composableBuilder(
    column: $table.parsedAmount,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get parsedDate =>
      $composableBuilder(
        column: $table.parsedDate,
        builder: (column) => column,
      );

  GeneratedColumn<int> get parsedValidity => $composableBuilder(
    column: $table.parsedValidity,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<LocalDate?, String> get parsedExpiry =>
      $composableBuilder(
        column: $table.parsedExpiry,
        builder: (column) => column,
      );

  GeneratedColumn<String> get matchedProvider => $composableBuilder(
    column: $table.matchedProvider,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SmsImportStatus, String>
  get confirmationStatus => $composableBuilder(
    column: $table.confirmationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ConnectionsTableAnnotationComposer get matchedConnectionId {
    final $$ConnectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchedConnectionId,
      referencedTable: $db.connections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConnectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.connections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RechargesTableAnnotationComposer get rechargeId {
    final $$RechargesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rechargeId,
      referencedTable: $db.recharges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RechargesTableAnnotationComposer(
            $db: $db,
            $table: $db.recharges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SmsImportsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SmsImportsTable,
          SmsImport,
          $$SmsImportsTableFilterComposer,
          $$SmsImportsTableOrderingComposer,
          $$SmsImportsTableAnnotationComposer,
          $$SmsImportsTableCreateCompanionBuilder,
          $$SmsImportsTableUpdateCompanionBuilder,
          (SmsImport, $$SmsImportsTableReferences),
          SmsImport,
          PrefetchHooks Function({bool matchedConnectionId, bool rechargeId})
        > {
  $$SmsImportsTableTableManager(_$AppDatabase db, $SmsImportsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SmsImportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SmsImportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SmsImportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> messageHash = const Value.absent(),
                Value<String?> messageContent = const Value.absent(),
                Value<int?> parsedAmount = const Value.absent(),
                Value<LocalDate?> parsedDate = const Value.absent(),
                Value<int?> parsedValidity = const Value.absent(),
                Value<LocalDate?> parsedExpiry = const Value.absent(),
                Value<String?> matchedProvider = const Value.absent(),
                Value<String?> matchedConnectionId = const Value.absent(),
                Value<String?> rechargeId = const Value.absent(),
                Value<SmsImportStatus> confirmationStatus =
                    const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SmsImportsCompanion(
                id: id,
                messageHash: messageHash,
                messageContent: messageContent,
                parsedAmount: parsedAmount,
                parsedDate: parsedDate,
                parsedValidity: parsedValidity,
                parsedExpiry: parsedExpiry,
                matchedProvider: matchedProvider,
                matchedConnectionId: matchedConnectionId,
                rechargeId: rechargeId,
                confirmationStatus: confirmationStatus,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String messageHash,
                Value<String?> messageContent = const Value.absent(),
                Value<int?> parsedAmount = const Value.absent(),
                Value<LocalDate?> parsedDate = const Value.absent(),
                Value<int?> parsedValidity = const Value.absent(),
                Value<LocalDate?> parsedExpiry = const Value.absent(),
                Value<String?> matchedProvider = const Value.absent(),
                Value<String?> matchedConnectionId = const Value.absent(),
                Value<String?> rechargeId = const Value.absent(),
                required SmsImportStatus confirmationStatus,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SmsImportsCompanion.insert(
                id: id,
                messageHash: messageHash,
                messageContent: messageContent,
                parsedAmount: parsedAmount,
                parsedDate: parsedDate,
                parsedValidity: parsedValidity,
                parsedExpiry: parsedExpiry,
                matchedProvider: matchedProvider,
                matchedConnectionId: matchedConnectionId,
                rechargeId: rechargeId,
                confirmationStatus: confirmationStatus,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SmsImportsTable, SmsImport>(table),
                  $$SmsImportsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({matchedConnectionId = false, rechargeId = false}) {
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
                        if (matchedConnectionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.matchedConnectionId,
                            referencedTable: $$SmsImportsTableReferences
                                ._matchedConnectionIdTable(db),
                            referencedColumn: $$SmsImportsTableReferences
                                ._matchedConnectionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (rechargeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.rechargeId,
                            referencedTable: $$SmsImportsTableReferences
                                ._rechargeIdTable(db),
                            referencedColumn: $$SmsImportsTableReferences
                                ._rechargeIdTable(db)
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

typedef $$SmsImportsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SmsImportsTable,
      SmsImport,
      $$SmsImportsTableFilterComposer,
      $$SmsImportsTableOrderingComposer,
      $$SmsImportsTableAnnotationComposer,
      $$SmsImportsTableCreateCompanionBuilder,
      $$SmsImportsTableUpdateCompanionBuilder,
      (SmsImport, $$SmsImportsTableReferences),
      SmsImport,
      PrefetchHooks Function({bool matchedConnectionId, bool rechargeId})
    >;
typedef $$PlanPresetsTableCreateCompanionBuilder =
    PlanPresetsCompanion Function({
      required String id,
      required String name,
      required ServiceModel serviceModel,
      Value<String?> providerId,
      required int basePrice,
      Value<String> currency,
      Value<bool> addGst,
      Value<int> gstPercent,
      Value<RechargePlanType> planType,
      Value<ValidityKind> validityKind,
      Value<int?> validityValue,
      Value<BillingCycle> billingCycle,
      Value<String?> dataAllowance,
      Value<String?> callingBenefits,
      Value<String?> smsBenefits,
      Value<String?> description,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PlanPresetsTableUpdateCompanionBuilder =
    PlanPresetsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<ServiceModel> serviceModel,
      Value<String?> providerId,
      Value<int> basePrice,
      Value<String> currency,
      Value<bool> addGst,
      Value<int> gstPercent,
      Value<RechargePlanType> planType,
      Value<ValidityKind> validityKind,
      Value<int?> validityValue,
      Value<BillingCycle> billingCycle,
      Value<String?> dataAllowance,
      Value<String?> callingBenefits,
      Value<String?> smsBenefits,
      Value<String?> description,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$PlanPresetsTableReferences
    extends BaseReferences<_$AppDatabase, $PlanPresetsTable, PlanPreset> {
  $$PlanPresetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProvidersTable _providerIdTable(_$AppDatabase db) =>
      db.providers.createAlias('plan_presets__provider_id__providers__id');

  $$ProvidersTableProcessedTableManager? get providerId {
    final $_column = $_itemColumn<String>('provider_id');
    if ($_column == null) return null;
    final manager = $$ProvidersTableTableManager(
      $_db,
      $_db.providers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_providerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanPresetsTableFilterComposer
    extends Composer<_$AppDatabase, $PlanPresetsTable> {
  $$PlanPresetsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ServiceModel, ServiceModel, String>
  get serviceModel => $composableBuilder(
    column: $table.serviceModel,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get basePrice => $composableBuilder(
    column: $table.basePrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get addGst => $composableBuilder(
    column: $table.addGst,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gstPercent => $composableBuilder(
    column: $table.gstPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RechargePlanType, RechargePlanType, String>
  get planType => $composableBuilder(
    column: $table.planType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ValidityKind, ValidityKind, String>
  get validityKind => $composableBuilder(
    column: $table.validityKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get validityValue => $composableBuilder(
    column: $table.validityValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BillingCycle, BillingCycle, String>
  get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get dataAllowance => $composableBuilder(
    column: $table.dataAllowance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get callingBenefits => $composableBuilder(
    column: $table.callingBenefits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get smsBenefits => $composableBuilder(
    column: $table.smsBenefits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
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

  $$ProvidersTableFilterComposer get providerId {
    final $$ProvidersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableFilterComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanPresetsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanPresetsTable> {
  $$PlanPresetsTableOrderingComposer({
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

  ColumnOrderings<String> get serviceModel => $composableBuilder(
    column: $table.serviceModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get basePrice => $composableBuilder(
    column: $table.basePrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get addGst => $composableBuilder(
    column: $table.addGst,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gstPercent => $composableBuilder(
    column: $table.gstPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planType => $composableBuilder(
    column: $table.planType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get validityKind => $composableBuilder(
    column: $table.validityKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validityValue => $composableBuilder(
    column: $table.validityValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingCycle => $composableBuilder(
    column: $table.billingCycle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataAllowance => $composableBuilder(
    column: $table.dataAllowance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get callingBenefits => $composableBuilder(
    column: $table.callingBenefits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get smsBenefits => $composableBuilder(
    column: $table.smsBenefits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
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

  $$ProvidersTableOrderingComposer get providerId {
    final $$ProvidersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableOrderingComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanPresetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanPresetsTable> {
  $$PlanPresetsTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<ServiceModel, String> get serviceModel =>
      $composableBuilder(
        column: $table.serviceModel,
        builder: (column) => column,
      );

  GeneratedColumn<int> get basePrice =>
      $composableBuilder(column: $table.basePrice, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<bool> get addGst =>
      $composableBuilder(column: $table.addGst, builder: (column) => column);

  GeneratedColumn<int> get gstPercent => $composableBuilder(
    column: $table.gstPercent,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RechargePlanType, String> get planType =>
      $composableBuilder(column: $table.planType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ValidityKind, String> get validityKind =>
      $composableBuilder(
        column: $table.validityKind,
        builder: (column) => column,
      );

  GeneratedColumn<int> get validityValue => $composableBuilder(
    column: $table.validityValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<BillingCycle, String> get billingCycle =>
      $composableBuilder(
        column: $table.billingCycle,
        builder: (column) => column,
      );

  GeneratedColumn<String> get dataAllowance => $composableBuilder(
    column: $table.dataAllowance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get callingBenefits => $composableBuilder(
    column: $table.callingBenefits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get smsBenefits => $composableBuilder(
    column: $table.smsBenefits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ProvidersTableAnnotationComposer get providerId {
    final $$ProvidersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.providerId,
      referencedTable: $db.providers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProvidersTableAnnotationComposer(
            $db: $db,
            $table: $db.providers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanPresetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanPresetsTable,
          PlanPreset,
          $$PlanPresetsTableFilterComposer,
          $$PlanPresetsTableOrderingComposer,
          $$PlanPresetsTableAnnotationComposer,
          $$PlanPresetsTableCreateCompanionBuilder,
          $$PlanPresetsTableUpdateCompanionBuilder,
          (PlanPreset, $$PlanPresetsTableReferences),
          PlanPreset,
          PrefetchHooks Function({bool providerId})
        > {
  $$PlanPresetsTableTableManager(_$AppDatabase db, $PlanPresetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanPresetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanPresetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanPresetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<ServiceModel> serviceModel = const Value.absent(),
                Value<String?> providerId = const Value.absent(),
                Value<int> basePrice = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<bool> addGst = const Value.absent(),
                Value<int> gstPercent = const Value.absent(),
                Value<RechargePlanType> planType = const Value.absent(),
                Value<ValidityKind> validityKind = const Value.absent(),
                Value<int?> validityValue = const Value.absent(),
                Value<BillingCycle> billingCycle = const Value.absent(),
                Value<String?> dataAllowance = const Value.absent(),
                Value<String?> callingBenefits = const Value.absent(),
                Value<String?> smsBenefits = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanPresetsCompanion(
                id: id,
                name: name,
                serviceModel: serviceModel,
                providerId: providerId,
                basePrice: basePrice,
                currency: currency,
                addGst: addGst,
                gstPercent: gstPercent,
                planType: planType,
                validityKind: validityKind,
                validityValue: validityValue,
                billingCycle: billingCycle,
                dataAllowance: dataAllowance,
                callingBenefits: callingBenefits,
                smsBenefits: smsBenefits,
                description: description,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required ServiceModel serviceModel,
                Value<String?> providerId = const Value.absent(),
                required int basePrice,
                Value<String> currency = const Value.absent(),
                Value<bool> addGst = const Value.absent(),
                Value<int> gstPercent = const Value.absent(),
                Value<RechargePlanType> planType = const Value.absent(),
                Value<ValidityKind> validityKind = const Value.absent(),
                Value<int?> validityValue = const Value.absent(),
                Value<BillingCycle> billingCycle = const Value.absent(),
                Value<String?> dataAllowance = const Value.absent(),
                Value<String?> callingBenefits = const Value.absent(),
                Value<String?> smsBenefits = const Value.absent(),
                Value<String?> description = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlanPresetsCompanion.insert(
                id: id,
                name: name,
                serviceModel: serviceModel,
                providerId: providerId,
                basePrice: basePrice,
                currency: currency,
                addGst: addGst,
                gstPercent: gstPercent,
                planType: planType,
                validityKind: validityKind,
                validityValue: validityValue,
                billingCycle: billingCycle,
                dataAllowance: dataAllowance,
                callingBenefits: callingBenefits,
                smsBenefits: smsBenefits,
                description: description,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanPresetsTable, PlanPreset>(table),
                  $$PlanPresetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({providerId = false}) {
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
                    if (providerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.providerId,
                        referencedTable: $$PlanPresetsTableReferences
                            ._providerIdTable(db),
                        referencedColumn: $$PlanPresetsTableReferences
                            ._providerIdTable(db)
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

typedef $$PlanPresetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanPresetsTable,
      PlanPreset,
      $$PlanPresetsTableFilterComposer,
      $$PlanPresetsTableOrderingComposer,
      $$PlanPresetsTableAnnotationComposer,
      $$PlanPresetsTableCreateCompanionBuilder,
      $$PlanPresetsTableUpdateCompanionBuilder,
      (PlanPreset, $$PlanPresetsTableReferences),
      PlanPreset,
      PrefetchHooks Function({bool providerId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$OwnersTableTableManager get owners =>
      $$OwnersTableTableManager(_db, _db.owners);
  $$DevicesTableTableManager get devices =>
      $$DevicesTableTableManager(_db, _db.devices);
  $$ProvidersTableTableManager get providers =>
      $$ProvidersTableTableManager(_db, _db.providers);
  $$ConnectionsTableTableManager get connections =>
      $$ConnectionsTableTableManager(_db, _db.connections);
  $$SimDetailsTableTableManager get simDetails =>
      $$SimDetailsTableTableManager(_db, _db.simDetails);
  $$LineDetailsTableTableManager get lineDetails =>
      $$LineDetailsTableTableManager(_db, _db.lineDetails);
  $$BillingPlansTableTableManager get billingPlans =>
      $$BillingPlansTableTableManager(_db, _db.billingPlans);
  $$RechargesTableTableManager get recharges =>
      $$RechargesTableTableManager(_db, _db.recharges);
  $$BillsTableTableManager get bills =>
      $$BillsTableTableManager(_db, _db.bills);
  $$PaymentsTableTableManager get payments =>
      $$PaymentsTableTableManager(_db, _db.payments);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$CustomRemindersTableTableManager get customReminders =>
      $$CustomRemindersTableTableManager(_db, _db.customReminders);
  $$TimelineEventsTableTableManager get timelineEvents =>
      $$TimelineEventsTableTableManager(_db, _db.timelineEvents);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$SmsImportsTableTableManager get smsImports =>
      $$SmsImportsTableTableManager(_db, _db.smsImports);
  $$PlanPresetsTableTableManager get planPresets =>
      $$PlanPresetsTableTableManager(_db, _db.planPresets);
}
