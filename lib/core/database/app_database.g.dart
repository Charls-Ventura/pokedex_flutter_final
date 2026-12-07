// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PokemonsTable extends Pokemons
    with TableInfo<$PokemonsTable, PokemonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nationalDexNumberMeta = const VerificationMeta(
    'nationalDexNumber',
  );
  @override
  late final GeneratedColumn<int> nationalDexNumber = GeneratedColumn<int>(
    'national_dex_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _artworkUrlMeta = const VerificationMeta(
    'artworkUrl',
  );
  @override
  late final GeneratedColumn<String> artworkUrl = GeneratedColumn<String>(
    'artwork_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _spriteUrlMeta = const VerificationMeta(
    'spriteUrl',
  );
  @override
  late final GeneratedColumn<String> spriteUrl = GeneratedColumn<String>(
    'sprite_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nationalDexNumber,
    name,
    artworkUrl,
    spriteUrl,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemons';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('national_dex_number')) {
      context.handle(
        _nationalDexNumberMeta,
        nationalDexNumber.isAcceptableOrUnknown(
          data['national_dex_number']!,
          _nationalDexNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nationalDexNumberMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('artwork_url')) {
      context.handle(
        _artworkUrlMeta,
        artworkUrl.isAcceptableOrUnknown(data['artwork_url']!, _artworkUrlMeta),
      );
    }
    if (data.containsKey('sprite_url')) {
      context.handle(
        _spriteUrlMeta,
        spriteUrl.isAcceptableOrUnknown(data['sprite_url']!, _spriteUrlMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PokemonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nationalDexNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}national_dex_number'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      artworkUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_url'],
      ),
      spriteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sprite_url'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $PokemonsTable createAlias(String alias) {
    return $PokemonsTable(attachedDatabase, alias);
  }
}

class PokemonRow extends DataClass implements Insertable<PokemonRow> {
  final int id;
  final int nationalDexNumber;
  final String name;
  final String? artworkUrl;
  final String? spriteUrl;
  final DateTime? updatedAt;
  const PokemonRow({
    required this.id,
    required this.nationalDexNumber,
    required this.name,
    this.artworkUrl,
    this.spriteUrl,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['national_dex_number'] = Variable<int>(nationalDexNumber);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || artworkUrl != null) {
      map['artwork_url'] = Variable<String>(artworkUrl);
    }
    if (!nullToAbsent || spriteUrl != null) {
      map['sprite_url'] = Variable<String>(spriteUrl);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  PokemonsCompanion toCompanion(bool nullToAbsent) {
    return PokemonsCompanion(
      id: Value(id),
      nationalDexNumber: Value(nationalDexNumber),
      name: Value(name),
      artworkUrl: artworkUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkUrl),
      spriteUrl: spriteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(spriteUrl),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory PokemonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonRow(
      id: serializer.fromJson<int>(json['id']),
      nationalDexNumber: serializer.fromJson<int>(json['nationalDexNumber']),
      name: serializer.fromJson<String>(json['name']),
      artworkUrl: serializer.fromJson<String?>(json['artworkUrl']),
      spriteUrl: serializer.fromJson<String?>(json['spriteUrl']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nationalDexNumber': serializer.toJson<int>(nationalDexNumber),
      'name': serializer.toJson<String>(name),
      'artworkUrl': serializer.toJson<String?>(artworkUrl),
      'spriteUrl': serializer.toJson<String?>(spriteUrl),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  PokemonRow copyWith({
    int? id,
    int? nationalDexNumber,
    String? name,
    Value<String?> artworkUrl = const Value.absent(),
    Value<String?> spriteUrl = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => PokemonRow(
    id: id ?? this.id,
    nationalDexNumber: nationalDexNumber ?? this.nationalDexNumber,
    name: name ?? this.name,
    artworkUrl: artworkUrl.present ? artworkUrl.value : this.artworkUrl,
    spriteUrl: spriteUrl.present ? spriteUrl.value : this.spriteUrl,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  PokemonRow copyWithCompanion(PokemonsCompanion data) {
    return PokemonRow(
      id: data.id.present ? data.id.value : this.id,
      nationalDexNumber: data.nationalDexNumber.present
          ? data.nationalDexNumber.value
          : this.nationalDexNumber,
      name: data.name.present ? data.name.value : this.name,
      artworkUrl: data.artworkUrl.present
          ? data.artworkUrl.value
          : this.artworkUrl,
      spriteUrl: data.spriteUrl.present ? data.spriteUrl.value : this.spriteUrl,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonRow(')
          ..write('id: $id, ')
          ..write('nationalDexNumber: $nationalDexNumber, ')
          ..write('name: $name, ')
          ..write('artworkUrl: $artworkUrl, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nationalDexNumber,
    name,
    artworkUrl,
    spriteUrl,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonRow &&
          other.id == this.id &&
          other.nationalDexNumber == this.nationalDexNumber &&
          other.name == this.name &&
          other.artworkUrl == this.artworkUrl &&
          other.spriteUrl == this.spriteUrl &&
          other.updatedAt == this.updatedAt);
}

class PokemonsCompanion extends UpdateCompanion<PokemonRow> {
  final Value<int> id;
  final Value<int> nationalDexNumber;
  final Value<String> name;
  final Value<String?> artworkUrl;
  final Value<String?> spriteUrl;
  final Value<DateTime?> updatedAt;
  const PokemonsCompanion({
    this.id = const Value.absent(),
    this.nationalDexNumber = const Value.absent(),
    this.name = const Value.absent(),
    this.artworkUrl = const Value.absent(),
    this.spriteUrl = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PokemonsCompanion.insert({
    this.id = const Value.absent(),
    required int nationalDexNumber,
    required String name,
    this.artworkUrl = const Value.absent(),
    this.spriteUrl = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : nationalDexNumber = Value(nationalDexNumber),
       name = Value(name);
  static Insertable<PokemonRow> custom({
    Expression<int>? id,
    Expression<int>? nationalDexNumber,
    Expression<String>? name,
    Expression<String>? artworkUrl,
    Expression<String>? spriteUrl,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nationalDexNumber != null) 'national_dex_number': nationalDexNumber,
      if (name != null) 'name': name,
      if (artworkUrl != null) 'artwork_url': artworkUrl,
      if (spriteUrl != null) 'sprite_url': spriteUrl,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PokemonsCompanion copyWith({
    Value<int>? id,
    Value<int>? nationalDexNumber,
    Value<String>? name,
    Value<String?>? artworkUrl,
    Value<String?>? spriteUrl,
    Value<DateTime?>? updatedAt,
  }) {
    return PokemonsCompanion(
      id: id ?? this.id,
      nationalDexNumber: nationalDexNumber ?? this.nationalDexNumber,
      name: name ?? this.name,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      spriteUrl: spriteUrl ?? this.spriteUrl,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nationalDexNumber.present) {
      map['national_dex_number'] = Variable<int>(nationalDexNumber.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (artworkUrl.present) {
      map['artwork_url'] = Variable<String>(artworkUrl.value);
    }
    if (spriteUrl.present) {
      map['sprite_url'] = Variable<String>(spriteUrl.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonsCompanion(')
          ..write('id: $id, ')
          ..write('nationalDexNumber: $nationalDexNumber, ')
          ..write('name: $name, ')
          ..write('artworkUrl: $artworkUrl, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PokemonTypesTable extends PokemonTypes
    with TableInfo<$PokemonTypesTable, PokemonTypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonTypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PokemonTypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonTypeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $PokemonTypesTable createAlias(String alias) {
    return $PokemonTypesTable(attachedDatabase, alias);
  }
}

class PokemonTypeRow extends DataClass implements Insertable<PokemonTypeRow> {
  final int id;
  final String name;
  const PokemonTypeRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  PokemonTypesCompanion toCompanion(bool nullToAbsent) {
    return PokemonTypesCompanion(id: Value(id), name: Value(name));
  }

  factory PokemonTypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonTypeRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  PokemonTypeRow copyWith({int? id, String? name}) =>
      PokemonTypeRow(id: id ?? this.id, name: name ?? this.name);
  PokemonTypeRow copyWithCompanion(PokemonTypesCompanion data) {
    return PokemonTypeRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonTypeRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonTypeRow &&
          other.id == this.id &&
          other.name == this.name);
}

class PokemonTypesCompanion extends UpdateCompanion<PokemonTypeRow> {
  final Value<int> id;
  final Value<String> name;
  const PokemonTypesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  PokemonTypesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<PokemonTypeRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  PokemonTypesCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return PokemonTypesCompanion(id: id ?? this.id, name: name ?? this.name);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonTypesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $PokemonTypeLinksTable extends PokemonTypeLinks
    with TableInfo<$PokemonTypeLinksTable, PokemonTypeLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonTypeLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemons (id)',
    ),
  );
  static const VerificationMeta _typeIdMeta = const VerificationMeta('typeId');
  @override
  late final GeneratedColumn<int> typeId = GeneratedColumn<int>(
    'type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_types (id)',
    ),
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [pokemonId, typeId, slot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_type_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonTypeLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pokemonIdMeta);
    }
    if (data.containsKey('type_id')) {
      context.handle(
        _typeIdMeta,
        typeId.isAcceptableOrUnknown(data['type_id']!, _typeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_typeIdMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pokemonId, typeId};
  @override
  PokemonTypeLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonTypeLink(
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      typeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type_id'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
    );
  }

  @override
  $PokemonTypeLinksTable createAlias(String alias) {
    return $PokemonTypeLinksTable(attachedDatabase, alias);
  }
}

class PokemonTypeLink extends DataClass implements Insertable<PokemonTypeLink> {
  final int pokemonId;
  final int typeId;
  final int slot;
  const PokemonTypeLink({
    required this.pokemonId,
    required this.typeId,
    required this.slot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['type_id'] = Variable<int>(typeId);
    map['slot'] = Variable<int>(slot);
    return map;
  }

  PokemonTypeLinksCompanion toCompanion(bool nullToAbsent) {
    return PokemonTypeLinksCompanion(
      pokemonId: Value(pokemonId),
      typeId: Value(typeId),
      slot: Value(slot),
    );
  }

  factory PokemonTypeLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonTypeLink(
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      typeId: serializer.fromJson<int>(json['typeId']),
      slot: serializer.fromJson<int>(json['slot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pokemonId': serializer.toJson<int>(pokemonId),
      'typeId': serializer.toJson<int>(typeId),
      'slot': serializer.toJson<int>(slot),
    };
  }

  PokemonTypeLink copyWith({int? pokemonId, int? typeId, int? slot}) =>
      PokemonTypeLink(
        pokemonId: pokemonId ?? this.pokemonId,
        typeId: typeId ?? this.typeId,
        slot: slot ?? this.slot,
      );
  PokemonTypeLink copyWithCompanion(PokemonTypeLinksCompanion data) {
    return PokemonTypeLink(
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      typeId: data.typeId.present ? data.typeId.value : this.typeId,
      slot: data.slot.present ? data.slot.value : this.slot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonTypeLink(')
          ..write('pokemonId: $pokemonId, ')
          ..write('typeId: $typeId, ')
          ..write('slot: $slot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(pokemonId, typeId, slot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonTypeLink &&
          other.pokemonId == this.pokemonId &&
          other.typeId == this.typeId &&
          other.slot == this.slot);
}

class PokemonTypeLinksCompanion extends UpdateCompanion<PokemonTypeLink> {
  final Value<int> pokemonId;
  final Value<int> typeId;
  final Value<int> slot;
  final Value<int> rowid;
  const PokemonTypeLinksCompanion({
    this.pokemonId = const Value.absent(),
    this.typeId = const Value.absent(),
    this.slot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PokemonTypeLinksCompanion.insert({
    required int pokemonId,
    required int typeId,
    required int slot,
    this.rowid = const Value.absent(),
  }) : pokemonId = Value(pokemonId),
       typeId = Value(typeId),
       slot = Value(slot);
  static Insertable<PokemonTypeLink> custom({
    Expression<int>? pokemonId,
    Expression<int>? typeId,
    Expression<int>? slot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (typeId != null) 'type_id': typeId,
      if (slot != null) 'slot': slot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PokemonTypeLinksCompanion copyWith({
    Value<int>? pokemonId,
    Value<int>? typeId,
    Value<int>? slot,
    Value<int>? rowid,
  }) {
    return PokemonTypeLinksCompanion(
      pokemonId: pokemonId ?? this.pokemonId,
      typeId: typeId ?? this.typeId,
      slot: slot ?? this.slot,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (typeId.present) {
      map['type_id'] = Variable<int>(typeId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonTypeLinksCompanion(')
          ..write('pokemonId: $pokemonId, ')
          ..write('typeId: $typeId, ')
          ..write('slot: $slot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, Favorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemons (id)',
    ),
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
  List<GeneratedColumn> get $columns => [pokemonId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<Favorite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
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
  Set<GeneratedColumn> get $primaryKey => {pokemonId};
  @override
  Favorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favorite(
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class Favorite extends DataClass implements Insertable<Favorite> {
  final int pokemonId;
  final DateTime createdAt;
  const Favorite({required this.pokemonId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      pokemonId: Value(pokemonId),
      createdAt: Value(createdAt),
    );
  }

  factory Favorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favorite(
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pokemonId': serializer.toJson<int>(pokemonId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Favorite copyWith({int? pokemonId, DateTime? createdAt}) => Favorite(
    pokemonId: pokemonId ?? this.pokemonId,
    createdAt: createdAt ?? this.createdAt,
  );
  Favorite copyWithCompanion(FavoritesCompanion data) {
    return Favorite(
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favorite(')
          ..write('pokemonId: $pokemonId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(pokemonId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favorite &&
          other.pokemonId == this.pokemonId &&
          other.createdAt == this.createdAt);
}

class FavoritesCompanion extends UpdateCompanion<Favorite> {
  final Value<int> pokemonId;
  final Value<DateTime> createdAt;
  const FavoritesCompanion({
    this.pokemonId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FavoritesCompanion.insert({
    this.pokemonId = const Value.absent(),
    required DateTime createdAt,
  }) : createdAt = Value(createdAt);
  static Insertable<Favorite> custom({
    Expression<int>? pokemonId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FavoritesCompanion copyWith({
    Value<int>? pokemonId,
    Value<DateTime>? createdAt,
  }) {
    return FavoritesCompanion(
      pokemonId: pokemonId ?? this.pokemonId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('pokemonId: $pokemonId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncRecordsTable extends SyncRecords
    with TableInfo<$SyncRecordsTable, SyncRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _resourceKeyMeta = const VerificationMeta(
    'resourceKey',
  );
  @override
  late final GeneratedColumn<String> resourceKey = GeneratedColumn<String>(
    'resource_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSuccessAtMeta = const VerificationMeta(
    'lastSuccessAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSuccessAt =
      GeneratedColumn<DateTime>(
        'last_success_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paginationMarkerMeta = const VerificationMeta(
    'paginationMarker',
  );
  @override
  late final GeneratedColumn<String> paginationMarker = GeneratedColumn<String>(
    'pagination_marker',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    resourceKey,
    lastSuccessAt,
    status,
    paginationMarker,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('resource_key')) {
      context.handle(
        _resourceKeyMeta,
        resourceKey.isAcceptableOrUnknown(
          data['resource_key']!,
          _resourceKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resourceKeyMeta);
    }
    if (data.containsKey('last_success_at')) {
      context.handle(
        _lastSuccessAtMeta,
        lastSuccessAt.isAcceptableOrUnknown(
          data['last_success_at']!,
          _lastSuccessAtMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('pagination_marker')) {
      context.handle(
        _paginationMarkerMeta,
        paginationMarker.isAcceptableOrUnknown(
          data['pagination_marker']!,
          _paginationMarkerMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {resourceKey};
  @override
  SyncRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncRecord(
      resourceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resource_key'],
      )!,
      lastSuccessAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_success_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      paginationMarker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pagination_marker'],
      ),
    );
  }

  @override
  $SyncRecordsTable createAlias(String alias) {
    return $SyncRecordsTable(attachedDatabase, alias);
  }
}

class SyncRecord extends DataClass implements Insertable<SyncRecord> {
  final String resourceKey;
  final DateTime? lastSuccessAt;
  final String status;
  final String? paginationMarker;
  const SyncRecord({
    required this.resourceKey,
    this.lastSuccessAt,
    required this.status,
    this.paginationMarker,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['resource_key'] = Variable<String>(resourceKey);
    if (!nullToAbsent || lastSuccessAt != null) {
      map['last_success_at'] = Variable<DateTime>(lastSuccessAt);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || paginationMarker != null) {
      map['pagination_marker'] = Variable<String>(paginationMarker);
    }
    return map;
  }

  SyncRecordsCompanion toCompanion(bool nullToAbsent) {
    return SyncRecordsCompanion(
      resourceKey: Value(resourceKey),
      lastSuccessAt: lastSuccessAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessAt),
      status: Value(status),
      paginationMarker: paginationMarker == null && nullToAbsent
          ? const Value.absent()
          : Value(paginationMarker),
    );
  }

  factory SyncRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncRecord(
      resourceKey: serializer.fromJson<String>(json['resourceKey']),
      lastSuccessAt: serializer.fromJson<DateTime?>(json['lastSuccessAt']),
      status: serializer.fromJson<String>(json['status']),
      paginationMarker: serializer.fromJson<String?>(json['paginationMarker']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'resourceKey': serializer.toJson<String>(resourceKey),
      'lastSuccessAt': serializer.toJson<DateTime?>(lastSuccessAt),
      'status': serializer.toJson<String>(status),
      'paginationMarker': serializer.toJson<String?>(paginationMarker),
    };
  }

  SyncRecord copyWith({
    String? resourceKey,
    Value<DateTime?> lastSuccessAt = const Value.absent(),
    String? status,
    Value<String?> paginationMarker = const Value.absent(),
  }) => SyncRecord(
    resourceKey: resourceKey ?? this.resourceKey,
    lastSuccessAt: lastSuccessAt.present
        ? lastSuccessAt.value
        : this.lastSuccessAt,
    status: status ?? this.status,
    paginationMarker: paginationMarker.present
        ? paginationMarker.value
        : this.paginationMarker,
  );
  SyncRecord copyWithCompanion(SyncRecordsCompanion data) {
    return SyncRecord(
      resourceKey: data.resourceKey.present
          ? data.resourceKey.value
          : this.resourceKey,
      lastSuccessAt: data.lastSuccessAt.present
          ? data.lastSuccessAt.value
          : this.lastSuccessAt,
      status: data.status.present ? data.status.value : this.status,
      paginationMarker: data.paginationMarker.present
          ? data.paginationMarker.value
          : this.paginationMarker,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncRecord(')
          ..write('resourceKey: $resourceKey, ')
          ..write('lastSuccessAt: $lastSuccessAt, ')
          ..write('status: $status, ')
          ..write('paginationMarker: $paginationMarker')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(resourceKey, lastSuccessAt, status, paginationMarker);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncRecord &&
          other.resourceKey == this.resourceKey &&
          other.lastSuccessAt == this.lastSuccessAt &&
          other.status == this.status &&
          other.paginationMarker == this.paginationMarker);
}

class SyncRecordsCompanion extends UpdateCompanion<SyncRecord> {
  final Value<String> resourceKey;
  final Value<DateTime?> lastSuccessAt;
  final Value<String> status;
  final Value<String?> paginationMarker;
  final Value<int> rowid;
  const SyncRecordsCompanion({
    this.resourceKey = const Value.absent(),
    this.lastSuccessAt = const Value.absent(),
    this.status = const Value.absent(),
    this.paginationMarker = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncRecordsCompanion.insert({
    required String resourceKey,
    this.lastSuccessAt = const Value.absent(),
    required String status,
    this.paginationMarker = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : resourceKey = Value(resourceKey),
       status = Value(status);
  static Insertable<SyncRecord> custom({
    Expression<String>? resourceKey,
    Expression<DateTime>? lastSuccessAt,
    Expression<String>? status,
    Expression<String>? paginationMarker,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (resourceKey != null) 'resource_key': resourceKey,
      if (lastSuccessAt != null) 'last_success_at': lastSuccessAt,
      if (status != null) 'status': status,
      if (paginationMarker != null) 'pagination_marker': paginationMarker,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncRecordsCompanion copyWith({
    Value<String>? resourceKey,
    Value<DateTime?>? lastSuccessAt,
    Value<String>? status,
    Value<String?>? paginationMarker,
    Value<int>? rowid,
  }) {
    return SyncRecordsCompanion(
      resourceKey: resourceKey ?? this.resourceKey,
      lastSuccessAt: lastSuccessAt ?? this.lastSuccessAt,
      status: status ?? this.status,
      paginationMarker: paginationMarker ?? this.paginationMarker,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (resourceKey.present) {
      map['resource_key'] = Variable<String>(resourceKey.value);
    }
    if (lastSuccessAt.present) {
      map['last_success_at'] = Variable<DateTime>(lastSuccessAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (paginationMarker.present) {
      map['pagination_marker'] = Variable<String>(paginationMarker.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncRecordsCompanion(')
          ..write('resourceKey: $resourceKey, ')
          ..write('lastSuccessAt: $lastSuccessAt, ')
          ..write('status: $status, ')
          ..write('paginationMarker: $paginationMarker, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PokemonDetailsTable extends PokemonDetails
    with TableInfo<$PokemonDetailsTable, PokemonDetailRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonDetailsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemons (id)',
    ),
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
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<int> weight = GeneratedColumn<int>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hpMeta = const VerificationMeta('hp');
  @override
  late final GeneratedColumn<int> hp = GeneratedColumn<int>(
    'hp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attackMeta = const VerificationMeta('attack');
  @override
  late final GeneratedColumn<int> attack = GeneratedColumn<int>(
    'attack',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defenseMeta = const VerificationMeta(
    'defense',
  );
  @override
  late final GeneratedColumn<int> defense = GeneratedColumn<int>(
    'defense',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _specialAttackMeta = const VerificationMeta(
    'specialAttack',
  );
  @override
  late final GeneratedColumn<int> specialAttack = GeneratedColumn<int>(
    'special_attack',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _specialDefenseMeta = const VerificationMeta(
    'specialDefense',
  );
  @override
  late final GeneratedColumn<int> specialDefense = GeneratedColumn<int>(
    'special_defense',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speedMeta = const VerificationMeta('speed');
  @override
  late final GeneratedColumn<int> speed = GeneratedColumn<int>(
    'speed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shinySpriteUrlMeta = const VerificationMeta(
    'shinySpriteUrl',
  );
  @override
  late final GeneratedColumn<String> shinySpriteUrl = GeneratedColumn<String>(
    'shiny_sprite_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shinyArtworkUrlMeta = const VerificationMeta(
    'shinyArtworkUrl',
  );
  @override
  late final GeneratedColumn<String> shinyArtworkUrl = GeneratedColumn<String>(
    'shiny_artwork_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    pokemonId,
    height,
    weight,
    hp,
    attack,
    defense,
    specialAttack,
    specialDefense,
    speed,
    shinySpriteUrl,
    shinyArtworkUrl,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonDetailRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    } else if (isInserting) {
      context.missing(_weightMeta);
    }
    if (data.containsKey('hp')) {
      context.handle(_hpMeta, hp.isAcceptableOrUnknown(data['hp']!, _hpMeta));
    } else if (isInserting) {
      context.missing(_hpMeta);
    }
    if (data.containsKey('attack')) {
      context.handle(
        _attackMeta,
        attack.isAcceptableOrUnknown(data['attack']!, _attackMeta),
      );
    } else if (isInserting) {
      context.missing(_attackMeta);
    }
    if (data.containsKey('defense')) {
      context.handle(
        _defenseMeta,
        defense.isAcceptableOrUnknown(data['defense']!, _defenseMeta),
      );
    } else if (isInserting) {
      context.missing(_defenseMeta);
    }
    if (data.containsKey('special_attack')) {
      context.handle(
        _specialAttackMeta,
        specialAttack.isAcceptableOrUnknown(
          data['special_attack']!,
          _specialAttackMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_specialAttackMeta);
    }
    if (data.containsKey('special_defense')) {
      context.handle(
        _specialDefenseMeta,
        specialDefense.isAcceptableOrUnknown(
          data['special_defense']!,
          _specialDefenseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_specialDefenseMeta);
    }
    if (data.containsKey('speed')) {
      context.handle(
        _speedMeta,
        speed.isAcceptableOrUnknown(data['speed']!, _speedMeta),
      );
    } else if (isInserting) {
      context.missing(_speedMeta);
    }
    if (data.containsKey('shiny_sprite_url')) {
      context.handle(
        _shinySpriteUrlMeta,
        shinySpriteUrl.isAcceptableOrUnknown(
          data['shiny_sprite_url']!,
          _shinySpriteUrlMeta,
        ),
      );
    }
    if (data.containsKey('shiny_artwork_url')) {
      context.handle(
        _shinyArtworkUrlMeta,
        shinyArtworkUrl.isAcceptableOrUnknown(
          data['shiny_artwork_url']!,
          _shinyArtworkUrlMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {pokemonId};
  @override
  PokemonDetailRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonDetailRow(
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight'],
      )!,
      hp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hp'],
      )!,
      attack: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attack'],
      )!,
      defense: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}defense'],
      )!,
      specialAttack: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}special_attack'],
      )!,
      specialDefense: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}special_defense'],
      )!,
      speed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}speed'],
      )!,
      shinySpriteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shiny_sprite_url'],
      ),
      shinyArtworkUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shiny_artwork_url'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PokemonDetailsTable createAlias(String alias) {
    return $PokemonDetailsTable(attachedDatabase, alias);
  }
}

class PokemonDetailRow extends DataClass
    implements Insertable<PokemonDetailRow> {
  final int pokemonId;
  final int height;
  final int weight;
  final int hp;
  final int attack;
  final int defense;
  final int specialAttack;
  final int specialDefense;
  final int speed;
  final String? shinySpriteUrl;
  final String? shinyArtworkUrl;
  final DateTime updatedAt;
  const PokemonDetailRow({
    required this.pokemonId,
    required this.height,
    required this.weight,
    required this.hp,
    required this.attack,
    required this.defense,
    required this.specialAttack,
    required this.specialDefense,
    required this.speed,
    this.shinySpriteUrl,
    this.shinyArtworkUrl,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['height'] = Variable<int>(height);
    map['weight'] = Variable<int>(weight);
    map['hp'] = Variable<int>(hp);
    map['attack'] = Variable<int>(attack);
    map['defense'] = Variable<int>(defense);
    map['special_attack'] = Variable<int>(specialAttack);
    map['special_defense'] = Variable<int>(specialDefense);
    map['speed'] = Variable<int>(speed);
    if (!nullToAbsent || shinySpriteUrl != null) {
      map['shiny_sprite_url'] = Variable<String>(shinySpriteUrl);
    }
    if (!nullToAbsent || shinyArtworkUrl != null) {
      map['shiny_artwork_url'] = Variable<String>(shinyArtworkUrl);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PokemonDetailsCompanion toCompanion(bool nullToAbsent) {
    return PokemonDetailsCompanion(
      pokemonId: Value(pokemonId),
      height: Value(height),
      weight: Value(weight),
      hp: Value(hp),
      attack: Value(attack),
      defense: Value(defense),
      specialAttack: Value(specialAttack),
      specialDefense: Value(specialDefense),
      speed: Value(speed),
      shinySpriteUrl: shinySpriteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(shinySpriteUrl),
      shinyArtworkUrl: shinyArtworkUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(shinyArtworkUrl),
      updatedAt: Value(updatedAt),
    );
  }

  factory PokemonDetailRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonDetailRow(
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      height: serializer.fromJson<int>(json['height']),
      weight: serializer.fromJson<int>(json['weight']),
      hp: serializer.fromJson<int>(json['hp']),
      attack: serializer.fromJson<int>(json['attack']),
      defense: serializer.fromJson<int>(json['defense']),
      specialAttack: serializer.fromJson<int>(json['specialAttack']),
      specialDefense: serializer.fromJson<int>(json['specialDefense']),
      speed: serializer.fromJson<int>(json['speed']),
      shinySpriteUrl: serializer.fromJson<String?>(json['shinySpriteUrl']),
      shinyArtworkUrl: serializer.fromJson<String?>(json['shinyArtworkUrl']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pokemonId': serializer.toJson<int>(pokemonId),
      'height': serializer.toJson<int>(height),
      'weight': serializer.toJson<int>(weight),
      'hp': serializer.toJson<int>(hp),
      'attack': serializer.toJson<int>(attack),
      'defense': serializer.toJson<int>(defense),
      'specialAttack': serializer.toJson<int>(specialAttack),
      'specialDefense': serializer.toJson<int>(specialDefense),
      'speed': serializer.toJson<int>(speed),
      'shinySpriteUrl': serializer.toJson<String?>(shinySpriteUrl),
      'shinyArtworkUrl': serializer.toJson<String?>(shinyArtworkUrl),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PokemonDetailRow copyWith({
    int? pokemonId,
    int? height,
    int? weight,
    int? hp,
    int? attack,
    int? defense,
    int? specialAttack,
    int? specialDefense,
    int? speed,
    Value<String?> shinySpriteUrl = const Value.absent(),
    Value<String?> shinyArtworkUrl = const Value.absent(),
    DateTime? updatedAt,
  }) => PokemonDetailRow(
    pokemonId: pokemonId ?? this.pokemonId,
    height: height ?? this.height,
    weight: weight ?? this.weight,
    hp: hp ?? this.hp,
    attack: attack ?? this.attack,
    defense: defense ?? this.defense,
    specialAttack: specialAttack ?? this.specialAttack,
    specialDefense: specialDefense ?? this.specialDefense,
    speed: speed ?? this.speed,
    shinySpriteUrl: shinySpriteUrl.present
        ? shinySpriteUrl.value
        : this.shinySpriteUrl,
    shinyArtworkUrl: shinyArtworkUrl.present
        ? shinyArtworkUrl.value
        : this.shinyArtworkUrl,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PokemonDetailRow copyWithCompanion(PokemonDetailsCompanion data) {
    return PokemonDetailRow(
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      height: data.height.present ? data.height.value : this.height,
      weight: data.weight.present ? data.weight.value : this.weight,
      hp: data.hp.present ? data.hp.value : this.hp,
      attack: data.attack.present ? data.attack.value : this.attack,
      defense: data.defense.present ? data.defense.value : this.defense,
      specialAttack: data.specialAttack.present
          ? data.specialAttack.value
          : this.specialAttack,
      specialDefense: data.specialDefense.present
          ? data.specialDefense.value
          : this.specialDefense,
      speed: data.speed.present ? data.speed.value : this.speed,
      shinySpriteUrl: data.shinySpriteUrl.present
          ? data.shinySpriteUrl.value
          : this.shinySpriteUrl,
      shinyArtworkUrl: data.shinyArtworkUrl.present
          ? data.shinyArtworkUrl.value
          : this.shinyArtworkUrl,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonDetailRow(')
          ..write('pokemonId: $pokemonId, ')
          ..write('height: $height, ')
          ..write('weight: $weight, ')
          ..write('hp: $hp, ')
          ..write('attack: $attack, ')
          ..write('defense: $defense, ')
          ..write('specialAttack: $specialAttack, ')
          ..write('specialDefense: $specialDefense, ')
          ..write('speed: $speed, ')
          ..write('shinySpriteUrl: $shinySpriteUrl, ')
          ..write('shinyArtworkUrl: $shinyArtworkUrl, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    pokemonId,
    height,
    weight,
    hp,
    attack,
    defense,
    specialAttack,
    specialDefense,
    speed,
    shinySpriteUrl,
    shinyArtworkUrl,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonDetailRow &&
          other.pokemonId == this.pokemonId &&
          other.height == this.height &&
          other.weight == this.weight &&
          other.hp == this.hp &&
          other.attack == this.attack &&
          other.defense == this.defense &&
          other.specialAttack == this.specialAttack &&
          other.specialDefense == this.specialDefense &&
          other.speed == this.speed &&
          other.shinySpriteUrl == this.shinySpriteUrl &&
          other.shinyArtworkUrl == this.shinyArtworkUrl &&
          other.updatedAt == this.updatedAt);
}

class PokemonDetailsCompanion extends UpdateCompanion<PokemonDetailRow> {
  final Value<int> pokemonId;
  final Value<int> height;
  final Value<int> weight;
  final Value<int> hp;
  final Value<int> attack;
  final Value<int> defense;
  final Value<int> specialAttack;
  final Value<int> specialDefense;
  final Value<int> speed;
  final Value<String?> shinySpriteUrl;
  final Value<String?> shinyArtworkUrl;
  final Value<DateTime> updatedAt;
  const PokemonDetailsCompanion({
    this.pokemonId = const Value.absent(),
    this.height = const Value.absent(),
    this.weight = const Value.absent(),
    this.hp = const Value.absent(),
    this.attack = const Value.absent(),
    this.defense = const Value.absent(),
    this.specialAttack = const Value.absent(),
    this.specialDefense = const Value.absent(),
    this.speed = const Value.absent(),
    this.shinySpriteUrl = const Value.absent(),
    this.shinyArtworkUrl = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PokemonDetailsCompanion.insert({
    this.pokemonId = const Value.absent(),
    required int height,
    required int weight,
    required int hp,
    required int attack,
    required int defense,
    required int specialAttack,
    required int specialDefense,
    required int speed,
    this.shinySpriteUrl = const Value.absent(),
    this.shinyArtworkUrl = const Value.absent(),
    required DateTime updatedAt,
  }) : height = Value(height),
       weight = Value(weight),
       hp = Value(hp),
       attack = Value(attack),
       defense = Value(defense),
       specialAttack = Value(specialAttack),
       specialDefense = Value(specialDefense),
       speed = Value(speed),
       updatedAt = Value(updatedAt);
  static Insertable<PokemonDetailRow> custom({
    Expression<int>? pokemonId,
    Expression<int>? height,
    Expression<int>? weight,
    Expression<int>? hp,
    Expression<int>? attack,
    Expression<int>? defense,
    Expression<int>? specialAttack,
    Expression<int>? specialDefense,
    Expression<int>? speed,
    Expression<String>? shinySpriteUrl,
    Expression<String>? shinyArtworkUrl,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (height != null) 'height': height,
      if (weight != null) 'weight': weight,
      if (hp != null) 'hp': hp,
      if (attack != null) 'attack': attack,
      if (defense != null) 'defense': defense,
      if (specialAttack != null) 'special_attack': specialAttack,
      if (specialDefense != null) 'special_defense': specialDefense,
      if (speed != null) 'speed': speed,
      if (shinySpriteUrl != null) 'shiny_sprite_url': shinySpriteUrl,
      if (shinyArtworkUrl != null) 'shiny_artwork_url': shinyArtworkUrl,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PokemonDetailsCompanion copyWith({
    Value<int>? pokemonId,
    Value<int>? height,
    Value<int>? weight,
    Value<int>? hp,
    Value<int>? attack,
    Value<int>? defense,
    Value<int>? specialAttack,
    Value<int>? specialDefense,
    Value<int>? speed,
    Value<String?>? shinySpriteUrl,
    Value<String?>? shinyArtworkUrl,
    Value<DateTime>? updatedAt,
  }) {
    return PokemonDetailsCompanion(
      pokemonId: pokemonId ?? this.pokemonId,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      hp: hp ?? this.hp,
      attack: attack ?? this.attack,
      defense: defense ?? this.defense,
      specialAttack: specialAttack ?? this.specialAttack,
      specialDefense: specialDefense ?? this.specialDefense,
      speed: speed ?? this.speed,
      shinySpriteUrl: shinySpriteUrl ?? this.shinySpriteUrl,
      shinyArtworkUrl: shinyArtworkUrl ?? this.shinyArtworkUrl,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (weight.present) {
      map['weight'] = Variable<int>(weight.value);
    }
    if (hp.present) {
      map['hp'] = Variable<int>(hp.value);
    }
    if (attack.present) {
      map['attack'] = Variable<int>(attack.value);
    }
    if (defense.present) {
      map['defense'] = Variable<int>(defense.value);
    }
    if (specialAttack.present) {
      map['special_attack'] = Variable<int>(specialAttack.value);
    }
    if (specialDefense.present) {
      map['special_defense'] = Variable<int>(specialDefense.value);
    }
    if (speed.present) {
      map['speed'] = Variable<int>(speed.value);
    }
    if (shinySpriteUrl.present) {
      map['shiny_sprite_url'] = Variable<String>(shinySpriteUrl.value);
    }
    if (shinyArtworkUrl.present) {
      map['shiny_artwork_url'] = Variable<String>(shinyArtworkUrl.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonDetailsCompanion(')
          ..write('pokemonId: $pokemonId, ')
          ..write('height: $height, ')
          ..write('weight: $weight, ')
          ..write('hp: $hp, ')
          ..write('attack: $attack, ')
          ..write('defense: $defense, ')
          ..write('specialAttack: $specialAttack, ')
          ..write('specialDefense: $specialDefense, ')
          ..write('speed: $speed, ')
          ..write('shinySpriteUrl: $shinySpriteUrl, ')
          ..write('shinyArtworkUrl: $shinyArtworkUrl, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AbilitiesTable extends Abilities
    with TableInfo<$AbilitiesTable, AbilityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AbilitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _effectSummaryMeta = const VerificationMeta(
    'effectSummary',
  );
  @override
  late final GeneratedColumn<String> effectSummary = GeneratedColumn<String>(
    'effect_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, effectSummary];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'abilities';
  @override
  VerificationContext validateIntegrity(
    Insertable<AbilityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('effect_summary')) {
      context.handle(
        _effectSummaryMeta,
        effectSummary.isAcceptableOrUnknown(
          data['effect_summary']!,
          _effectSummaryMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AbilityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AbilityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      effectSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effect_summary'],
      ),
    );
  }

  @override
  $AbilitiesTable createAlias(String alias) {
    return $AbilitiesTable(attachedDatabase, alias);
  }
}

class AbilityRow extends DataClass implements Insertable<AbilityRow> {
  final int id;
  final String name;
  final String? effectSummary;
  const AbilityRow({required this.id, required this.name, this.effectSummary});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || effectSummary != null) {
      map['effect_summary'] = Variable<String>(effectSummary);
    }
    return map;
  }

  AbilitiesCompanion toCompanion(bool nullToAbsent) {
    return AbilitiesCompanion(
      id: Value(id),
      name: Value(name),
      effectSummary: effectSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(effectSummary),
    );
  }

  factory AbilityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AbilityRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      effectSummary: serializer.fromJson<String?>(json['effectSummary']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'effectSummary': serializer.toJson<String?>(effectSummary),
    };
  }

  AbilityRow copyWith({
    int? id,
    String? name,
    Value<String?> effectSummary = const Value.absent(),
  }) => AbilityRow(
    id: id ?? this.id,
    name: name ?? this.name,
    effectSummary: effectSummary.present
        ? effectSummary.value
        : this.effectSummary,
  );
  AbilityRow copyWithCompanion(AbilitiesCompanion data) {
    return AbilityRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      effectSummary: data.effectSummary.present
          ? data.effectSummary.value
          : this.effectSummary,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AbilityRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('effectSummary: $effectSummary')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, effectSummary);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AbilityRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.effectSummary == this.effectSummary);
}

class AbilitiesCompanion extends UpdateCompanion<AbilityRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> effectSummary;
  const AbilitiesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.effectSummary = const Value.absent(),
  });
  AbilitiesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.effectSummary = const Value.absent(),
  }) : name = Value(name);
  static Insertable<AbilityRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? effectSummary,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (effectSummary != null) 'effect_summary': effectSummary,
    });
  }

  AbilitiesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? effectSummary,
  }) {
    return AbilitiesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      effectSummary: effectSummary ?? this.effectSummary,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (effectSummary.present) {
      map['effect_summary'] = Variable<String>(effectSummary.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AbilitiesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('effectSummary: $effectSummary')
          ..write(')'))
        .toString();
  }
}

class $PokemonAbilityLinksTable extends PokemonAbilityLinks
    with TableInfo<$PokemonAbilityLinksTable, PokemonAbilityLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonAbilityLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemons (id)',
    ),
  );
  static const VerificationMeta _abilityIdMeta = const VerificationMeta(
    'abilityId',
  );
  @override
  late final GeneratedColumn<int> abilityId = GeneratedColumn<int>(
    'ability_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES abilities (id)',
    ),
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isHiddenMeta = const VerificationMeta(
    'isHidden',
  );
  @override
  late final GeneratedColumn<bool> isHidden = GeneratedColumn<bool>(
    'is_hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_hidden" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [pokemonId, abilityId, slot, isHidden];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_ability_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonAbilityLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pokemonIdMeta);
    }
    if (data.containsKey('ability_id')) {
      context.handle(
        _abilityIdMeta,
        abilityId.isAcceptableOrUnknown(data['ability_id']!, _abilityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_abilityIdMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('is_hidden')) {
      context.handle(
        _isHiddenMeta,
        isHidden.isAcceptableOrUnknown(data['is_hidden']!, _isHiddenMeta),
      );
    } else if (isInserting) {
      context.missing(_isHiddenMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pokemonId, abilityId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {pokemonId, slot},
  ];
  @override
  PokemonAbilityLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonAbilityLinkRow(
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      abilityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ability_id'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      isHidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_hidden'],
      )!,
    );
  }

  @override
  $PokemonAbilityLinksTable createAlias(String alias) {
    return $PokemonAbilityLinksTable(attachedDatabase, alias);
  }
}

class PokemonAbilityLinkRow extends DataClass
    implements Insertable<PokemonAbilityLinkRow> {
  final int pokemonId;
  final int abilityId;
  final int slot;
  final bool isHidden;
  const PokemonAbilityLinkRow({
    required this.pokemonId,
    required this.abilityId,
    required this.slot,
    required this.isHidden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['ability_id'] = Variable<int>(abilityId);
    map['slot'] = Variable<int>(slot);
    map['is_hidden'] = Variable<bool>(isHidden);
    return map;
  }

  PokemonAbilityLinksCompanion toCompanion(bool nullToAbsent) {
    return PokemonAbilityLinksCompanion(
      pokemonId: Value(pokemonId),
      abilityId: Value(abilityId),
      slot: Value(slot),
      isHidden: Value(isHidden),
    );
  }

  factory PokemonAbilityLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonAbilityLinkRow(
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      abilityId: serializer.fromJson<int>(json['abilityId']),
      slot: serializer.fromJson<int>(json['slot']),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pokemonId': serializer.toJson<int>(pokemonId),
      'abilityId': serializer.toJson<int>(abilityId),
      'slot': serializer.toJson<int>(slot),
      'isHidden': serializer.toJson<bool>(isHidden),
    };
  }

  PokemonAbilityLinkRow copyWith({
    int? pokemonId,
    int? abilityId,
    int? slot,
    bool? isHidden,
  }) => PokemonAbilityLinkRow(
    pokemonId: pokemonId ?? this.pokemonId,
    abilityId: abilityId ?? this.abilityId,
    slot: slot ?? this.slot,
    isHidden: isHidden ?? this.isHidden,
  );
  PokemonAbilityLinkRow copyWithCompanion(PokemonAbilityLinksCompanion data) {
    return PokemonAbilityLinkRow(
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      abilityId: data.abilityId.present ? data.abilityId.value : this.abilityId,
      slot: data.slot.present ? data.slot.value : this.slot,
      isHidden: data.isHidden.present ? data.isHidden.value : this.isHidden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonAbilityLinkRow(')
          ..write('pokemonId: $pokemonId, ')
          ..write('abilityId: $abilityId, ')
          ..write('slot: $slot, ')
          ..write('isHidden: $isHidden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(pokemonId, abilityId, slot, isHidden);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonAbilityLinkRow &&
          other.pokemonId == this.pokemonId &&
          other.abilityId == this.abilityId &&
          other.slot == this.slot &&
          other.isHidden == this.isHidden);
}

class PokemonAbilityLinksCompanion
    extends UpdateCompanion<PokemonAbilityLinkRow> {
  final Value<int> pokemonId;
  final Value<int> abilityId;
  final Value<int> slot;
  final Value<bool> isHidden;
  final Value<int> rowid;
  const PokemonAbilityLinksCompanion({
    this.pokemonId = const Value.absent(),
    this.abilityId = const Value.absent(),
    this.slot = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PokemonAbilityLinksCompanion.insert({
    required int pokemonId,
    required int abilityId,
    required int slot,
    required bool isHidden,
    this.rowid = const Value.absent(),
  }) : pokemonId = Value(pokemonId),
       abilityId = Value(abilityId),
       slot = Value(slot),
       isHidden = Value(isHidden);
  static Insertable<PokemonAbilityLinkRow> custom({
    Expression<int>? pokemonId,
    Expression<int>? abilityId,
    Expression<int>? slot,
    Expression<bool>? isHidden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (abilityId != null) 'ability_id': abilityId,
      if (slot != null) 'slot': slot,
      if (isHidden != null) 'is_hidden': isHidden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PokemonAbilityLinksCompanion copyWith({
    Value<int>? pokemonId,
    Value<int>? abilityId,
    Value<int>? slot,
    Value<bool>? isHidden,
    Value<int>? rowid,
  }) {
    return PokemonAbilityLinksCompanion(
      pokemonId: pokemonId ?? this.pokemonId,
      abilityId: abilityId ?? this.abilityId,
      slot: slot ?? this.slot,
      isHidden: isHidden ?? this.isHidden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (abilityId.present) {
      map['ability_id'] = Variable<int>(abilityId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (isHidden.present) {
      map['is_hidden'] = Variable<bool>(isHidden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonAbilityLinksCompanion(')
          ..write('pokemonId: $pokemonId, ')
          ..write('abilityId: $abilityId, ')
          ..write('slot: $slot, ')
          ..write('isHidden: $isHidden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PokemonSpeciesTable extends PokemonSpecies
    with TableInfo<$PokemonSpeciesTable, PokemonSpeciesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonSpeciesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _generationIdMeta = const VerificationMeta(
    'generationId',
  );
  @override
  late final GeneratedColumn<int> generationId = GeneratedColumn<int>(
    'generation_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _evolutionChainIdMeta = const VerificationMeta(
    'evolutionChainId',
  );
  @override
  late final GeneratedColumn<int> evolutionChainId = GeneratedColumn<int>(
    'evolution_chain_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genusMeta = const VerificationMeta('genus');
  @override
  late final GeneratedColumn<String> genus = GeneratedColumn<String>(
    'genus',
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
  static const VerificationMeta _isLegendaryMeta = const VerificationMeta(
    'isLegendary',
  );
  @override
  late final GeneratedColumn<bool> isLegendary = GeneratedColumn<bool>(
    'is_legendary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_legendary" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isMythicalMeta = const VerificationMeta(
    'isMythical',
  );
  @override
  late final GeneratedColumn<bool> isMythical = GeneratedColumn<bool>(
    'is_mythical',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_mythical" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isBabyMeta = const VerificationMeta('isBaby');
  @override
  late final GeneratedColumn<bool> isBaby = GeneratedColumn<bool>(
    'is_baby',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_baby" IN (0, 1))',
    ),
  );
  static const VerificationMeta _genderRateMeta = const VerificationMeta(
    'genderRate',
  );
  @override
  late final GeneratedColumn<int> genderRate = GeneratedColumn<int>(
    'gender_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hatchCounterMeta = const VerificationMeta(
    'hatchCounter',
  );
  @override
  late final GeneratedColumn<int> hatchCounter = GeneratedColumn<int>(
    'hatch_counter',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    generationId,
    evolutionChainId,
    genus,
    description,
    isLegendary,
    isMythical,
    isBaby,
    genderRate,
    hatchCounter,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_species';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonSpeciesRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('generation_id')) {
      context.handle(
        _generationIdMeta,
        generationId.isAcceptableOrUnknown(
          data['generation_id']!,
          _generationIdMeta,
        ),
      );
    }
    if (data.containsKey('evolution_chain_id')) {
      context.handle(
        _evolutionChainIdMeta,
        evolutionChainId.isAcceptableOrUnknown(
          data['evolution_chain_id']!,
          _evolutionChainIdMeta,
        ),
      );
    }
    if (data.containsKey('genus')) {
      context.handle(
        _genusMeta,
        genus.isAcceptableOrUnknown(data['genus']!, _genusMeta),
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
    if (data.containsKey('is_legendary')) {
      context.handle(
        _isLegendaryMeta,
        isLegendary.isAcceptableOrUnknown(
          data['is_legendary']!,
          _isLegendaryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isLegendaryMeta);
    }
    if (data.containsKey('is_mythical')) {
      context.handle(
        _isMythicalMeta,
        isMythical.isAcceptableOrUnknown(data['is_mythical']!, _isMythicalMeta),
      );
    } else if (isInserting) {
      context.missing(_isMythicalMeta);
    }
    if (data.containsKey('is_baby')) {
      context.handle(
        _isBabyMeta,
        isBaby.isAcceptableOrUnknown(data['is_baby']!, _isBabyMeta),
      );
    } else if (isInserting) {
      context.missing(_isBabyMeta);
    }
    if (data.containsKey('gender_rate')) {
      context.handle(
        _genderRateMeta,
        genderRate.isAcceptableOrUnknown(data['gender_rate']!, _genderRateMeta),
      );
    }
    if (data.containsKey('hatch_counter')) {
      context.handle(
        _hatchCounterMeta,
        hatchCounter.isAcceptableOrUnknown(
          data['hatch_counter']!,
          _hatchCounterMeta,
        ),
      );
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
  PokemonSpeciesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonSpeciesRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      generationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generation_id'],
      ),
      evolutionChainId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}evolution_chain_id'],
      ),
      genus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genus'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      isLegendary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_legendary'],
      )!,
      isMythical: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_mythical'],
      )!,
      isBaby: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_baby'],
      )!,
      genderRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gender_rate'],
      ),
      hatchCounter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hatch_counter'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PokemonSpeciesTable createAlias(String alias) {
    return $PokemonSpeciesTable(attachedDatabase, alias);
  }
}

class PokemonSpeciesRow extends DataClass
    implements Insertable<PokemonSpeciesRow> {
  final int id;
  final String name;
  final int? generationId;
  final int? evolutionChainId;
  final String? genus;
  final String? description;
  final bool isLegendary;
  final bool isMythical;
  final bool isBaby;
  final int? genderRate;
  final int? hatchCounter;
  final DateTime updatedAt;
  const PokemonSpeciesRow({
    required this.id,
    required this.name,
    this.generationId,
    this.evolutionChainId,
    this.genus,
    this.description,
    required this.isLegendary,
    required this.isMythical,
    required this.isBaby,
    this.genderRate,
    this.hatchCounter,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || generationId != null) {
      map['generation_id'] = Variable<int>(generationId);
    }
    if (!nullToAbsent || evolutionChainId != null) {
      map['evolution_chain_id'] = Variable<int>(evolutionChainId);
    }
    if (!nullToAbsent || genus != null) {
      map['genus'] = Variable<String>(genus);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['is_legendary'] = Variable<bool>(isLegendary);
    map['is_mythical'] = Variable<bool>(isMythical);
    map['is_baby'] = Variable<bool>(isBaby);
    if (!nullToAbsent || genderRate != null) {
      map['gender_rate'] = Variable<int>(genderRate);
    }
    if (!nullToAbsent || hatchCounter != null) {
      map['hatch_counter'] = Variable<int>(hatchCounter);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PokemonSpeciesCompanion toCompanion(bool nullToAbsent) {
    return PokemonSpeciesCompanion(
      id: Value(id),
      name: Value(name),
      generationId: generationId == null && nullToAbsent
          ? const Value.absent()
          : Value(generationId),
      evolutionChainId: evolutionChainId == null && nullToAbsent
          ? const Value.absent()
          : Value(evolutionChainId),
      genus: genus == null && nullToAbsent
          ? const Value.absent()
          : Value(genus),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      isLegendary: Value(isLegendary),
      isMythical: Value(isMythical),
      isBaby: Value(isBaby),
      genderRate: genderRate == null && nullToAbsent
          ? const Value.absent()
          : Value(genderRate),
      hatchCounter: hatchCounter == null && nullToAbsent
          ? const Value.absent()
          : Value(hatchCounter),
      updatedAt: Value(updatedAt),
    );
  }

  factory PokemonSpeciesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonSpeciesRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      generationId: serializer.fromJson<int?>(json['generationId']),
      evolutionChainId: serializer.fromJson<int?>(json['evolutionChainId']),
      genus: serializer.fromJson<String?>(json['genus']),
      description: serializer.fromJson<String?>(json['description']),
      isLegendary: serializer.fromJson<bool>(json['isLegendary']),
      isMythical: serializer.fromJson<bool>(json['isMythical']),
      isBaby: serializer.fromJson<bool>(json['isBaby']),
      genderRate: serializer.fromJson<int?>(json['genderRate']),
      hatchCounter: serializer.fromJson<int?>(json['hatchCounter']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'generationId': serializer.toJson<int?>(generationId),
      'evolutionChainId': serializer.toJson<int?>(evolutionChainId),
      'genus': serializer.toJson<String?>(genus),
      'description': serializer.toJson<String?>(description),
      'isLegendary': serializer.toJson<bool>(isLegendary),
      'isMythical': serializer.toJson<bool>(isMythical),
      'isBaby': serializer.toJson<bool>(isBaby),
      'genderRate': serializer.toJson<int?>(genderRate),
      'hatchCounter': serializer.toJson<int?>(hatchCounter),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PokemonSpeciesRow copyWith({
    int? id,
    String? name,
    Value<int?> generationId = const Value.absent(),
    Value<int?> evolutionChainId = const Value.absent(),
    Value<String?> genus = const Value.absent(),
    Value<String?> description = const Value.absent(),
    bool? isLegendary,
    bool? isMythical,
    bool? isBaby,
    Value<int?> genderRate = const Value.absent(),
    Value<int?> hatchCounter = const Value.absent(),
    DateTime? updatedAt,
  }) => PokemonSpeciesRow(
    id: id ?? this.id,
    name: name ?? this.name,
    generationId: generationId.present ? generationId.value : this.generationId,
    evolutionChainId: evolutionChainId.present
        ? evolutionChainId.value
        : this.evolutionChainId,
    genus: genus.present ? genus.value : this.genus,
    description: description.present ? description.value : this.description,
    isLegendary: isLegendary ?? this.isLegendary,
    isMythical: isMythical ?? this.isMythical,
    isBaby: isBaby ?? this.isBaby,
    genderRate: genderRate.present ? genderRate.value : this.genderRate,
    hatchCounter: hatchCounter.present ? hatchCounter.value : this.hatchCounter,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PokemonSpeciesRow copyWithCompanion(PokemonSpeciesCompanion data) {
    return PokemonSpeciesRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      generationId: data.generationId.present
          ? data.generationId.value
          : this.generationId,
      evolutionChainId: data.evolutionChainId.present
          ? data.evolutionChainId.value
          : this.evolutionChainId,
      genus: data.genus.present ? data.genus.value : this.genus,
      description: data.description.present
          ? data.description.value
          : this.description,
      isLegendary: data.isLegendary.present
          ? data.isLegendary.value
          : this.isLegendary,
      isMythical: data.isMythical.present
          ? data.isMythical.value
          : this.isMythical,
      isBaby: data.isBaby.present ? data.isBaby.value : this.isBaby,
      genderRate: data.genderRate.present
          ? data.genderRate.value
          : this.genderRate,
      hatchCounter: data.hatchCounter.present
          ? data.hatchCounter.value
          : this.hatchCounter,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonSpeciesRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('generationId: $generationId, ')
          ..write('evolutionChainId: $evolutionChainId, ')
          ..write('genus: $genus, ')
          ..write('description: $description, ')
          ..write('isLegendary: $isLegendary, ')
          ..write('isMythical: $isMythical, ')
          ..write('isBaby: $isBaby, ')
          ..write('genderRate: $genderRate, ')
          ..write('hatchCounter: $hatchCounter, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    generationId,
    evolutionChainId,
    genus,
    description,
    isLegendary,
    isMythical,
    isBaby,
    genderRate,
    hatchCounter,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonSpeciesRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.generationId == this.generationId &&
          other.evolutionChainId == this.evolutionChainId &&
          other.genus == this.genus &&
          other.description == this.description &&
          other.isLegendary == this.isLegendary &&
          other.isMythical == this.isMythical &&
          other.isBaby == this.isBaby &&
          other.genderRate == this.genderRate &&
          other.hatchCounter == this.hatchCounter &&
          other.updatedAt == this.updatedAt);
}

class PokemonSpeciesCompanion extends UpdateCompanion<PokemonSpeciesRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int?> generationId;
  final Value<int?> evolutionChainId;
  final Value<String?> genus;
  final Value<String?> description;
  final Value<bool> isLegendary;
  final Value<bool> isMythical;
  final Value<bool> isBaby;
  final Value<int?> genderRate;
  final Value<int?> hatchCounter;
  final Value<DateTime> updatedAt;
  const PokemonSpeciesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.generationId = const Value.absent(),
    this.evolutionChainId = const Value.absent(),
    this.genus = const Value.absent(),
    this.description = const Value.absent(),
    this.isLegendary = const Value.absent(),
    this.isMythical = const Value.absent(),
    this.isBaby = const Value.absent(),
    this.genderRate = const Value.absent(),
    this.hatchCounter = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PokemonSpeciesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.generationId = const Value.absent(),
    this.evolutionChainId = const Value.absent(),
    this.genus = const Value.absent(),
    this.description = const Value.absent(),
    required bool isLegendary,
    required bool isMythical,
    required bool isBaby,
    this.genderRate = const Value.absent(),
    this.hatchCounter = const Value.absent(),
    required DateTime updatedAt,
  }) : name = Value(name),
       isLegendary = Value(isLegendary),
       isMythical = Value(isMythical),
       isBaby = Value(isBaby),
       updatedAt = Value(updatedAt);
  static Insertable<PokemonSpeciesRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? generationId,
    Expression<int>? evolutionChainId,
    Expression<String>? genus,
    Expression<String>? description,
    Expression<bool>? isLegendary,
    Expression<bool>? isMythical,
    Expression<bool>? isBaby,
    Expression<int>? genderRate,
    Expression<int>? hatchCounter,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (generationId != null) 'generation_id': generationId,
      if (evolutionChainId != null) 'evolution_chain_id': evolutionChainId,
      if (genus != null) 'genus': genus,
      if (description != null) 'description': description,
      if (isLegendary != null) 'is_legendary': isLegendary,
      if (isMythical != null) 'is_mythical': isMythical,
      if (isBaby != null) 'is_baby': isBaby,
      if (genderRate != null) 'gender_rate': genderRate,
      if (hatchCounter != null) 'hatch_counter': hatchCounter,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PokemonSpeciesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int?>? generationId,
    Value<int?>? evolutionChainId,
    Value<String?>? genus,
    Value<String?>? description,
    Value<bool>? isLegendary,
    Value<bool>? isMythical,
    Value<bool>? isBaby,
    Value<int?>? genderRate,
    Value<int?>? hatchCounter,
    Value<DateTime>? updatedAt,
  }) {
    return PokemonSpeciesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      generationId: generationId ?? this.generationId,
      evolutionChainId: evolutionChainId ?? this.evolutionChainId,
      genus: genus ?? this.genus,
      description: description ?? this.description,
      isLegendary: isLegendary ?? this.isLegendary,
      isMythical: isMythical ?? this.isMythical,
      isBaby: isBaby ?? this.isBaby,
      genderRate: genderRate ?? this.genderRate,
      hatchCounter: hatchCounter ?? this.hatchCounter,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (generationId.present) {
      map['generation_id'] = Variable<int>(generationId.value);
    }
    if (evolutionChainId.present) {
      map['evolution_chain_id'] = Variable<int>(evolutionChainId.value);
    }
    if (genus.present) {
      map['genus'] = Variable<String>(genus.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isLegendary.present) {
      map['is_legendary'] = Variable<bool>(isLegendary.value);
    }
    if (isMythical.present) {
      map['is_mythical'] = Variable<bool>(isMythical.value);
    }
    if (isBaby.present) {
      map['is_baby'] = Variable<bool>(isBaby.value);
    }
    if (genderRate.present) {
      map['gender_rate'] = Variable<int>(genderRate.value);
    }
    if (hatchCounter.present) {
      map['hatch_counter'] = Variable<int>(hatchCounter.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonSpeciesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('generationId: $generationId, ')
          ..write('evolutionChainId: $evolutionChainId, ')
          ..write('genus: $genus, ')
          ..write('description: $description, ')
          ..write('isLegendary: $isLegendary, ')
          ..write('isMythical: $isMythical, ')
          ..write('isBaby: $isBaby, ')
          ..write('genderRate: $genderRate, ')
          ..write('hatchCounter: $hatchCounter, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $EggGroupsTable extends EggGroups
    with TableInfo<$EggGroupsTable, EggGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EggGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'egg_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<EggGroupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EggGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EggGroupRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $EggGroupsTable createAlias(String alias) {
    return $EggGroupsTable(attachedDatabase, alias);
  }
}

class EggGroupRow extends DataClass implements Insertable<EggGroupRow> {
  final int id;
  final String name;
  const EggGroupRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  EggGroupsCompanion toCompanion(bool nullToAbsent) {
    return EggGroupsCompanion(id: Value(id), name: Value(name));
  }

  factory EggGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EggGroupRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  EggGroupRow copyWith({int? id, String? name}) =>
      EggGroupRow(id: id ?? this.id, name: name ?? this.name);
  EggGroupRow copyWithCompanion(EggGroupsCompanion data) {
    return EggGroupRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EggGroupRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EggGroupRow && other.id == this.id && other.name == this.name);
}

class EggGroupsCompanion extends UpdateCompanion<EggGroupRow> {
  final Value<int> id;
  final Value<String> name;
  const EggGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  EggGroupsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<EggGroupRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  EggGroupsCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return EggGroupsCompanion(id: id ?? this.id, name: name ?? this.name);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EggGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $SpeciesEggGroupLinksTable extends SpeciesEggGroupLinks
    with TableInfo<$SpeciesEggGroupLinksTable, SpeciesEggGroupLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpeciesEggGroupLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _speciesIdMeta = const VerificationMeta(
    'speciesId',
  );
  @override
  late final GeneratedColumn<int> speciesId = GeneratedColumn<int>(
    'species_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_species (id)',
    ),
  );
  static const VerificationMeta _eggGroupIdMeta = const VerificationMeta(
    'eggGroupId',
  );
  @override
  late final GeneratedColumn<int> eggGroupId = GeneratedColumn<int>(
    'egg_group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES egg_groups (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [speciesId, eggGroupId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'species_egg_group_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpeciesEggGroupLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('species_id')) {
      context.handle(
        _speciesIdMeta,
        speciesId.isAcceptableOrUnknown(data['species_id']!, _speciesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesIdMeta);
    }
    if (data.containsKey('egg_group_id')) {
      context.handle(
        _eggGroupIdMeta,
        eggGroupId.isAcceptableOrUnknown(
          data['egg_group_id']!,
          _eggGroupIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_eggGroupIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {speciesId, eggGroupId};
  @override
  SpeciesEggGroupLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpeciesEggGroupLinkRow(
      speciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}species_id'],
      )!,
      eggGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}egg_group_id'],
      )!,
    );
  }

  @override
  $SpeciesEggGroupLinksTable createAlias(String alias) {
    return $SpeciesEggGroupLinksTable(attachedDatabase, alias);
  }
}

class SpeciesEggGroupLinkRow extends DataClass
    implements Insertable<SpeciesEggGroupLinkRow> {
  final int speciesId;
  final int eggGroupId;
  const SpeciesEggGroupLinkRow({
    required this.speciesId,
    required this.eggGroupId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['species_id'] = Variable<int>(speciesId);
    map['egg_group_id'] = Variable<int>(eggGroupId);
    return map;
  }

  SpeciesEggGroupLinksCompanion toCompanion(bool nullToAbsent) {
    return SpeciesEggGroupLinksCompanion(
      speciesId: Value(speciesId),
      eggGroupId: Value(eggGroupId),
    );
  }

  factory SpeciesEggGroupLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpeciesEggGroupLinkRow(
      speciesId: serializer.fromJson<int>(json['speciesId']),
      eggGroupId: serializer.fromJson<int>(json['eggGroupId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'speciesId': serializer.toJson<int>(speciesId),
      'eggGroupId': serializer.toJson<int>(eggGroupId),
    };
  }

  SpeciesEggGroupLinkRow copyWith({int? speciesId, int? eggGroupId}) =>
      SpeciesEggGroupLinkRow(
        speciesId: speciesId ?? this.speciesId,
        eggGroupId: eggGroupId ?? this.eggGroupId,
      );
  SpeciesEggGroupLinkRow copyWithCompanion(SpeciesEggGroupLinksCompanion data) {
    return SpeciesEggGroupLinkRow(
      speciesId: data.speciesId.present ? data.speciesId.value : this.speciesId,
      eggGroupId: data.eggGroupId.present
          ? data.eggGroupId.value
          : this.eggGroupId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpeciesEggGroupLinkRow(')
          ..write('speciesId: $speciesId, ')
          ..write('eggGroupId: $eggGroupId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(speciesId, eggGroupId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpeciesEggGroupLinkRow &&
          other.speciesId == this.speciesId &&
          other.eggGroupId == this.eggGroupId);
}

class SpeciesEggGroupLinksCompanion
    extends UpdateCompanion<SpeciesEggGroupLinkRow> {
  final Value<int> speciesId;
  final Value<int> eggGroupId;
  final Value<int> rowid;
  const SpeciesEggGroupLinksCompanion({
    this.speciesId = const Value.absent(),
    this.eggGroupId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpeciesEggGroupLinksCompanion.insert({
    required int speciesId,
    required int eggGroupId,
    this.rowid = const Value.absent(),
  }) : speciesId = Value(speciesId),
       eggGroupId = Value(eggGroupId);
  static Insertable<SpeciesEggGroupLinkRow> custom({
    Expression<int>? speciesId,
    Expression<int>? eggGroupId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (speciesId != null) 'species_id': speciesId,
      if (eggGroupId != null) 'egg_group_id': eggGroupId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpeciesEggGroupLinksCompanion copyWith({
    Value<int>? speciesId,
    Value<int>? eggGroupId,
    Value<int>? rowid,
  }) {
    return SpeciesEggGroupLinksCompanion(
      speciesId: speciesId ?? this.speciesId,
      eggGroupId: eggGroupId ?? this.eggGroupId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (speciesId.present) {
      map['species_id'] = Variable<int>(speciesId.value);
    }
    if (eggGroupId.present) {
      map['egg_group_id'] = Variable<int>(eggGroupId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpeciesEggGroupLinksCompanion(')
          ..write('speciesId: $speciesId, ')
          ..write('eggGroupId: $eggGroupId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PokemonEvolutionsTable extends PokemonEvolutions
    with TableInfo<$PokemonEvolutionsTable, PokemonEvolutionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonEvolutionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fromSpeciesIdMeta = const VerificationMeta(
    'fromSpeciesId',
  );
  @override
  late final GeneratedColumn<int> fromSpeciesId = GeneratedColumn<int>(
    'from_species_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_species (id)',
    ),
  );
  static const VerificationMeta _toSpeciesIdMeta = const VerificationMeta(
    'toSpeciesId',
  );
  @override
  late final GeneratedColumn<int> toSpeciesId = GeneratedColumn<int>(
    'to_species_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_species (id)',
    ),
  );
  static const VerificationMeta _triggerMeta = const VerificationMeta(
    'trigger',
  );
  @override
  late final GeneratedColumn<String> trigger = GeneratedColumn<String>(
    'trigger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minimumLevelMeta = const VerificationMeta(
    'minimumLevel',
  );
  @override
  late final GeneratedColumn<int> minimumLevel = GeneratedColumn<int>(
    'minimum_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heldItemMeta = const VerificationMeta(
    'heldItem',
  );
  @override
  late final GeneratedColumn<String> heldItem = GeneratedColumn<String>(
    'held_item',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeOfDayMeta = const VerificationMeta(
    'timeOfDay',
  );
  @override
  late final GeneratedColumn<String> timeOfDay = GeneratedColumn<String>(
    'time_of_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minimumHappinessMeta = const VerificationMeta(
    'minimumHappiness',
  );
  @override
  late final GeneratedColumn<int> minimumHappiness = GeneratedColumn<int>(
    'minimum_happiness',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minimumAffectionMeta = const VerificationMeta(
    'minimumAffection',
  );
  @override
  late final GeneratedColumn<int> minimumAffection = GeneratedColumn<int>(
    'minimum_affection',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minimumBeautyMeta = const VerificationMeta(
    'minimumBeauty',
  );
  @override
  late final GeneratedColumn<int> minimumBeauty = GeneratedColumn<int>(
    'minimum_beauty',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _knownMoveMeta = const VerificationMeta(
    'knownMove',
  );
  @override
  late final GeneratedColumn<String> knownMove = GeneratedColumn<String>(
    'known_move',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _knownMoveTypeMeta = const VerificationMeta(
    'knownMoveType',
  );
  @override
  late final GeneratedColumn<String> knownMoveType = GeneratedColumn<String>(
    'known_move_type',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tradeSpeciesMeta = const VerificationMeta(
    'tradeSpecies',
  );
  @override
  late final GeneratedColumn<String> tradeSpecies = GeneratedColumn<String>(
    'trade_species',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partySpeciesMeta = const VerificationMeta(
    'partySpecies',
  );
  @override
  late final GeneratedColumn<String> partySpecies = GeneratedColumn<String>(
    'party_species',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partyTypeMeta = const VerificationMeta(
    'partyType',
  );
  @override
  late final GeneratedColumn<String> partyType = GeneratedColumn<String>(
    'party_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _relativePhysicalStatsMeta =
      const VerificationMeta('relativePhysicalStats');
  @override
  late final GeneratedColumn<int> relativePhysicalStats = GeneratedColumn<int>(
    'relative_physical_stats',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _needsOverworldRainMeta =
      const VerificationMeta('needsOverworldRain');
  @override
  late final GeneratedColumn<bool> needsOverworldRain = GeneratedColumn<bool>(
    'needs_overworld_rain',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_overworld_rain" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _turnUpsideDownMeta = const VerificationMeta(
    'turnUpsideDown',
  );
  @override
  late final GeneratedColumn<bool> turnUpsideDown = GeneratedColumn<bool>(
    'turn_upside_down',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("turn_upside_down" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fromSpeciesId,
    toSpeciesId,
    trigger,
    minimumLevel,
    item,
    heldItem,
    timeOfDay,
    minimumHappiness,
    minimumAffection,
    minimumBeauty,
    knownMove,
    knownMoveType,
    location,
    gender,
    tradeSpecies,
    partySpecies,
    partyType,
    relativePhysicalStats,
    needsOverworldRain,
    turnUpsideDown,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_evolutions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonEvolutionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('from_species_id')) {
      context.handle(
        _fromSpeciesIdMeta,
        fromSpeciesId.isAcceptableOrUnknown(
          data['from_species_id']!,
          _fromSpeciesIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromSpeciesIdMeta);
    }
    if (data.containsKey('to_species_id')) {
      context.handle(
        _toSpeciesIdMeta,
        toSpeciesId.isAcceptableOrUnknown(
          data['to_species_id']!,
          _toSpeciesIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_toSpeciesIdMeta);
    }
    if (data.containsKey('trigger')) {
      context.handle(
        _triggerMeta,
        trigger.isAcceptableOrUnknown(data['trigger']!, _triggerMeta),
      );
    } else if (isInserting) {
      context.missing(_triggerMeta);
    }
    if (data.containsKey('minimum_level')) {
      context.handle(
        _minimumLevelMeta,
        minimumLevel.isAcceptableOrUnknown(
          data['minimum_level']!,
          _minimumLevelMeta,
        ),
      );
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    }
    if (data.containsKey('held_item')) {
      context.handle(
        _heldItemMeta,
        heldItem.isAcceptableOrUnknown(data['held_item']!, _heldItemMeta),
      );
    }
    if (data.containsKey('time_of_day')) {
      context.handle(
        _timeOfDayMeta,
        timeOfDay.isAcceptableOrUnknown(data['time_of_day']!, _timeOfDayMeta),
      );
    }
    if (data.containsKey('minimum_happiness')) {
      context.handle(
        _minimumHappinessMeta,
        minimumHappiness.isAcceptableOrUnknown(
          data['minimum_happiness']!,
          _minimumHappinessMeta,
        ),
      );
    }
    if (data.containsKey('minimum_affection')) {
      context.handle(
        _minimumAffectionMeta,
        minimumAffection.isAcceptableOrUnknown(
          data['minimum_affection']!,
          _minimumAffectionMeta,
        ),
      );
    }
    if (data.containsKey('minimum_beauty')) {
      context.handle(
        _minimumBeautyMeta,
        minimumBeauty.isAcceptableOrUnknown(
          data['minimum_beauty']!,
          _minimumBeautyMeta,
        ),
      );
    }
    if (data.containsKey('known_move')) {
      context.handle(
        _knownMoveMeta,
        knownMove.isAcceptableOrUnknown(data['known_move']!, _knownMoveMeta),
      );
    }
    if (data.containsKey('known_move_type')) {
      context.handle(
        _knownMoveTypeMeta,
        knownMoveType.isAcceptableOrUnknown(
          data['known_move_type']!,
          _knownMoveTypeMeta,
        ),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('trade_species')) {
      context.handle(
        _tradeSpeciesMeta,
        tradeSpecies.isAcceptableOrUnknown(
          data['trade_species']!,
          _tradeSpeciesMeta,
        ),
      );
    }
    if (data.containsKey('party_species')) {
      context.handle(
        _partySpeciesMeta,
        partySpecies.isAcceptableOrUnknown(
          data['party_species']!,
          _partySpeciesMeta,
        ),
      );
    }
    if (data.containsKey('party_type')) {
      context.handle(
        _partyTypeMeta,
        partyType.isAcceptableOrUnknown(data['party_type']!, _partyTypeMeta),
      );
    }
    if (data.containsKey('relative_physical_stats')) {
      context.handle(
        _relativePhysicalStatsMeta,
        relativePhysicalStats.isAcceptableOrUnknown(
          data['relative_physical_stats']!,
          _relativePhysicalStatsMeta,
        ),
      );
    }
    if (data.containsKey('needs_overworld_rain')) {
      context.handle(
        _needsOverworldRainMeta,
        needsOverworldRain.isAcceptableOrUnknown(
          data['needs_overworld_rain']!,
          _needsOverworldRainMeta,
        ),
      );
    }
    if (data.containsKey('turn_upside_down')) {
      context.handle(
        _turnUpsideDownMeta,
        turnUpsideDown.isAcceptableOrUnknown(
          data['turn_upside_down']!,
          _turnUpsideDownMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PokemonEvolutionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonEvolutionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fromSpeciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_species_id'],
      )!,
      toSpeciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_species_id'],
      )!,
      trigger: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger'],
      )!,
      minimumLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minimum_level'],
      ),
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      ),
      heldItem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}held_item'],
      ),
      timeOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_of_day'],
      ),
      minimumHappiness: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minimum_happiness'],
      ),
      minimumAffection: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minimum_affection'],
      ),
      minimumBeauty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minimum_beauty'],
      ),
      knownMove: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}known_move'],
      ),
      knownMoveType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}known_move_type'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      tradeSpecies: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trade_species'],
      ),
      partySpecies: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}party_species'],
      ),
      partyType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}party_type'],
      ),
      relativePhysicalStats: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}relative_physical_stats'],
      ),
      needsOverworldRain: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_overworld_rain'],
      )!,
      turnUpsideDown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}turn_upside_down'],
      )!,
    );
  }

  @override
  $PokemonEvolutionsTable createAlias(String alias) {
    return $PokemonEvolutionsTable(attachedDatabase, alias);
  }
}

class PokemonEvolutionRow extends DataClass
    implements Insertable<PokemonEvolutionRow> {
  final int id;
  final int fromSpeciesId;
  final int toSpeciesId;
  final String trigger;
  final int? minimumLevel;
  final String? item;
  final String? heldItem;
  final String? timeOfDay;
  final int? minimumHappiness;
  final int? minimumAffection;
  final int? minimumBeauty;
  final String? knownMove;
  final String? knownMoveType;
  final String? location;
  final String? gender;
  final String? tradeSpecies;
  final String? partySpecies;
  final String? partyType;
  final int? relativePhysicalStats;
  final bool needsOverworldRain;
  final bool turnUpsideDown;
  const PokemonEvolutionRow({
    required this.id,
    required this.fromSpeciesId,
    required this.toSpeciesId,
    required this.trigger,
    this.minimumLevel,
    this.item,
    this.heldItem,
    this.timeOfDay,
    this.minimumHappiness,
    this.minimumAffection,
    this.minimumBeauty,
    this.knownMove,
    this.knownMoveType,
    this.location,
    this.gender,
    this.tradeSpecies,
    this.partySpecies,
    this.partyType,
    this.relativePhysicalStats,
    required this.needsOverworldRain,
    required this.turnUpsideDown,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['from_species_id'] = Variable<int>(fromSpeciesId);
    map['to_species_id'] = Variable<int>(toSpeciesId);
    map['trigger'] = Variable<String>(trigger);
    if (!nullToAbsent || minimumLevel != null) {
      map['minimum_level'] = Variable<int>(minimumLevel);
    }
    if (!nullToAbsent || item != null) {
      map['item'] = Variable<String>(item);
    }
    if (!nullToAbsent || heldItem != null) {
      map['held_item'] = Variable<String>(heldItem);
    }
    if (!nullToAbsent || timeOfDay != null) {
      map['time_of_day'] = Variable<String>(timeOfDay);
    }
    if (!nullToAbsent || minimumHappiness != null) {
      map['minimum_happiness'] = Variable<int>(minimumHappiness);
    }
    if (!nullToAbsent || minimumAffection != null) {
      map['minimum_affection'] = Variable<int>(minimumAffection);
    }
    if (!nullToAbsent || minimumBeauty != null) {
      map['minimum_beauty'] = Variable<int>(minimumBeauty);
    }
    if (!nullToAbsent || knownMove != null) {
      map['known_move'] = Variable<String>(knownMove);
    }
    if (!nullToAbsent || knownMoveType != null) {
      map['known_move_type'] = Variable<String>(knownMoveType);
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || tradeSpecies != null) {
      map['trade_species'] = Variable<String>(tradeSpecies);
    }
    if (!nullToAbsent || partySpecies != null) {
      map['party_species'] = Variable<String>(partySpecies);
    }
    if (!nullToAbsent || partyType != null) {
      map['party_type'] = Variable<String>(partyType);
    }
    if (!nullToAbsent || relativePhysicalStats != null) {
      map['relative_physical_stats'] = Variable<int>(relativePhysicalStats);
    }
    map['needs_overworld_rain'] = Variable<bool>(needsOverworldRain);
    map['turn_upside_down'] = Variable<bool>(turnUpsideDown);
    return map;
  }

  PokemonEvolutionsCompanion toCompanion(bool nullToAbsent) {
    return PokemonEvolutionsCompanion(
      id: Value(id),
      fromSpeciesId: Value(fromSpeciesId),
      toSpeciesId: Value(toSpeciesId),
      trigger: Value(trigger),
      minimumLevel: minimumLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(minimumLevel),
      item: item == null && nullToAbsent ? const Value.absent() : Value(item),
      heldItem: heldItem == null && nullToAbsent
          ? const Value.absent()
          : Value(heldItem),
      timeOfDay: timeOfDay == null && nullToAbsent
          ? const Value.absent()
          : Value(timeOfDay),
      minimumHappiness: minimumHappiness == null && nullToAbsent
          ? const Value.absent()
          : Value(minimumHappiness),
      minimumAffection: minimumAffection == null && nullToAbsent
          ? const Value.absent()
          : Value(minimumAffection),
      minimumBeauty: minimumBeauty == null && nullToAbsent
          ? const Value.absent()
          : Value(minimumBeauty),
      knownMove: knownMove == null && nullToAbsent
          ? const Value.absent()
          : Value(knownMove),
      knownMoveType: knownMoveType == null && nullToAbsent
          ? const Value.absent()
          : Value(knownMoveType),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      tradeSpecies: tradeSpecies == null && nullToAbsent
          ? const Value.absent()
          : Value(tradeSpecies),
      partySpecies: partySpecies == null && nullToAbsent
          ? const Value.absent()
          : Value(partySpecies),
      partyType: partyType == null && nullToAbsent
          ? const Value.absent()
          : Value(partyType),
      relativePhysicalStats: relativePhysicalStats == null && nullToAbsent
          ? const Value.absent()
          : Value(relativePhysicalStats),
      needsOverworldRain: Value(needsOverworldRain),
      turnUpsideDown: Value(turnUpsideDown),
    );
  }

  factory PokemonEvolutionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonEvolutionRow(
      id: serializer.fromJson<int>(json['id']),
      fromSpeciesId: serializer.fromJson<int>(json['fromSpeciesId']),
      toSpeciesId: serializer.fromJson<int>(json['toSpeciesId']),
      trigger: serializer.fromJson<String>(json['trigger']),
      minimumLevel: serializer.fromJson<int?>(json['minimumLevel']),
      item: serializer.fromJson<String?>(json['item']),
      heldItem: serializer.fromJson<String?>(json['heldItem']),
      timeOfDay: serializer.fromJson<String?>(json['timeOfDay']),
      minimumHappiness: serializer.fromJson<int?>(json['minimumHappiness']),
      minimumAffection: serializer.fromJson<int?>(json['minimumAffection']),
      minimumBeauty: serializer.fromJson<int?>(json['minimumBeauty']),
      knownMove: serializer.fromJson<String?>(json['knownMove']),
      knownMoveType: serializer.fromJson<String?>(json['knownMoveType']),
      location: serializer.fromJson<String?>(json['location']),
      gender: serializer.fromJson<String?>(json['gender']),
      tradeSpecies: serializer.fromJson<String?>(json['tradeSpecies']),
      partySpecies: serializer.fromJson<String?>(json['partySpecies']),
      partyType: serializer.fromJson<String?>(json['partyType']),
      relativePhysicalStats: serializer.fromJson<int?>(
        json['relativePhysicalStats'],
      ),
      needsOverworldRain: serializer.fromJson<bool>(json['needsOverworldRain']),
      turnUpsideDown: serializer.fromJson<bool>(json['turnUpsideDown']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fromSpeciesId': serializer.toJson<int>(fromSpeciesId),
      'toSpeciesId': serializer.toJson<int>(toSpeciesId),
      'trigger': serializer.toJson<String>(trigger),
      'minimumLevel': serializer.toJson<int?>(minimumLevel),
      'item': serializer.toJson<String?>(item),
      'heldItem': serializer.toJson<String?>(heldItem),
      'timeOfDay': serializer.toJson<String?>(timeOfDay),
      'minimumHappiness': serializer.toJson<int?>(minimumHappiness),
      'minimumAffection': serializer.toJson<int?>(minimumAffection),
      'minimumBeauty': serializer.toJson<int?>(minimumBeauty),
      'knownMove': serializer.toJson<String?>(knownMove),
      'knownMoveType': serializer.toJson<String?>(knownMoveType),
      'location': serializer.toJson<String?>(location),
      'gender': serializer.toJson<String?>(gender),
      'tradeSpecies': serializer.toJson<String?>(tradeSpecies),
      'partySpecies': serializer.toJson<String?>(partySpecies),
      'partyType': serializer.toJson<String?>(partyType),
      'relativePhysicalStats': serializer.toJson<int?>(relativePhysicalStats),
      'needsOverworldRain': serializer.toJson<bool>(needsOverworldRain),
      'turnUpsideDown': serializer.toJson<bool>(turnUpsideDown),
    };
  }

  PokemonEvolutionRow copyWith({
    int? id,
    int? fromSpeciesId,
    int? toSpeciesId,
    String? trigger,
    Value<int?> minimumLevel = const Value.absent(),
    Value<String?> item = const Value.absent(),
    Value<String?> heldItem = const Value.absent(),
    Value<String?> timeOfDay = const Value.absent(),
    Value<int?> minimumHappiness = const Value.absent(),
    Value<int?> minimumAffection = const Value.absent(),
    Value<int?> minimumBeauty = const Value.absent(),
    Value<String?> knownMove = const Value.absent(),
    Value<String?> knownMoveType = const Value.absent(),
    Value<String?> location = const Value.absent(),
    Value<String?> gender = const Value.absent(),
    Value<String?> tradeSpecies = const Value.absent(),
    Value<String?> partySpecies = const Value.absent(),
    Value<String?> partyType = const Value.absent(),
    Value<int?> relativePhysicalStats = const Value.absent(),
    bool? needsOverworldRain,
    bool? turnUpsideDown,
  }) => PokemonEvolutionRow(
    id: id ?? this.id,
    fromSpeciesId: fromSpeciesId ?? this.fromSpeciesId,
    toSpeciesId: toSpeciesId ?? this.toSpeciesId,
    trigger: trigger ?? this.trigger,
    minimumLevel: minimumLevel.present ? minimumLevel.value : this.minimumLevel,
    item: item.present ? item.value : this.item,
    heldItem: heldItem.present ? heldItem.value : this.heldItem,
    timeOfDay: timeOfDay.present ? timeOfDay.value : this.timeOfDay,
    minimumHappiness: minimumHappiness.present
        ? minimumHappiness.value
        : this.minimumHappiness,
    minimumAffection: minimumAffection.present
        ? minimumAffection.value
        : this.minimumAffection,
    minimumBeauty: minimumBeauty.present
        ? minimumBeauty.value
        : this.minimumBeauty,
    knownMove: knownMove.present ? knownMove.value : this.knownMove,
    knownMoveType: knownMoveType.present
        ? knownMoveType.value
        : this.knownMoveType,
    location: location.present ? location.value : this.location,
    gender: gender.present ? gender.value : this.gender,
    tradeSpecies: tradeSpecies.present ? tradeSpecies.value : this.tradeSpecies,
    partySpecies: partySpecies.present ? partySpecies.value : this.partySpecies,
    partyType: partyType.present ? partyType.value : this.partyType,
    relativePhysicalStats: relativePhysicalStats.present
        ? relativePhysicalStats.value
        : this.relativePhysicalStats,
    needsOverworldRain: needsOverworldRain ?? this.needsOverworldRain,
    turnUpsideDown: turnUpsideDown ?? this.turnUpsideDown,
  );
  PokemonEvolutionRow copyWithCompanion(PokemonEvolutionsCompanion data) {
    return PokemonEvolutionRow(
      id: data.id.present ? data.id.value : this.id,
      fromSpeciesId: data.fromSpeciesId.present
          ? data.fromSpeciesId.value
          : this.fromSpeciesId,
      toSpeciesId: data.toSpeciesId.present
          ? data.toSpeciesId.value
          : this.toSpeciesId,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
      minimumLevel: data.minimumLevel.present
          ? data.minimumLevel.value
          : this.minimumLevel,
      item: data.item.present ? data.item.value : this.item,
      heldItem: data.heldItem.present ? data.heldItem.value : this.heldItem,
      timeOfDay: data.timeOfDay.present ? data.timeOfDay.value : this.timeOfDay,
      minimumHappiness: data.minimumHappiness.present
          ? data.minimumHappiness.value
          : this.minimumHappiness,
      minimumAffection: data.minimumAffection.present
          ? data.minimumAffection.value
          : this.minimumAffection,
      minimumBeauty: data.minimumBeauty.present
          ? data.minimumBeauty.value
          : this.minimumBeauty,
      knownMove: data.knownMove.present ? data.knownMove.value : this.knownMove,
      knownMoveType: data.knownMoveType.present
          ? data.knownMoveType.value
          : this.knownMoveType,
      location: data.location.present ? data.location.value : this.location,
      gender: data.gender.present ? data.gender.value : this.gender,
      tradeSpecies: data.tradeSpecies.present
          ? data.tradeSpecies.value
          : this.tradeSpecies,
      partySpecies: data.partySpecies.present
          ? data.partySpecies.value
          : this.partySpecies,
      partyType: data.partyType.present ? data.partyType.value : this.partyType,
      relativePhysicalStats: data.relativePhysicalStats.present
          ? data.relativePhysicalStats.value
          : this.relativePhysicalStats,
      needsOverworldRain: data.needsOverworldRain.present
          ? data.needsOverworldRain.value
          : this.needsOverworldRain,
      turnUpsideDown: data.turnUpsideDown.present
          ? data.turnUpsideDown.value
          : this.turnUpsideDown,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonEvolutionRow(')
          ..write('id: $id, ')
          ..write('fromSpeciesId: $fromSpeciesId, ')
          ..write('toSpeciesId: $toSpeciesId, ')
          ..write('trigger: $trigger, ')
          ..write('minimumLevel: $minimumLevel, ')
          ..write('item: $item, ')
          ..write('heldItem: $heldItem, ')
          ..write('timeOfDay: $timeOfDay, ')
          ..write('minimumHappiness: $minimumHappiness, ')
          ..write('minimumAffection: $minimumAffection, ')
          ..write('minimumBeauty: $minimumBeauty, ')
          ..write('knownMove: $knownMove, ')
          ..write('knownMoveType: $knownMoveType, ')
          ..write('location: $location, ')
          ..write('gender: $gender, ')
          ..write('tradeSpecies: $tradeSpecies, ')
          ..write('partySpecies: $partySpecies, ')
          ..write('partyType: $partyType, ')
          ..write('relativePhysicalStats: $relativePhysicalStats, ')
          ..write('needsOverworldRain: $needsOverworldRain, ')
          ..write('turnUpsideDown: $turnUpsideDown')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    fromSpeciesId,
    toSpeciesId,
    trigger,
    minimumLevel,
    item,
    heldItem,
    timeOfDay,
    minimumHappiness,
    minimumAffection,
    minimumBeauty,
    knownMove,
    knownMoveType,
    location,
    gender,
    tradeSpecies,
    partySpecies,
    partyType,
    relativePhysicalStats,
    needsOverworldRain,
    turnUpsideDown,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonEvolutionRow &&
          other.id == this.id &&
          other.fromSpeciesId == this.fromSpeciesId &&
          other.toSpeciesId == this.toSpeciesId &&
          other.trigger == this.trigger &&
          other.minimumLevel == this.minimumLevel &&
          other.item == this.item &&
          other.heldItem == this.heldItem &&
          other.timeOfDay == this.timeOfDay &&
          other.minimumHappiness == this.minimumHappiness &&
          other.minimumAffection == this.minimumAffection &&
          other.minimumBeauty == this.minimumBeauty &&
          other.knownMove == this.knownMove &&
          other.knownMoveType == this.knownMoveType &&
          other.location == this.location &&
          other.gender == this.gender &&
          other.tradeSpecies == this.tradeSpecies &&
          other.partySpecies == this.partySpecies &&
          other.partyType == this.partyType &&
          other.relativePhysicalStats == this.relativePhysicalStats &&
          other.needsOverworldRain == this.needsOverworldRain &&
          other.turnUpsideDown == this.turnUpsideDown);
}

class PokemonEvolutionsCompanion extends UpdateCompanion<PokemonEvolutionRow> {
  final Value<int> id;
  final Value<int> fromSpeciesId;
  final Value<int> toSpeciesId;
  final Value<String> trigger;
  final Value<int?> minimumLevel;
  final Value<String?> item;
  final Value<String?> heldItem;
  final Value<String?> timeOfDay;
  final Value<int?> minimumHappiness;
  final Value<int?> minimumAffection;
  final Value<int?> minimumBeauty;
  final Value<String?> knownMove;
  final Value<String?> knownMoveType;
  final Value<String?> location;
  final Value<String?> gender;
  final Value<String?> tradeSpecies;
  final Value<String?> partySpecies;
  final Value<String?> partyType;
  final Value<int?> relativePhysicalStats;
  final Value<bool> needsOverworldRain;
  final Value<bool> turnUpsideDown;
  const PokemonEvolutionsCompanion({
    this.id = const Value.absent(),
    this.fromSpeciesId = const Value.absent(),
    this.toSpeciesId = const Value.absent(),
    this.trigger = const Value.absent(),
    this.minimumLevel = const Value.absent(),
    this.item = const Value.absent(),
    this.heldItem = const Value.absent(),
    this.timeOfDay = const Value.absent(),
    this.minimumHappiness = const Value.absent(),
    this.minimumAffection = const Value.absent(),
    this.minimumBeauty = const Value.absent(),
    this.knownMove = const Value.absent(),
    this.knownMoveType = const Value.absent(),
    this.location = const Value.absent(),
    this.gender = const Value.absent(),
    this.tradeSpecies = const Value.absent(),
    this.partySpecies = const Value.absent(),
    this.partyType = const Value.absent(),
    this.relativePhysicalStats = const Value.absent(),
    this.needsOverworldRain = const Value.absent(),
    this.turnUpsideDown = const Value.absent(),
  });
  PokemonEvolutionsCompanion.insert({
    this.id = const Value.absent(),
    required int fromSpeciesId,
    required int toSpeciesId,
    required String trigger,
    this.minimumLevel = const Value.absent(),
    this.item = const Value.absent(),
    this.heldItem = const Value.absent(),
    this.timeOfDay = const Value.absent(),
    this.minimumHappiness = const Value.absent(),
    this.minimumAffection = const Value.absent(),
    this.minimumBeauty = const Value.absent(),
    this.knownMove = const Value.absent(),
    this.knownMoveType = const Value.absent(),
    this.location = const Value.absent(),
    this.gender = const Value.absent(),
    this.tradeSpecies = const Value.absent(),
    this.partySpecies = const Value.absent(),
    this.partyType = const Value.absent(),
    this.relativePhysicalStats = const Value.absent(),
    this.needsOverworldRain = const Value.absent(),
    this.turnUpsideDown = const Value.absent(),
  }) : fromSpeciesId = Value(fromSpeciesId),
       toSpeciesId = Value(toSpeciesId),
       trigger = Value(trigger);
  static Insertable<PokemonEvolutionRow> custom({
    Expression<int>? id,
    Expression<int>? fromSpeciesId,
    Expression<int>? toSpeciesId,
    Expression<String>? trigger,
    Expression<int>? minimumLevel,
    Expression<String>? item,
    Expression<String>? heldItem,
    Expression<String>? timeOfDay,
    Expression<int>? minimumHappiness,
    Expression<int>? minimumAffection,
    Expression<int>? minimumBeauty,
    Expression<String>? knownMove,
    Expression<String>? knownMoveType,
    Expression<String>? location,
    Expression<String>? gender,
    Expression<String>? tradeSpecies,
    Expression<String>? partySpecies,
    Expression<String>? partyType,
    Expression<int>? relativePhysicalStats,
    Expression<bool>? needsOverworldRain,
    Expression<bool>? turnUpsideDown,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fromSpeciesId != null) 'from_species_id': fromSpeciesId,
      if (toSpeciesId != null) 'to_species_id': toSpeciesId,
      if (trigger != null) 'trigger': trigger,
      if (minimumLevel != null) 'minimum_level': minimumLevel,
      if (item != null) 'item': item,
      if (heldItem != null) 'held_item': heldItem,
      if (timeOfDay != null) 'time_of_day': timeOfDay,
      if (minimumHappiness != null) 'minimum_happiness': minimumHappiness,
      if (minimumAffection != null) 'minimum_affection': minimumAffection,
      if (minimumBeauty != null) 'minimum_beauty': minimumBeauty,
      if (knownMove != null) 'known_move': knownMove,
      if (knownMoveType != null) 'known_move_type': knownMoveType,
      if (location != null) 'location': location,
      if (gender != null) 'gender': gender,
      if (tradeSpecies != null) 'trade_species': tradeSpecies,
      if (partySpecies != null) 'party_species': partySpecies,
      if (partyType != null) 'party_type': partyType,
      if (relativePhysicalStats != null)
        'relative_physical_stats': relativePhysicalStats,
      if (needsOverworldRain != null)
        'needs_overworld_rain': needsOverworldRain,
      if (turnUpsideDown != null) 'turn_upside_down': turnUpsideDown,
    });
  }

  PokemonEvolutionsCompanion copyWith({
    Value<int>? id,
    Value<int>? fromSpeciesId,
    Value<int>? toSpeciesId,
    Value<String>? trigger,
    Value<int?>? minimumLevel,
    Value<String?>? item,
    Value<String?>? heldItem,
    Value<String?>? timeOfDay,
    Value<int?>? minimumHappiness,
    Value<int?>? minimumAffection,
    Value<int?>? minimumBeauty,
    Value<String?>? knownMove,
    Value<String?>? knownMoveType,
    Value<String?>? location,
    Value<String?>? gender,
    Value<String?>? tradeSpecies,
    Value<String?>? partySpecies,
    Value<String?>? partyType,
    Value<int?>? relativePhysicalStats,
    Value<bool>? needsOverworldRain,
    Value<bool>? turnUpsideDown,
  }) {
    return PokemonEvolutionsCompanion(
      id: id ?? this.id,
      fromSpeciesId: fromSpeciesId ?? this.fromSpeciesId,
      toSpeciesId: toSpeciesId ?? this.toSpeciesId,
      trigger: trigger ?? this.trigger,
      minimumLevel: minimumLevel ?? this.minimumLevel,
      item: item ?? this.item,
      heldItem: heldItem ?? this.heldItem,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      minimumHappiness: minimumHappiness ?? this.minimumHappiness,
      minimumAffection: minimumAffection ?? this.minimumAffection,
      minimumBeauty: minimumBeauty ?? this.minimumBeauty,
      knownMove: knownMove ?? this.knownMove,
      knownMoveType: knownMoveType ?? this.knownMoveType,
      location: location ?? this.location,
      gender: gender ?? this.gender,
      tradeSpecies: tradeSpecies ?? this.tradeSpecies,
      partySpecies: partySpecies ?? this.partySpecies,
      partyType: partyType ?? this.partyType,
      relativePhysicalStats:
          relativePhysicalStats ?? this.relativePhysicalStats,
      needsOverworldRain: needsOverworldRain ?? this.needsOverworldRain,
      turnUpsideDown: turnUpsideDown ?? this.turnUpsideDown,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fromSpeciesId.present) {
      map['from_species_id'] = Variable<int>(fromSpeciesId.value);
    }
    if (toSpeciesId.present) {
      map['to_species_id'] = Variable<int>(toSpeciesId.value);
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(trigger.value);
    }
    if (minimumLevel.present) {
      map['minimum_level'] = Variable<int>(minimumLevel.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (heldItem.present) {
      map['held_item'] = Variable<String>(heldItem.value);
    }
    if (timeOfDay.present) {
      map['time_of_day'] = Variable<String>(timeOfDay.value);
    }
    if (minimumHappiness.present) {
      map['minimum_happiness'] = Variable<int>(minimumHappiness.value);
    }
    if (minimumAffection.present) {
      map['minimum_affection'] = Variable<int>(minimumAffection.value);
    }
    if (minimumBeauty.present) {
      map['minimum_beauty'] = Variable<int>(minimumBeauty.value);
    }
    if (knownMove.present) {
      map['known_move'] = Variable<String>(knownMove.value);
    }
    if (knownMoveType.present) {
      map['known_move_type'] = Variable<String>(knownMoveType.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (tradeSpecies.present) {
      map['trade_species'] = Variable<String>(tradeSpecies.value);
    }
    if (partySpecies.present) {
      map['party_species'] = Variable<String>(partySpecies.value);
    }
    if (partyType.present) {
      map['party_type'] = Variable<String>(partyType.value);
    }
    if (relativePhysicalStats.present) {
      map['relative_physical_stats'] = Variable<int>(
        relativePhysicalStats.value,
      );
    }
    if (needsOverworldRain.present) {
      map['needs_overworld_rain'] = Variable<bool>(needsOverworldRain.value);
    }
    if (turnUpsideDown.present) {
      map['turn_upside_down'] = Variable<bool>(turnUpsideDown.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonEvolutionsCompanion(')
          ..write('id: $id, ')
          ..write('fromSpeciesId: $fromSpeciesId, ')
          ..write('toSpeciesId: $toSpeciesId, ')
          ..write('trigger: $trigger, ')
          ..write('minimumLevel: $minimumLevel, ')
          ..write('item: $item, ')
          ..write('heldItem: $heldItem, ')
          ..write('timeOfDay: $timeOfDay, ')
          ..write('minimumHappiness: $minimumHappiness, ')
          ..write('minimumAffection: $minimumAffection, ')
          ..write('minimumBeauty: $minimumBeauty, ')
          ..write('knownMove: $knownMove, ')
          ..write('knownMoveType: $knownMoveType, ')
          ..write('location: $location, ')
          ..write('gender: $gender, ')
          ..write('tradeSpecies: $tradeSpecies, ')
          ..write('partySpecies: $partySpecies, ')
          ..write('partyType: $partyType, ')
          ..write('relativePhysicalStats: $relativePhysicalStats, ')
          ..write('needsOverworldRain: $needsOverworldRain, ')
          ..write('turnUpsideDown: $turnUpsideDown')
          ..write(')'))
        .toString();
  }
}

class $PokemonVarietiesTable extends PokemonVarieties
    with TableInfo<$PokemonVarietiesTable, PokemonVarietyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonVarietiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speciesIdMeta = const VerificationMeta(
    'speciesId',
  );
  @override
  late final GeneratedColumn<int> speciesId = GeneratedColumn<int>(
    'species_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_species (id)',
    ),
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
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
  );
  static const VerificationMeta _spriteUrlMeta = const VerificationMeta(
    'spriteUrl',
  );
  @override
  late final GeneratedColumn<String> spriteUrl = GeneratedColumn<String>(
    'sprite_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artworkUrlMeta = const VerificationMeta(
    'artworkUrl',
  );
  @override
  late final GeneratedColumn<String> artworkUrl = GeneratedColumn<String>(
    'artwork_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shinySpriteUrlMeta = const VerificationMeta(
    'shinySpriteUrl',
  );
  @override
  late final GeneratedColumn<String> shinySpriteUrl = GeneratedColumn<String>(
    'shiny_sprite_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shinyArtworkUrlMeta = const VerificationMeta(
    'shinyArtworkUrl',
  );
  @override
  late final GeneratedColumn<String> shinyArtworkUrl = GeneratedColumn<String>(
    'shiny_artwork_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    pokemonId,
    speciesId,
    name,
    isDefault,
    spriteUrl,
    artworkUrl,
    shinySpriteUrl,
    shinyArtworkUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_varieties';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonVarietyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    }
    if (data.containsKey('species_id')) {
      context.handle(
        _speciesIdMeta,
        speciesId.isAcceptableOrUnknown(data['species_id']!, _speciesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    } else if (isInserting) {
      context.missing(_isDefaultMeta);
    }
    if (data.containsKey('sprite_url')) {
      context.handle(
        _spriteUrlMeta,
        spriteUrl.isAcceptableOrUnknown(data['sprite_url']!, _spriteUrlMeta),
      );
    }
    if (data.containsKey('artwork_url')) {
      context.handle(
        _artworkUrlMeta,
        artworkUrl.isAcceptableOrUnknown(data['artwork_url']!, _artworkUrlMeta),
      );
    }
    if (data.containsKey('shiny_sprite_url')) {
      context.handle(
        _shinySpriteUrlMeta,
        shinySpriteUrl.isAcceptableOrUnknown(
          data['shiny_sprite_url']!,
          _shinySpriteUrlMeta,
        ),
      );
    }
    if (data.containsKey('shiny_artwork_url')) {
      context.handle(
        _shinyArtworkUrlMeta,
        shinyArtworkUrl.isAcceptableOrUnknown(
          data['shiny_artwork_url']!,
          _shinyArtworkUrlMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pokemonId};
  @override
  PokemonVarietyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonVarietyRow(
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      speciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}species_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      spriteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sprite_url'],
      ),
      artworkUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork_url'],
      ),
      shinySpriteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shiny_sprite_url'],
      ),
      shinyArtworkUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shiny_artwork_url'],
      ),
    );
  }

  @override
  $PokemonVarietiesTable createAlias(String alias) {
    return $PokemonVarietiesTable(attachedDatabase, alias);
  }
}

class PokemonVarietyRow extends DataClass
    implements Insertable<PokemonVarietyRow> {
  final int pokemonId;
  final int speciesId;
  final String name;
  final bool isDefault;
  final String? spriteUrl;
  final String? artworkUrl;
  final String? shinySpriteUrl;
  final String? shinyArtworkUrl;
  const PokemonVarietyRow({
    required this.pokemonId,
    required this.speciesId,
    required this.name,
    required this.isDefault,
    this.spriteUrl,
    this.artworkUrl,
    this.shinySpriteUrl,
    this.shinyArtworkUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['species_id'] = Variable<int>(speciesId);
    map['name'] = Variable<String>(name);
    map['is_default'] = Variable<bool>(isDefault);
    if (!nullToAbsent || spriteUrl != null) {
      map['sprite_url'] = Variable<String>(spriteUrl);
    }
    if (!nullToAbsent || artworkUrl != null) {
      map['artwork_url'] = Variable<String>(artworkUrl);
    }
    if (!nullToAbsent || shinySpriteUrl != null) {
      map['shiny_sprite_url'] = Variable<String>(shinySpriteUrl);
    }
    if (!nullToAbsent || shinyArtworkUrl != null) {
      map['shiny_artwork_url'] = Variable<String>(shinyArtworkUrl);
    }
    return map;
  }

  PokemonVarietiesCompanion toCompanion(bool nullToAbsent) {
    return PokemonVarietiesCompanion(
      pokemonId: Value(pokemonId),
      speciesId: Value(speciesId),
      name: Value(name),
      isDefault: Value(isDefault),
      spriteUrl: spriteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(spriteUrl),
      artworkUrl: artworkUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(artworkUrl),
      shinySpriteUrl: shinySpriteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(shinySpriteUrl),
      shinyArtworkUrl: shinyArtworkUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(shinyArtworkUrl),
    );
  }

  factory PokemonVarietyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonVarietyRow(
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      speciesId: serializer.fromJson<int>(json['speciesId']),
      name: serializer.fromJson<String>(json['name']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      spriteUrl: serializer.fromJson<String?>(json['spriteUrl']),
      artworkUrl: serializer.fromJson<String?>(json['artworkUrl']),
      shinySpriteUrl: serializer.fromJson<String?>(json['shinySpriteUrl']),
      shinyArtworkUrl: serializer.fromJson<String?>(json['shinyArtworkUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pokemonId': serializer.toJson<int>(pokemonId),
      'speciesId': serializer.toJson<int>(speciesId),
      'name': serializer.toJson<String>(name),
      'isDefault': serializer.toJson<bool>(isDefault),
      'spriteUrl': serializer.toJson<String?>(spriteUrl),
      'artworkUrl': serializer.toJson<String?>(artworkUrl),
      'shinySpriteUrl': serializer.toJson<String?>(shinySpriteUrl),
      'shinyArtworkUrl': serializer.toJson<String?>(shinyArtworkUrl),
    };
  }

  PokemonVarietyRow copyWith({
    int? pokemonId,
    int? speciesId,
    String? name,
    bool? isDefault,
    Value<String?> spriteUrl = const Value.absent(),
    Value<String?> artworkUrl = const Value.absent(),
    Value<String?> shinySpriteUrl = const Value.absent(),
    Value<String?> shinyArtworkUrl = const Value.absent(),
  }) => PokemonVarietyRow(
    pokemonId: pokemonId ?? this.pokemonId,
    speciesId: speciesId ?? this.speciesId,
    name: name ?? this.name,
    isDefault: isDefault ?? this.isDefault,
    spriteUrl: spriteUrl.present ? spriteUrl.value : this.spriteUrl,
    artworkUrl: artworkUrl.present ? artworkUrl.value : this.artworkUrl,
    shinySpriteUrl: shinySpriteUrl.present
        ? shinySpriteUrl.value
        : this.shinySpriteUrl,
    shinyArtworkUrl: shinyArtworkUrl.present
        ? shinyArtworkUrl.value
        : this.shinyArtworkUrl,
  );
  PokemonVarietyRow copyWithCompanion(PokemonVarietiesCompanion data) {
    return PokemonVarietyRow(
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      speciesId: data.speciesId.present ? data.speciesId.value : this.speciesId,
      name: data.name.present ? data.name.value : this.name,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      spriteUrl: data.spriteUrl.present ? data.spriteUrl.value : this.spriteUrl,
      artworkUrl: data.artworkUrl.present
          ? data.artworkUrl.value
          : this.artworkUrl,
      shinySpriteUrl: data.shinySpriteUrl.present
          ? data.shinySpriteUrl.value
          : this.shinySpriteUrl,
      shinyArtworkUrl: data.shinyArtworkUrl.present
          ? data.shinyArtworkUrl.value
          : this.shinyArtworkUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonVarietyRow(')
          ..write('pokemonId: $pokemonId, ')
          ..write('speciesId: $speciesId, ')
          ..write('name: $name, ')
          ..write('isDefault: $isDefault, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('artworkUrl: $artworkUrl, ')
          ..write('shinySpriteUrl: $shinySpriteUrl, ')
          ..write('shinyArtworkUrl: $shinyArtworkUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    pokemonId,
    speciesId,
    name,
    isDefault,
    spriteUrl,
    artworkUrl,
    shinySpriteUrl,
    shinyArtworkUrl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonVarietyRow &&
          other.pokemonId == this.pokemonId &&
          other.speciesId == this.speciesId &&
          other.name == this.name &&
          other.isDefault == this.isDefault &&
          other.spriteUrl == this.spriteUrl &&
          other.artworkUrl == this.artworkUrl &&
          other.shinySpriteUrl == this.shinySpriteUrl &&
          other.shinyArtworkUrl == this.shinyArtworkUrl);
}

class PokemonVarietiesCompanion extends UpdateCompanion<PokemonVarietyRow> {
  final Value<int> pokemonId;
  final Value<int> speciesId;
  final Value<String> name;
  final Value<bool> isDefault;
  final Value<String?> spriteUrl;
  final Value<String?> artworkUrl;
  final Value<String?> shinySpriteUrl;
  final Value<String?> shinyArtworkUrl;
  const PokemonVarietiesCompanion({
    this.pokemonId = const Value.absent(),
    this.speciesId = const Value.absent(),
    this.name = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.spriteUrl = const Value.absent(),
    this.artworkUrl = const Value.absent(),
    this.shinySpriteUrl = const Value.absent(),
    this.shinyArtworkUrl = const Value.absent(),
  });
  PokemonVarietiesCompanion.insert({
    this.pokemonId = const Value.absent(),
    required int speciesId,
    required String name,
    required bool isDefault,
    this.spriteUrl = const Value.absent(),
    this.artworkUrl = const Value.absent(),
    this.shinySpriteUrl = const Value.absent(),
    this.shinyArtworkUrl = const Value.absent(),
  }) : speciesId = Value(speciesId),
       name = Value(name),
       isDefault = Value(isDefault);
  static Insertable<PokemonVarietyRow> custom({
    Expression<int>? pokemonId,
    Expression<int>? speciesId,
    Expression<String>? name,
    Expression<bool>? isDefault,
    Expression<String>? spriteUrl,
    Expression<String>? artworkUrl,
    Expression<String>? shinySpriteUrl,
    Expression<String>? shinyArtworkUrl,
  }) {
    return RawValuesInsertable({
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (speciesId != null) 'species_id': speciesId,
      if (name != null) 'name': name,
      if (isDefault != null) 'is_default': isDefault,
      if (spriteUrl != null) 'sprite_url': spriteUrl,
      if (artworkUrl != null) 'artwork_url': artworkUrl,
      if (shinySpriteUrl != null) 'shiny_sprite_url': shinySpriteUrl,
      if (shinyArtworkUrl != null) 'shiny_artwork_url': shinyArtworkUrl,
    });
  }

  PokemonVarietiesCompanion copyWith({
    Value<int>? pokemonId,
    Value<int>? speciesId,
    Value<String>? name,
    Value<bool>? isDefault,
    Value<String?>? spriteUrl,
    Value<String?>? artworkUrl,
    Value<String?>? shinySpriteUrl,
    Value<String?>? shinyArtworkUrl,
  }) {
    return PokemonVarietiesCompanion(
      pokemonId: pokemonId ?? this.pokemonId,
      speciesId: speciesId ?? this.speciesId,
      name: name ?? this.name,
      isDefault: isDefault ?? this.isDefault,
      spriteUrl: spriteUrl ?? this.spriteUrl,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      shinySpriteUrl: shinySpriteUrl ?? this.shinySpriteUrl,
      shinyArtworkUrl: shinyArtworkUrl ?? this.shinyArtworkUrl,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (speciesId.present) {
      map['species_id'] = Variable<int>(speciesId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (spriteUrl.present) {
      map['sprite_url'] = Variable<String>(spriteUrl.value);
    }
    if (artworkUrl.present) {
      map['artwork_url'] = Variable<String>(artworkUrl.value);
    }
    if (shinySpriteUrl.present) {
      map['shiny_sprite_url'] = Variable<String>(shinySpriteUrl.value);
    }
    if (shinyArtworkUrl.present) {
      map['shiny_artwork_url'] = Variable<String>(shinyArtworkUrl.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonVarietiesCompanion(')
          ..write('pokemonId: $pokemonId, ')
          ..write('speciesId: $speciesId, ')
          ..write('name: $name, ')
          ..write('isDefault: $isDefault, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('artworkUrl: $artworkUrl, ')
          ..write('shinySpriteUrl: $shinySpriteUrl, ')
          ..write('shinyArtworkUrl: $shinyArtworkUrl')
          ..write(')'))
        .toString();
  }
}

class $PokemonFormsTable extends PokemonForms
    with TableInfo<$PokemonFormsTable, PokemonFormRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonFormsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_varieties (pokemon_id)',
    ),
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
  static const VerificationMeta _formNameMeta = const VerificationMeta(
    'formName',
  );
  @override
  late final GeneratedColumn<String> formName = GeneratedColumn<String>(
    'form_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isMegaMeta = const VerificationMeta('isMega');
  @override
  late final GeneratedColumn<bool> isMega = GeneratedColumn<bool>(
    'is_mega',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_mega" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isBattleOnlyMeta = const VerificationMeta(
    'isBattleOnly',
  );
  @override
  late final GeneratedColumn<bool> isBattleOnly = GeneratedColumn<bool>(
    'is_battle_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_battle_only" IN (0, 1))',
    ),
  );
  static const VerificationMeta _spriteUrlMeta = const VerificationMeta(
    'spriteUrl',
  );
  @override
  late final GeneratedColumn<String> spriteUrl = GeneratedColumn<String>(
    'sprite_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shinySpriteUrlMeta = const VerificationMeta(
    'shinySpriteUrl',
  );
  @override
  late final GeneratedColumn<String> shinySpriteUrl = GeneratedColumn<String>(
    'shiny_sprite_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pokemonId,
    name,
    formName,
    isDefault,
    isMega,
    isBattleOnly,
    spriteUrl,
    shinySpriteUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_forms';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonFormRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pokemonIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('form_name')) {
      context.handle(
        _formNameMeta,
        formName.isAcceptableOrUnknown(data['form_name']!, _formNameMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    } else if (isInserting) {
      context.missing(_isDefaultMeta);
    }
    if (data.containsKey('is_mega')) {
      context.handle(
        _isMegaMeta,
        isMega.isAcceptableOrUnknown(data['is_mega']!, _isMegaMeta),
      );
    } else if (isInserting) {
      context.missing(_isMegaMeta);
    }
    if (data.containsKey('is_battle_only')) {
      context.handle(
        _isBattleOnlyMeta,
        isBattleOnly.isAcceptableOrUnknown(
          data['is_battle_only']!,
          _isBattleOnlyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isBattleOnlyMeta);
    }
    if (data.containsKey('sprite_url')) {
      context.handle(
        _spriteUrlMeta,
        spriteUrl.isAcceptableOrUnknown(data['sprite_url']!, _spriteUrlMeta),
      );
    }
    if (data.containsKey('shiny_sprite_url')) {
      context.handle(
        _shinySpriteUrlMeta,
        shinySpriteUrl.isAcceptableOrUnknown(
          data['shiny_sprite_url']!,
          _shinySpriteUrlMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PokemonFormRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonFormRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      formName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_name'],
      ),
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      isMega: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_mega'],
      )!,
      isBattleOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_battle_only'],
      )!,
      spriteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sprite_url'],
      ),
      shinySpriteUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shiny_sprite_url'],
      ),
    );
  }

  @override
  $PokemonFormsTable createAlias(String alias) {
    return $PokemonFormsTable(attachedDatabase, alias);
  }
}

class PokemonFormRow extends DataClass implements Insertable<PokemonFormRow> {
  final int id;
  final int pokemonId;
  final String name;
  final String? formName;
  final bool isDefault;
  final bool isMega;
  final bool isBattleOnly;
  final String? spriteUrl;
  final String? shinySpriteUrl;
  const PokemonFormRow({
    required this.id,
    required this.pokemonId,
    required this.name,
    this.formName,
    required this.isDefault,
    required this.isMega,
    required this.isBattleOnly,
    this.spriteUrl,
    this.shinySpriteUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || formName != null) {
      map['form_name'] = Variable<String>(formName);
    }
    map['is_default'] = Variable<bool>(isDefault);
    map['is_mega'] = Variable<bool>(isMega);
    map['is_battle_only'] = Variable<bool>(isBattleOnly);
    if (!nullToAbsent || spriteUrl != null) {
      map['sprite_url'] = Variable<String>(spriteUrl);
    }
    if (!nullToAbsent || shinySpriteUrl != null) {
      map['shiny_sprite_url'] = Variable<String>(shinySpriteUrl);
    }
    return map;
  }

  PokemonFormsCompanion toCompanion(bool nullToAbsent) {
    return PokemonFormsCompanion(
      id: Value(id),
      pokemonId: Value(pokemonId),
      name: Value(name),
      formName: formName == null && nullToAbsent
          ? const Value.absent()
          : Value(formName),
      isDefault: Value(isDefault),
      isMega: Value(isMega),
      isBattleOnly: Value(isBattleOnly),
      spriteUrl: spriteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(spriteUrl),
      shinySpriteUrl: shinySpriteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(shinySpriteUrl),
    );
  }

  factory PokemonFormRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonFormRow(
      id: serializer.fromJson<int>(json['id']),
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      name: serializer.fromJson<String>(json['name']),
      formName: serializer.fromJson<String?>(json['formName']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      isMega: serializer.fromJson<bool>(json['isMega']),
      isBattleOnly: serializer.fromJson<bool>(json['isBattleOnly']),
      spriteUrl: serializer.fromJson<String?>(json['spriteUrl']),
      shinySpriteUrl: serializer.fromJson<String?>(json['shinySpriteUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pokemonId': serializer.toJson<int>(pokemonId),
      'name': serializer.toJson<String>(name),
      'formName': serializer.toJson<String?>(formName),
      'isDefault': serializer.toJson<bool>(isDefault),
      'isMega': serializer.toJson<bool>(isMega),
      'isBattleOnly': serializer.toJson<bool>(isBattleOnly),
      'spriteUrl': serializer.toJson<String?>(spriteUrl),
      'shinySpriteUrl': serializer.toJson<String?>(shinySpriteUrl),
    };
  }

  PokemonFormRow copyWith({
    int? id,
    int? pokemonId,
    String? name,
    Value<String?> formName = const Value.absent(),
    bool? isDefault,
    bool? isMega,
    bool? isBattleOnly,
    Value<String?> spriteUrl = const Value.absent(),
    Value<String?> shinySpriteUrl = const Value.absent(),
  }) => PokemonFormRow(
    id: id ?? this.id,
    pokemonId: pokemonId ?? this.pokemonId,
    name: name ?? this.name,
    formName: formName.present ? formName.value : this.formName,
    isDefault: isDefault ?? this.isDefault,
    isMega: isMega ?? this.isMega,
    isBattleOnly: isBattleOnly ?? this.isBattleOnly,
    spriteUrl: spriteUrl.present ? spriteUrl.value : this.spriteUrl,
    shinySpriteUrl: shinySpriteUrl.present
        ? shinySpriteUrl.value
        : this.shinySpriteUrl,
  );
  PokemonFormRow copyWithCompanion(PokemonFormsCompanion data) {
    return PokemonFormRow(
      id: data.id.present ? data.id.value : this.id,
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      name: data.name.present ? data.name.value : this.name,
      formName: data.formName.present ? data.formName.value : this.formName,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      isMega: data.isMega.present ? data.isMega.value : this.isMega,
      isBattleOnly: data.isBattleOnly.present
          ? data.isBattleOnly.value
          : this.isBattleOnly,
      spriteUrl: data.spriteUrl.present ? data.spriteUrl.value : this.spriteUrl,
      shinySpriteUrl: data.shinySpriteUrl.present
          ? data.shinySpriteUrl.value
          : this.shinySpriteUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonFormRow(')
          ..write('id: $id, ')
          ..write('pokemonId: $pokemonId, ')
          ..write('name: $name, ')
          ..write('formName: $formName, ')
          ..write('isDefault: $isDefault, ')
          ..write('isMega: $isMega, ')
          ..write('isBattleOnly: $isBattleOnly, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('shinySpriteUrl: $shinySpriteUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    pokemonId,
    name,
    formName,
    isDefault,
    isMega,
    isBattleOnly,
    spriteUrl,
    shinySpriteUrl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonFormRow &&
          other.id == this.id &&
          other.pokemonId == this.pokemonId &&
          other.name == this.name &&
          other.formName == this.formName &&
          other.isDefault == this.isDefault &&
          other.isMega == this.isMega &&
          other.isBattleOnly == this.isBattleOnly &&
          other.spriteUrl == this.spriteUrl &&
          other.shinySpriteUrl == this.shinySpriteUrl);
}

class PokemonFormsCompanion extends UpdateCompanion<PokemonFormRow> {
  final Value<int> id;
  final Value<int> pokemonId;
  final Value<String> name;
  final Value<String?> formName;
  final Value<bool> isDefault;
  final Value<bool> isMega;
  final Value<bool> isBattleOnly;
  final Value<String?> spriteUrl;
  final Value<String?> shinySpriteUrl;
  const PokemonFormsCompanion({
    this.id = const Value.absent(),
    this.pokemonId = const Value.absent(),
    this.name = const Value.absent(),
    this.formName = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isMega = const Value.absent(),
    this.isBattleOnly = const Value.absent(),
    this.spriteUrl = const Value.absent(),
    this.shinySpriteUrl = const Value.absent(),
  });
  PokemonFormsCompanion.insert({
    this.id = const Value.absent(),
    required int pokemonId,
    required String name,
    this.formName = const Value.absent(),
    required bool isDefault,
    required bool isMega,
    required bool isBattleOnly,
    this.spriteUrl = const Value.absent(),
    this.shinySpriteUrl = const Value.absent(),
  }) : pokemonId = Value(pokemonId),
       name = Value(name),
       isDefault = Value(isDefault),
       isMega = Value(isMega),
       isBattleOnly = Value(isBattleOnly);
  static Insertable<PokemonFormRow> custom({
    Expression<int>? id,
    Expression<int>? pokemonId,
    Expression<String>? name,
    Expression<String>? formName,
    Expression<bool>? isDefault,
    Expression<bool>? isMega,
    Expression<bool>? isBattleOnly,
    Expression<String>? spriteUrl,
    Expression<String>? shinySpriteUrl,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (name != null) 'name': name,
      if (formName != null) 'form_name': formName,
      if (isDefault != null) 'is_default': isDefault,
      if (isMega != null) 'is_mega': isMega,
      if (isBattleOnly != null) 'is_battle_only': isBattleOnly,
      if (spriteUrl != null) 'sprite_url': spriteUrl,
      if (shinySpriteUrl != null) 'shiny_sprite_url': shinySpriteUrl,
    });
  }

  PokemonFormsCompanion copyWith({
    Value<int>? id,
    Value<int>? pokemonId,
    Value<String>? name,
    Value<String?>? formName,
    Value<bool>? isDefault,
    Value<bool>? isMega,
    Value<bool>? isBattleOnly,
    Value<String?>? spriteUrl,
    Value<String?>? shinySpriteUrl,
  }) {
    return PokemonFormsCompanion(
      id: id ?? this.id,
      pokemonId: pokemonId ?? this.pokemonId,
      name: name ?? this.name,
      formName: formName ?? this.formName,
      isDefault: isDefault ?? this.isDefault,
      isMega: isMega ?? this.isMega,
      isBattleOnly: isBattleOnly ?? this.isBattleOnly,
      spriteUrl: spriteUrl ?? this.spriteUrl,
      shinySpriteUrl: shinySpriteUrl ?? this.shinySpriteUrl,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (formName.present) {
      map['form_name'] = Variable<String>(formName.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (isMega.present) {
      map['is_mega'] = Variable<bool>(isMega.value);
    }
    if (isBattleOnly.present) {
      map['is_battle_only'] = Variable<bool>(isBattleOnly.value);
    }
    if (spriteUrl.present) {
      map['sprite_url'] = Variable<String>(spriteUrl.value);
    }
    if (shinySpriteUrl.present) {
      map['shiny_sprite_url'] = Variable<String>(shinySpriteUrl.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonFormsCompanion(')
          ..write('id: $id, ')
          ..write('pokemonId: $pokemonId, ')
          ..write('name: $name, ')
          ..write('formName: $formName, ')
          ..write('isDefault: $isDefault, ')
          ..write('isMega: $isMega, ')
          ..write('isBattleOnly: $isBattleOnly, ')
          ..write('spriteUrl: $spriteUrl, ')
          ..write('shinySpriteUrl: $shinySpriteUrl')
          ..write(')'))
        .toString();
  }
}

class $PokemonFormTypeLinksTable extends PokemonFormTypeLinks
    with TableInfo<$PokemonFormTypeLinksTable, PokemonFormTypeLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonFormTypeLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _formIdMeta = const VerificationMeta('formId');
  @override
  late final GeneratedColumn<int> formId = GeneratedColumn<int>(
    'form_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_forms (id)',
    ),
  );
  static const VerificationMeta _typeIdMeta = const VerificationMeta('typeId');
  @override
  late final GeneratedColumn<int> typeId = GeneratedColumn<int>(
    'type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_types (id)',
    ),
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [formId, typeId, slot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_form_type_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonFormTypeLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('form_id')) {
      context.handle(
        _formIdMeta,
        formId.isAcceptableOrUnknown(data['form_id']!, _formIdMeta),
      );
    } else if (isInserting) {
      context.missing(_formIdMeta);
    }
    if (data.containsKey('type_id')) {
      context.handle(
        _typeIdMeta,
        typeId.isAcceptableOrUnknown(data['type_id']!, _typeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_typeIdMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {formId, typeId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {formId, slot},
  ];
  @override
  PokemonFormTypeLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonFormTypeLinkRow(
      formId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}form_id'],
      )!,
      typeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type_id'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
    );
  }

  @override
  $PokemonFormTypeLinksTable createAlias(String alias) {
    return $PokemonFormTypeLinksTable(attachedDatabase, alias);
  }
}

class PokemonFormTypeLinkRow extends DataClass
    implements Insertable<PokemonFormTypeLinkRow> {
  final int formId;
  final int typeId;
  final int slot;
  const PokemonFormTypeLinkRow({
    required this.formId,
    required this.typeId,
    required this.slot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['form_id'] = Variable<int>(formId);
    map['type_id'] = Variable<int>(typeId);
    map['slot'] = Variable<int>(slot);
    return map;
  }

  PokemonFormTypeLinksCompanion toCompanion(bool nullToAbsent) {
    return PokemonFormTypeLinksCompanion(
      formId: Value(formId),
      typeId: Value(typeId),
      slot: Value(slot),
    );
  }

  factory PokemonFormTypeLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonFormTypeLinkRow(
      formId: serializer.fromJson<int>(json['formId']),
      typeId: serializer.fromJson<int>(json['typeId']),
      slot: serializer.fromJson<int>(json['slot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'formId': serializer.toJson<int>(formId),
      'typeId': serializer.toJson<int>(typeId),
      'slot': serializer.toJson<int>(slot),
    };
  }

  PokemonFormTypeLinkRow copyWith({int? formId, int? typeId, int? slot}) =>
      PokemonFormTypeLinkRow(
        formId: formId ?? this.formId,
        typeId: typeId ?? this.typeId,
        slot: slot ?? this.slot,
      );
  PokemonFormTypeLinkRow copyWithCompanion(PokemonFormTypeLinksCompanion data) {
    return PokemonFormTypeLinkRow(
      formId: data.formId.present ? data.formId.value : this.formId,
      typeId: data.typeId.present ? data.typeId.value : this.typeId,
      slot: data.slot.present ? data.slot.value : this.slot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonFormTypeLinkRow(')
          ..write('formId: $formId, ')
          ..write('typeId: $typeId, ')
          ..write('slot: $slot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(formId, typeId, slot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonFormTypeLinkRow &&
          other.formId == this.formId &&
          other.typeId == this.typeId &&
          other.slot == this.slot);
}

class PokemonFormTypeLinksCompanion
    extends UpdateCompanion<PokemonFormTypeLinkRow> {
  final Value<int> formId;
  final Value<int> typeId;
  final Value<int> slot;
  final Value<int> rowid;
  const PokemonFormTypeLinksCompanion({
    this.formId = const Value.absent(),
    this.typeId = const Value.absent(),
    this.slot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PokemonFormTypeLinksCompanion.insert({
    required int formId,
    required int typeId,
    required int slot,
    this.rowid = const Value.absent(),
  }) : formId = Value(formId),
       typeId = Value(typeId),
       slot = Value(slot);
  static Insertable<PokemonFormTypeLinkRow> custom({
    Expression<int>? formId,
    Expression<int>? typeId,
    Expression<int>? slot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (formId != null) 'form_id': formId,
      if (typeId != null) 'type_id': typeId,
      if (slot != null) 'slot': slot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PokemonFormTypeLinksCompanion copyWith({
    Value<int>? formId,
    Value<int>? typeId,
    Value<int>? slot,
    Value<int>? rowid,
  }) {
    return PokemonFormTypeLinksCompanion(
      formId: formId ?? this.formId,
      typeId: typeId ?? this.typeId,
      slot: slot ?? this.slot,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (formId.present) {
      map['form_id'] = Variable<int>(formId.value);
    }
    if (typeId.present) {
      map['type_id'] = Variable<int>(typeId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonFormTypeLinksCompanion(')
          ..write('formId: $formId, ')
          ..write('typeId: $typeId, ')
          ..write('slot: $slot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VersionGroupsTable extends VersionGroups
    with TableInfo<$VersionGroupsTable, VersionGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VersionGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _generationIdMeta = const VerificationMeta(
    'generationId',
  );
  @override
  late final GeneratedColumn<int> generationId = GeneratedColumn<int>(
    'generation_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, generationId, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'version_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<VersionGroupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('generation_id')) {
      context.handle(
        _generationIdMeta,
        generationId.isAcceptableOrUnknown(
          data['generation_id']!,
          _generationIdMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VersionGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VersionGroupRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      generationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generation_id'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      ),
    );
  }

  @override
  $VersionGroupsTable createAlias(String alias) {
    return $VersionGroupsTable(attachedDatabase, alias);
  }
}

class VersionGroupRow extends DataClass implements Insertable<VersionGroupRow> {
  final int id;
  final String name;
  final int? generationId;
  final int? sortOrder;
  const VersionGroupRow({
    required this.id,
    required this.name,
    this.generationId,
    this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || generationId != null) {
      map['generation_id'] = Variable<int>(generationId);
    }
    if (!nullToAbsent || sortOrder != null) {
      map['sort_order'] = Variable<int>(sortOrder);
    }
    return map;
  }

  VersionGroupsCompanion toCompanion(bool nullToAbsent) {
    return VersionGroupsCompanion(
      id: Value(id),
      name: Value(name),
      generationId: generationId == null && nullToAbsent
          ? const Value.absent()
          : Value(generationId),
      sortOrder: sortOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(sortOrder),
    );
  }

  factory VersionGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VersionGroupRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      generationId: serializer.fromJson<int?>(json['generationId']),
      sortOrder: serializer.fromJson<int?>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'generationId': serializer.toJson<int?>(generationId),
      'sortOrder': serializer.toJson<int?>(sortOrder),
    };
  }

  VersionGroupRow copyWith({
    int? id,
    String? name,
    Value<int?> generationId = const Value.absent(),
    Value<int?> sortOrder = const Value.absent(),
  }) => VersionGroupRow(
    id: id ?? this.id,
    name: name ?? this.name,
    generationId: generationId.present ? generationId.value : this.generationId,
    sortOrder: sortOrder.present ? sortOrder.value : this.sortOrder,
  );
  VersionGroupRow copyWithCompanion(VersionGroupsCompanion data) {
    return VersionGroupRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      generationId: data.generationId.present
          ? data.generationId.value
          : this.generationId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VersionGroupRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('generationId: $generationId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, generationId, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VersionGroupRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.generationId == this.generationId &&
          other.sortOrder == this.sortOrder);
}

class VersionGroupsCompanion extends UpdateCompanion<VersionGroupRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int?> generationId;
  final Value<int?> sortOrder;
  const VersionGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.generationId = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  VersionGroupsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.generationId = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : name = Value(name);
  static Insertable<VersionGroupRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? generationId,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (generationId != null) 'generation_id': generationId,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  VersionGroupsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int?>? generationId,
    Value<int?>? sortOrder,
  }) {
    return VersionGroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      generationId: generationId ?? this.generationId,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (generationId.present) {
      map['generation_id'] = Variable<int>(generationId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VersionGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('generationId: $generationId, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $MovesTable extends Moves with TableInfo<$MovesTable, MoveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _typeIdMeta = const VerificationMeta('typeId');
  @override
  late final GeneratedColumn<int> typeId = GeneratedColumn<int>(
    'type_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_types (id)',
    ),
  );
  static const VerificationMeta _damageClassMeta = const VerificationMeta(
    'damageClass',
  );
  @override
  late final GeneratedColumn<String> damageClass = GeneratedColumn<String>(
    'damage_class',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _powerMeta = const VerificationMeta('power');
  @override
  late final GeneratedColumn<int> power = GeneratedColumn<int>(
    'power',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMeta = const VerificationMeta(
    'accuracy',
  );
  @override
  late final GeneratedColumn<int> accuracy = GeneratedColumn<int>(
    'accuracy',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ppMeta = const VerificationMeta('pp');
  @override
  late final GeneratedColumn<int> pp = GeneratedColumn<int>(
    'pp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effectSummaryMeta = const VerificationMeta(
    'effectSummary',
  );
  @override
  late final GeneratedColumn<String> effectSummary = GeneratedColumn<String>(
    'effect_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    typeId,
    damageClass,
    power,
    accuracy,
    pp,
    priority,
    effectSummary,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type_id')) {
      context.handle(
        _typeIdMeta,
        typeId.isAcceptableOrUnknown(data['type_id']!, _typeIdMeta),
      );
    }
    if (data.containsKey('damage_class')) {
      context.handle(
        _damageClassMeta,
        damageClass.isAcceptableOrUnknown(
          data['damage_class']!,
          _damageClassMeta,
        ),
      );
    }
    if (data.containsKey('power')) {
      context.handle(
        _powerMeta,
        power.isAcceptableOrUnknown(data['power']!, _powerMeta),
      );
    }
    if (data.containsKey('accuracy')) {
      context.handle(
        _accuracyMeta,
        accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta),
      );
    }
    if (data.containsKey('pp')) {
      context.handle(_ppMeta, pp.isAcceptableOrUnknown(data['pp']!, _ppMeta));
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('effect_summary')) {
      context.handle(
        _effectSummaryMeta,
        effectSummary.isAcceptableOrUnknown(
          data['effect_summary']!,
          _effectSummaryMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoveRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      typeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type_id'],
      ),
      damageClass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}damage_class'],
      ),
      power: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}power'],
      ),
      accuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accuracy'],
      ),
      pp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pp'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      ),
      effectSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effect_summary'],
      ),
    );
  }

  @override
  $MovesTable createAlias(String alias) {
    return $MovesTable(attachedDatabase, alias);
  }
}

class MoveRow extends DataClass implements Insertable<MoveRow> {
  final int id;
  final String name;
  final int? typeId;
  final String? damageClass;
  final int? power;
  final int? accuracy;
  final int? pp;
  final int? priority;
  final String? effectSummary;
  const MoveRow({
    required this.id,
    required this.name,
    this.typeId,
    this.damageClass,
    this.power,
    this.accuracy,
    this.pp,
    this.priority,
    this.effectSummary,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || typeId != null) {
      map['type_id'] = Variable<int>(typeId);
    }
    if (!nullToAbsent || damageClass != null) {
      map['damage_class'] = Variable<String>(damageClass);
    }
    if (!nullToAbsent || power != null) {
      map['power'] = Variable<int>(power);
    }
    if (!nullToAbsent || accuracy != null) {
      map['accuracy'] = Variable<int>(accuracy);
    }
    if (!nullToAbsent || pp != null) {
      map['pp'] = Variable<int>(pp);
    }
    if (!nullToAbsent || priority != null) {
      map['priority'] = Variable<int>(priority);
    }
    if (!nullToAbsent || effectSummary != null) {
      map['effect_summary'] = Variable<String>(effectSummary);
    }
    return map;
  }

  MovesCompanion toCompanion(bool nullToAbsent) {
    return MovesCompanion(
      id: Value(id),
      name: Value(name),
      typeId: typeId == null && nullToAbsent
          ? const Value.absent()
          : Value(typeId),
      damageClass: damageClass == null && nullToAbsent
          ? const Value.absent()
          : Value(damageClass),
      power: power == null && nullToAbsent
          ? const Value.absent()
          : Value(power),
      accuracy: accuracy == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracy),
      pp: pp == null && nullToAbsent ? const Value.absent() : Value(pp),
      priority: priority == null && nullToAbsent
          ? const Value.absent()
          : Value(priority),
      effectSummary: effectSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(effectSummary),
    );
  }

  factory MoveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoveRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      typeId: serializer.fromJson<int?>(json['typeId']),
      damageClass: serializer.fromJson<String?>(json['damageClass']),
      power: serializer.fromJson<int?>(json['power']),
      accuracy: serializer.fromJson<int?>(json['accuracy']),
      pp: serializer.fromJson<int?>(json['pp']),
      priority: serializer.fromJson<int?>(json['priority']),
      effectSummary: serializer.fromJson<String?>(json['effectSummary']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'typeId': serializer.toJson<int?>(typeId),
      'damageClass': serializer.toJson<String?>(damageClass),
      'power': serializer.toJson<int?>(power),
      'accuracy': serializer.toJson<int?>(accuracy),
      'pp': serializer.toJson<int?>(pp),
      'priority': serializer.toJson<int?>(priority),
      'effectSummary': serializer.toJson<String?>(effectSummary),
    };
  }

  MoveRow copyWith({
    int? id,
    String? name,
    Value<int?> typeId = const Value.absent(),
    Value<String?> damageClass = const Value.absent(),
    Value<int?> power = const Value.absent(),
    Value<int?> accuracy = const Value.absent(),
    Value<int?> pp = const Value.absent(),
    Value<int?> priority = const Value.absent(),
    Value<String?> effectSummary = const Value.absent(),
  }) => MoveRow(
    id: id ?? this.id,
    name: name ?? this.name,
    typeId: typeId.present ? typeId.value : this.typeId,
    damageClass: damageClass.present ? damageClass.value : this.damageClass,
    power: power.present ? power.value : this.power,
    accuracy: accuracy.present ? accuracy.value : this.accuracy,
    pp: pp.present ? pp.value : this.pp,
    priority: priority.present ? priority.value : this.priority,
    effectSummary: effectSummary.present
        ? effectSummary.value
        : this.effectSummary,
  );
  MoveRow copyWithCompanion(MovesCompanion data) {
    return MoveRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      typeId: data.typeId.present ? data.typeId.value : this.typeId,
      damageClass: data.damageClass.present
          ? data.damageClass.value
          : this.damageClass,
      power: data.power.present ? data.power.value : this.power,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      pp: data.pp.present ? data.pp.value : this.pp,
      priority: data.priority.present ? data.priority.value : this.priority,
      effectSummary: data.effectSummary.present
          ? data.effectSummary.value
          : this.effectSummary,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoveRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('typeId: $typeId, ')
          ..write('damageClass: $damageClass, ')
          ..write('power: $power, ')
          ..write('accuracy: $accuracy, ')
          ..write('pp: $pp, ')
          ..write('priority: $priority, ')
          ..write('effectSummary: $effectSummary')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    typeId,
    damageClass,
    power,
    accuracy,
    pp,
    priority,
    effectSummary,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoveRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.typeId == this.typeId &&
          other.damageClass == this.damageClass &&
          other.power == this.power &&
          other.accuracy == this.accuracy &&
          other.pp == this.pp &&
          other.priority == this.priority &&
          other.effectSummary == this.effectSummary);
}

class MovesCompanion extends UpdateCompanion<MoveRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int?> typeId;
  final Value<String?> damageClass;
  final Value<int?> power;
  final Value<int?> accuracy;
  final Value<int?> pp;
  final Value<int?> priority;
  final Value<String?> effectSummary;
  const MovesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.typeId = const Value.absent(),
    this.damageClass = const Value.absent(),
    this.power = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.pp = const Value.absent(),
    this.priority = const Value.absent(),
    this.effectSummary = const Value.absent(),
  });
  MovesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.typeId = const Value.absent(),
    this.damageClass = const Value.absent(),
    this.power = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.pp = const Value.absent(),
    this.priority = const Value.absent(),
    this.effectSummary = const Value.absent(),
  }) : name = Value(name);
  static Insertable<MoveRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? typeId,
    Expression<String>? damageClass,
    Expression<int>? power,
    Expression<int>? accuracy,
    Expression<int>? pp,
    Expression<int>? priority,
    Expression<String>? effectSummary,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (typeId != null) 'type_id': typeId,
      if (damageClass != null) 'damage_class': damageClass,
      if (power != null) 'power': power,
      if (accuracy != null) 'accuracy': accuracy,
      if (pp != null) 'pp': pp,
      if (priority != null) 'priority': priority,
      if (effectSummary != null) 'effect_summary': effectSummary,
    });
  }

  MovesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int?>? typeId,
    Value<String?>? damageClass,
    Value<int?>? power,
    Value<int?>? accuracy,
    Value<int?>? pp,
    Value<int?>? priority,
    Value<String?>? effectSummary,
  }) {
    return MovesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      typeId: typeId ?? this.typeId,
      damageClass: damageClass ?? this.damageClass,
      power: power ?? this.power,
      accuracy: accuracy ?? this.accuracy,
      pp: pp ?? this.pp,
      priority: priority ?? this.priority,
      effectSummary: effectSummary ?? this.effectSummary,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (typeId.present) {
      map['type_id'] = Variable<int>(typeId.value);
    }
    if (damageClass.present) {
      map['damage_class'] = Variable<String>(damageClass.value);
    }
    if (power.present) {
      map['power'] = Variable<int>(power.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<int>(accuracy.value);
    }
    if (pp.present) {
      map['pp'] = Variable<int>(pp.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (effectSummary.present) {
      map['effect_summary'] = Variable<String>(effectSummary.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('typeId: $typeId, ')
          ..write('damageClass: $damageClass, ')
          ..write('power: $power, ')
          ..write('accuracy: $accuracy, ')
          ..write('pp: $pp, ')
          ..write('priority: $priority, ')
          ..write('effectSummary: $effectSummary')
          ..write(')'))
        .toString();
  }
}

class $MoveLearnMethodsTable extends MoveLearnMethods
    with TableInfo<$MoveLearnMethodsTable, MoveLearnMethodRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoveLearnMethodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'move_learn_methods';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoveLearnMethodRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoveLearnMethodRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoveLearnMethodRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $MoveLearnMethodsTable createAlias(String alias) {
    return $MoveLearnMethodsTable(attachedDatabase, alias);
  }
}

class MoveLearnMethodRow extends DataClass
    implements Insertable<MoveLearnMethodRow> {
  final int id;
  final String name;
  const MoveLearnMethodRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  MoveLearnMethodsCompanion toCompanion(bool nullToAbsent) {
    return MoveLearnMethodsCompanion(id: Value(id), name: Value(name));
  }

  factory MoveLearnMethodRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoveLearnMethodRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  MoveLearnMethodRow copyWith({int? id, String? name}) =>
      MoveLearnMethodRow(id: id ?? this.id, name: name ?? this.name);
  MoveLearnMethodRow copyWithCompanion(MoveLearnMethodsCompanion data) {
    return MoveLearnMethodRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoveLearnMethodRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoveLearnMethodRow &&
          other.id == this.id &&
          other.name == this.name);
}

class MoveLearnMethodsCompanion extends UpdateCompanion<MoveLearnMethodRow> {
  final Value<int> id;
  final Value<String> name;
  const MoveLearnMethodsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  MoveLearnMethodsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<MoveLearnMethodRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  MoveLearnMethodsCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return MoveLearnMethodsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoveLearnMethodsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $PokemonMoveLinksTable extends PokemonMoveLinks
    with TableInfo<$PokemonMoveLinksTable, PokemonMoveLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PokemonMoveLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pokemonIdMeta = const VerificationMeta(
    'pokemonId',
  );
  @override
  late final GeneratedColumn<int> pokemonId = GeneratedColumn<int>(
    'pokemon_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemons (id)',
    ),
  );
  static const VerificationMeta _moveIdMeta = const VerificationMeta('moveId');
  @override
  late final GeneratedColumn<int> moveId = GeneratedColumn<int>(
    'move_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES moves (id)',
    ),
  );
  static const VerificationMeta _versionGroupIdMeta = const VerificationMeta(
    'versionGroupId',
  );
  @override
  late final GeneratedColumn<int> versionGroupId = GeneratedColumn<int>(
    'version_group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES version_groups (id)',
    ),
  );
  static const VerificationMeta _learnMethodIdMeta = const VerificationMeta(
    'learnMethodId',
  );
  @override
  late final GeneratedColumn<int> learnMethodId = GeneratedColumn<int>(
    'learn_method_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES move_learn_methods (id)',
    ),
  );
  static const VerificationMeta _levelLearnedMeta = const VerificationMeta(
    'levelLearned',
  );
  @override
  late final GeneratedColumn<int> levelLearned = GeneratedColumn<int>(
    'level_learned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (level_learned >= 0)',
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    pokemonId,
    moveId,
    versionGroupId,
    learnMethodId,
    levelLearned,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pokemon_move_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<PokemonMoveLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pokemon_id')) {
      context.handle(
        _pokemonIdMeta,
        pokemonId.isAcceptableOrUnknown(data['pokemon_id']!, _pokemonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pokemonIdMeta);
    }
    if (data.containsKey('move_id')) {
      context.handle(
        _moveIdMeta,
        moveId.isAcceptableOrUnknown(data['move_id']!, _moveIdMeta),
      );
    } else if (isInserting) {
      context.missing(_moveIdMeta);
    }
    if (data.containsKey('version_group_id')) {
      context.handle(
        _versionGroupIdMeta,
        versionGroupId.isAcceptableOrUnknown(
          data['version_group_id']!,
          _versionGroupIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versionGroupIdMeta);
    }
    if (data.containsKey('learn_method_id')) {
      context.handle(
        _learnMethodIdMeta,
        learnMethodId.isAcceptableOrUnknown(
          data['learn_method_id']!,
          _learnMethodIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_learnMethodIdMeta);
    }
    if (data.containsKey('level_learned')) {
      context.handle(
        _levelLearnedMeta,
        levelLearned.isAcceptableOrUnknown(
          data['level_learned']!,
          _levelLearnedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_levelLearnedMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    pokemonId,
    moveId,
    versionGroupId,
    learnMethodId,
    levelLearned,
  };
  @override
  PokemonMoveLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PokemonMoveLinkRow(
      pokemonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pokemon_id'],
      )!,
      moveId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}move_id'],
      )!,
      versionGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_group_id'],
      )!,
      learnMethodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}learn_method_id'],
      )!,
      levelLearned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level_learned'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      ),
    );
  }

  @override
  $PokemonMoveLinksTable createAlias(String alias) {
    return $PokemonMoveLinksTable(attachedDatabase, alias);
  }
}

class PokemonMoveLinkRow extends DataClass
    implements Insertable<PokemonMoveLinkRow> {
  final int pokemonId;
  final int moveId;
  final int versionGroupId;
  final int learnMethodId;
  final int levelLearned;
  final int? sortOrder;
  const PokemonMoveLinkRow({
    required this.pokemonId,
    required this.moveId,
    required this.versionGroupId,
    required this.learnMethodId,
    required this.levelLearned,
    this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pokemon_id'] = Variable<int>(pokemonId);
    map['move_id'] = Variable<int>(moveId);
    map['version_group_id'] = Variable<int>(versionGroupId);
    map['learn_method_id'] = Variable<int>(learnMethodId);
    map['level_learned'] = Variable<int>(levelLearned);
    if (!nullToAbsent || sortOrder != null) {
      map['sort_order'] = Variable<int>(sortOrder);
    }
    return map;
  }

  PokemonMoveLinksCompanion toCompanion(bool nullToAbsent) {
    return PokemonMoveLinksCompanion(
      pokemonId: Value(pokemonId),
      moveId: Value(moveId),
      versionGroupId: Value(versionGroupId),
      learnMethodId: Value(learnMethodId),
      levelLearned: Value(levelLearned),
      sortOrder: sortOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(sortOrder),
    );
  }

  factory PokemonMoveLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PokemonMoveLinkRow(
      pokemonId: serializer.fromJson<int>(json['pokemonId']),
      moveId: serializer.fromJson<int>(json['moveId']),
      versionGroupId: serializer.fromJson<int>(json['versionGroupId']),
      learnMethodId: serializer.fromJson<int>(json['learnMethodId']),
      levelLearned: serializer.fromJson<int>(json['levelLearned']),
      sortOrder: serializer.fromJson<int?>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pokemonId': serializer.toJson<int>(pokemonId),
      'moveId': serializer.toJson<int>(moveId),
      'versionGroupId': serializer.toJson<int>(versionGroupId),
      'learnMethodId': serializer.toJson<int>(learnMethodId),
      'levelLearned': serializer.toJson<int>(levelLearned),
      'sortOrder': serializer.toJson<int?>(sortOrder),
    };
  }

  PokemonMoveLinkRow copyWith({
    int? pokemonId,
    int? moveId,
    int? versionGroupId,
    int? learnMethodId,
    int? levelLearned,
    Value<int?> sortOrder = const Value.absent(),
  }) => PokemonMoveLinkRow(
    pokemonId: pokemonId ?? this.pokemonId,
    moveId: moveId ?? this.moveId,
    versionGroupId: versionGroupId ?? this.versionGroupId,
    learnMethodId: learnMethodId ?? this.learnMethodId,
    levelLearned: levelLearned ?? this.levelLearned,
    sortOrder: sortOrder.present ? sortOrder.value : this.sortOrder,
  );
  PokemonMoveLinkRow copyWithCompanion(PokemonMoveLinksCompanion data) {
    return PokemonMoveLinkRow(
      pokemonId: data.pokemonId.present ? data.pokemonId.value : this.pokemonId,
      moveId: data.moveId.present ? data.moveId.value : this.moveId,
      versionGroupId: data.versionGroupId.present
          ? data.versionGroupId.value
          : this.versionGroupId,
      learnMethodId: data.learnMethodId.present
          ? data.learnMethodId.value
          : this.learnMethodId,
      levelLearned: data.levelLearned.present
          ? data.levelLearned.value
          : this.levelLearned,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PokemonMoveLinkRow(')
          ..write('pokemonId: $pokemonId, ')
          ..write('moveId: $moveId, ')
          ..write('versionGroupId: $versionGroupId, ')
          ..write('learnMethodId: $learnMethodId, ')
          ..write('levelLearned: $levelLearned, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    pokemonId,
    moveId,
    versionGroupId,
    learnMethodId,
    levelLearned,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PokemonMoveLinkRow &&
          other.pokemonId == this.pokemonId &&
          other.moveId == this.moveId &&
          other.versionGroupId == this.versionGroupId &&
          other.learnMethodId == this.learnMethodId &&
          other.levelLearned == this.levelLearned &&
          other.sortOrder == this.sortOrder);
}

class PokemonMoveLinksCompanion extends UpdateCompanion<PokemonMoveLinkRow> {
  final Value<int> pokemonId;
  final Value<int> moveId;
  final Value<int> versionGroupId;
  final Value<int> learnMethodId;
  final Value<int> levelLearned;
  final Value<int?> sortOrder;
  final Value<int> rowid;
  const PokemonMoveLinksCompanion({
    this.pokemonId = const Value.absent(),
    this.moveId = const Value.absent(),
    this.versionGroupId = const Value.absent(),
    this.learnMethodId = const Value.absent(),
    this.levelLearned = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PokemonMoveLinksCompanion.insert({
    required int pokemonId,
    required int moveId,
    required int versionGroupId,
    required int learnMethodId,
    required int levelLearned,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : pokemonId = Value(pokemonId),
       moveId = Value(moveId),
       versionGroupId = Value(versionGroupId),
       learnMethodId = Value(learnMethodId),
       levelLearned = Value(levelLearned);
  static Insertable<PokemonMoveLinkRow> custom({
    Expression<int>? pokemonId,
    Expression<int>? moveId,
    Expression<int>? versionGroupId,
    Expression<int>? learnMethodId,
    Expression<int>? levelLearned,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pokemonId != null) 'pokemon_id': pokemonId,
      if (moveId != null) 'move_id': moveId,
      if (versionGroupId != null) 'version_group_id': versionGroupId,
      if (learnMethodId != null) 'learn_method_id': learnMethodId,
      if (levelLearned != null) 'level_learned': levelLearned,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PokemonMoveLinksCompanion copyWith({
    Value<int>? pokemonId,
    Value<int>? moveId,
    Value<int>? versionGroupId,
    Value<int>? learnMethodId,
    Value<int>? levelLearned,
    Value<int?>? sortOrder,
    Value<int>? rowid,
  }) {
    return PokemonMoveLinksCompanion(
      pokemonId: pokemonId ?? this.pokemonId,
      moveId: moveId ?? this.moveId,
      versionGroupId: versionGroupId ?? this.versionGroupId,
      learnMethodId: learnMethodId ?? this.learnMethodId,
      levelLearned: levelLearned ?? this.levelLearned,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pokemonId.present) {
      map['pokemon_id'] = Variable<int>(pokemonId.value);
    }
    if (moveId.present) {
      map['move_id'] = Variable<int>(moveId.value);
    }
    if (versionGroupId.present) {
      map['version_group_id'] = Variable<int>(versionGroupId.value);
    }
    if (learnMethodId.present) {
      map['learn_method_id'] = Variable<int>(learnMethodId.value);
    }
    if (levelLearned.present) {
      map['level_learned'] = Variable<int>(levelLearned.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PokemonMoveLinksCompanion(')
          ..write('pokemonId: $pokemonId, ')
          ..write('moveId: $moveId, ')
          ..write('versionGroupId: $versionGroupId, ')
          ..write('learnMethodId: $learnMethodId, ')
          ..write('levelLearned: $levelLearned, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TypeDamageRelationsTable extends TypeDamageRelations
    with TableInfo<$TypeDamageRelationsTable, TypeDamageRelationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TypeDamageRelationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _attackingTypeIdMeta = const VerificationMeta(
    'attackingTypeId',
  );
  @override
  late final GeneratedColumn<int> attackingTypeId = GeneratedColumn<int>(
    'attacking_type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_types (id)',
    ),
  );
  static const VerificationMeta _defendingTypeIdMeta = const VerificationMeta(
    'defendingTypeId',
  );
  @override
  late final GeneratedColumn<int> defendingTypeId = GeneratedColumn<int>(
    'defending_type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pokemon_types (id)',
    ),
  );
  static const VerificationMeta _damageFactorMeta = const VerificationMeta(
    'damageFactor',
  );
  @override
  late final GeneratedColumn<int> damageFactor = GeneratedColumn<int>(
    'damage_factor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (damage_factor IN (0, 50, 100, 200))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    attackingTypeId,
    defendingTypeId,
    damageFactor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'type_damage_relations';
  @override
  VerificationContext validateIntegrity(
    Insertable<TypeDamageRelationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('attacking_type_id')) {
      context.handle(
        _attackingTypeIdMeta,
        attackingTypeId.isAcceptableOrUnknown(
          data['attacking_type_id']!,
          _attackingTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attackingTypeIdMeta);
    }
    if (data.containsKey('defending_type_id')) {
      context.handle(
        _defendingTypeIdMeta,
        defendingTypeId.isAcceptableOrUnknown(
          data['defending_type_id']!,
          _defendingTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defendingTypeIdMeta);
    }
    if (data.containsKey('damage_factor')) {
      context.handle(
        _damageFactorMeta,
        damageFactor.isAcceptableOrUnknown(
          data['damage_factor']!,
          _damageFactorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_damageFactorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {attackingTypeId, defendingTypeId};
  @override
  TypeDamageRelationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TypeDamageRelationRow(
      attackingTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attacking_type_id'],
      )!,
      defendingTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}defending_type_id'],
      )!,
      damageFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}damage_factor'],
      )!,
    );
  }

  @override
  $TypeDamageRelationsTable createAlias(String alias) {
    return $TypeDamageRelationsTable(attachedDatabase, alias);
  }
}

class TypeDamageRelationRow extends DataClass
    implements Insertable<TypeDamageRelationRow> {
  final int attackingTypeId;
  final int defendingTypeId;
  final int damageFactor;
  const TypeDamageRelationRow({
    required this.attackingTypeId,
    required this.defendingTypeId,
    required this.damageFactor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['attacking_type_id'] = Variable<int>(attackingTypeId);
    map['defending_type_id'] = Variable<int>(defendingTypeId);
    map['damage_factor'] = Variable<int>(damageFactor);
    return map;
  }

  TypeDamageRelationsCompanion toCompanion(bool nullToAbsent) {
    return TypeDamageRelationsCompanion(
      attackingTypeId: Value(attackingTypeId),
      defendingTypeId: Value(defendingTypeId),
      damageFactor: Value(damageFactor),
    );
  }

  factory TypeDamageRelationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TypeDamageRelationRow(
      attackingTypeId: serializer.fromJson<int>(json['attackingTypeId']),
      defendingTypeId: serializer.fromJson<int>(json['defendingTypeId']),
      damageFactor: serializer.fromJson<int>(json['damageFactor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'attackingTypeId': serializer.toJson<int>(attackingTypeId),
      'defendingTypeId': serializer.toJson<int>(defendingTypeId),
      'damageFactor': serializer.toJson<int>(damageFactor),
    };
  }

  TypeDamageRelationRow copyWith({
    int? attackingTypeId,
    int? defendingTypeId,
    int? damageFactor,
  }) => TypeDamageRelationRow(
    attackingTypeId: attackingTypeId ?? this.attackingTypeId,
    defendingTypeId: defendingTypeId ?? this.defendingTypeId,
    damageFactor: damageFactor ?? this.damageFactor,
  );
  TypeDamageRelationRow copyWithCompanion(TypeDamageRelationsCompanion data) {
    return TypeDamageRelationRow(
      attackingTypeId: data.attackingTypeId.present
          ? data.attackingTypeId.value
          : this.attackingTypeId,
      defendingTypeId: data.defendingTypeId.present
          ? data.defendingTypeId.value
          : this.defendingTypeId,
      damageFactor: data.damageFactor.present
          ? data.damageFactor.value
          : this.damageFactor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TypeDamageRelationRow(')
          ..write('attackingTypeId: $attackingTypeId, ')
          ..write('defendingTypeId: $defendingTypeId, ')
          ..write('damageFactor: $damageFactor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(attackingTypeId, defendingTypeId, damageFactor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TypeDamageRelationRow &&
          other.attackingTypeId == this.attackingTypeId &&
          other.defendingTypeId == this.defendingTypeId &&
          other.damageFactor == this.damageFactor);
}

class TypeDamageRelationsCompanion
    extends UpdateCompanion<TypeDamageRelationRow> {
  final Value<int> attackingTypeId;
  final Value<int> defendingTypeId;
  final Value<int> damageFactor;
  final Value<int> rowid;
  const TypeDamageRelationsCompanion({
    this.attackingTypeId = const Value.absent(),
    this.defendingTypeId = const Value.absent(),
    this.damageFactor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TypeDamageRelationsCompanion.insert({
    required int attackingTypeId,
    required int defendingTypeId,
    required int damageFactor,
    this.rowid = const Value.absent(),
  }) : attackingTypeId = Value(attackingTypeId),
       defendingTypeId = Value(defendingTypeId),
       damageFactor = Value(damageFactor);
  static Insertable<TypeDamageRelationRow> custom({
    Expression<int>? attackingTypeId,
    Expression<int>? defendingTypeId,
    Expression<int>? damageFactor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (attackingTypeId != null) 'attacking_type_id': attackingTypeId,
      if (defendingTypeId != null) 'defending_type_id': defendingTypeId,
      if (damageFactor != null) 'damage_factor': damageFactor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TypeDamageRelationsCompanion copyWith({
    Value<int>? attackingTypeId,
    Value<int>? defendingTypeId,
    Value<int>? damageFactor,
    Value<int>? rowid,
  }) {
    return TypeDamageRelationsCompanion(
      attackingTypeId: attackingTypeId ?? this.attackingTypeId,
      defendingTypeId: defendingTypeId ?? this.defendingTypeId,
      damageFactor: damageFactor ?? this.damageFactor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (attackingTypeId.present) {
      map['attacking_type_id'] = Variable<int>(attackingTypeId.value);
    }
    if (defendingTypeId.present) {
      map['defending_type_id'] = Variable<int>(defendingTypeId.value);
    }
    if (damageFactor.present) {
      map['damage_factor'] = Variable<int>(damageFactor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TypeDamageRelationsCompanion(')
          ..write('attackingTypeId: $attackingTypeId, ')
          ..write('defendingTypeId: $defendingTypeId, ')
          ..write('damageFactor: $damageFactor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TriviaGamesTable extends TriviaGames
    with TableInfo<$TriviaGamesTable, TriviaGameRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TriviaGamesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _playedAtMeta = const VerificationMeta(
    'playedAt',
  );
  @override
  late final GeneratedColumn<DateTime> playedAt = GeneratedColumn<DateTime>(
    'played_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctAnswersMeta = const VerificationMeta(
    'correctAnswers',
  );
  @override
  late final GeneratedColumn<int> correctAnswers = GeneratedColumn<int>(
    'correct_answers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalQuestionsMeta = const VerificationMeta(
    'totalQuestions',
  );
  @override
  late final GeneratedColumn<int> totalQuestions = GeneratedColumn<int>(
    'total_questions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    playedAt,
    score,
    correctAnswers,
    totalQuestions,
    durationSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trivia_games';
  @override
  VerificationContext validateIntegrity(
    Insertable<TriviaGameRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('played_at')) {
      context.handle(
        _playedAtMeta,
        playedAt.isAcceptableOrUnknown(data['played_at']!, _playedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_playedAtMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('correct_answers')) {
      context.handle(
        _correctAnswersMeta,
        correctAnswers.isAcceptableOrUnknown(
          data['correct_answers']!,
          _correctAnswersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctAnswersMeta);
    }
    if (data.containsKey('total_questions')) {
      context.handle(
        _totalQuestionsMeta,
        totalQuestions.isAcceptableOrUnknown(
          data['total_questions']!,
          _totalQuestionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalQuestionsMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TriviaGameRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TriviaGameRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}played_at'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      correctAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_answers'],
      )!,
      totalQuestions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_questions'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
    );
  }

  @override
  $TriviaGamesTable createAlias(String alias) {
    return $TriviaGamesTable(attachedDatabase, alias);
  }
}

class TriviaGameRow extends DataClass implements Insertable<TriviaGameRow> {
  final int id;
  final DateTime playedAt;
  final int score;
  final int correctAnswers;
  final int totalQuestions;
  final int? durationSeconds;
  const TriviaGameRow({
    required this.id,
    required this.playedAt,
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
    this.durationSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['played_at'] = Variable<DateTime>(playedAt);
    map['score'] = Variable<int>(score);
    map['correct_answers'] = Variable<int>(correctAnswers);
    map['total_questions'] = Variable<int>(totalQuestions);
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    return map;
  }

  TriviaGamesCompanion toCompanion(bool nullToAbsent) {
    return TriviaGamesCompanion(
      id: Value(id),
      playedAt: Value(playedAt),
      score: Value(score),
      correctAnswers: Value(correctAnswers),
      totalQuestions: Value(totalQuestions),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
    );
  }

  factory TriviaGameRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TriviaGameRow(
      id: serializer.fromJson<int>(json['id']),
      playedAt: serializer.fromJson<DateTime>(json['playedAt']),
      score: serializer.fromJson<int>(json['score']),
      correctAnswers: serializer.fromJson<int>(json['correctAnswers']),
      totalQuestions: serializer.fromJson<int>(json['totalQuestions']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playedAt': serializer.toJson<DateTime>(playedAt),
      'score': serializer.toJson<int>(score),
      'correctAnswers': serializer.toJson<int>(correctAnswers),
      'totalQuestions': serializer.toJson<int>(totalQuestions),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
    };
  }

  TriviaGameRow copyWith({
    int? id,
    DateTime? playedAt,
    int? score,
    int? correctAnswers,
    int? totalQuestions,
    Value<int?> durationSeconds = const Value.absent(),
  }) => TriviaGameRow(
    id: id ?? this.id,
    playedAt: playedAt ?? this.playedAt,
    score: score ?? this.score,
    correctAnswers: correctAnswers ?? this.correctAnswers,
    totalQuestions: totalQuestions ?? this.totalQuestions,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
  );
  TriviaGameRow copyWithCompanion(TriviaGamesCompanion data) {
    return TriviaGameRow(
      id: data.id.present ? data.id.value : this.id,
      playedAt: data.playedAt.present ? data.playedAt.value : this.playedAt,
      score: data.score.present ? data.score.value : this.score,
      correctAnswers: data.correctAnswers.present
          ? data.correctAnswers.value
          : this.correctAnswers,
      totalQuestions: data.totalQuestions.present
          ? data.totalQuestions.value
          : this.totalQuestions,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TriviaGameRow(')
          ..write('id: $id, ')
          ..write('playedAt: $playedAt, ')
          ..write('score: $score, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('durationSeconds: $durationSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    playedAt,
    score,
    correctAnswers,
    totalQuestions,
    durationSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TriviaGameRow &&
          other.id == this.id &&
          other.playedAt == this.playedAt &&
          other.score == this.score &&
          other.correctAnswers == this.correctAnswers &&
          other.totalQuestions == this.totalQuestions &&
          other.durationSeconds == this.durationSeconds);
}

class TriviaGamesCompanion extends UpdateCompanion<TriviaGameRow> {
  final Value<int> id;
  final Value<DateTime> playedAt;
  final Value<int> score;
  final Value<int> correctAnswers;
  final Value<int> totalQuestions;
  final Value<int?> durationSeconds;
  const TriviaGamesCompanion({
    this.id = const Value.absent(),
    this.playedAt = const Value.absent(),
    this.score = const Value.absent(),
    this.correctAnswers = const Value.absent(),
    this.totalQuestions = const Value.absent(),
    this.durationSeconds = const Value.absent(),
  });
  TriviaGamesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime playedAt,
    required int score,
    required int correctAnswers,
    required int totalQuestions,
    this.durationSeconds = const Value.absent(),
  }) : playedAt = Value(playedAt),
       score = Value(score),
       correctAnswers = Value(correctAnswers),
       totalQuestions = Value(totalQuestions);
  static Insertable<TriviaGameRow> custom({
    Expression<int>? id,
    Expression<DateTime>? playedAt,
    Expression<int>? score,
    Expression<int>? correctAnswers,
    Expression<int>? totalQuestions,
    Expression<int>? durationSeconds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playedAt != null) 'played_at': playedAt,
      if (score != null) 'score': score,
      if (correctAnswers != null) 'correct_answers': correctAnswers,
      if (totalQuestions != null) 'total_questions': totalQuestions,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
    });
  }

  TriviaGamesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? playedAt,
    Value<int>? score,
    Value<int>? correctAnswers,
    Value<int>? totalQuestions,
    Value<int?>? durationSeconds,
  }) {
    return TriviaGamesCompanion(
      id: id ?? this.id,
      playedAt: playedAt ?? this.playedAt,
      score: score ?? this.score,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playedAt.present) {
      map['played_at'] = Variable<DateTime>(playedAt.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (correctAnswers.present) {
      map['correct_answers'] = Variable<int>(correctAnswers.value);
    }
    if (totalQuestions.present) {
      map['total_questions'] = Variable<int>(totalQuestions.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TriviaGamesCompanion(')
          ..write('id: $id, ')
          ..write('playedAt: $playedAt, ')
          ..write('score: $score, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('durationSeconds: $durationSeconds')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PokemonsTable pokemons = $PokemonsTable(this);
  late final $PokemonTypesTable pokemonTypes = $PokemonTypesTable(this);
  late final $PokemonTypeLinksTable pokemonTypeLinks = $PokemonTypeLinksTable(
    this,
  );
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $SyncRecordsTable syncRecords = $SyncRecordsTable(this);
  late final $PokemonDetailsTable pokemonDetails = $PokemonDetailsTable(this);
  late final $AbilitiesTable abilities = $AbilitiesTable(this);
  late final $PokemonAbilityLinksTable pokemonAbilityLinks =
      $PokemonAbilityLinksTable(this);
  late final $PokemonSpeciesTable pokemonSpecies = $PokemonSpeciesTable(this);
  late final $EggGroupsTable eggGroups = $EggGroupsTable(this);
  late final $SpeciesEggGroupLinksTable speciesEggGroupLinks =
      $SpeciesEggGroupLinksTable(this);
  late final $PokemonEvolutionsTable pokemonEvolutions =
      $PokemonEvolutionsTable(this);
  late final $PokemonVarietiesTable pokemonVarieties = $PokemonVarietiesTable(
    this,
  );
  late final $PokemonFormsTable pokemonForms = $PokemonFormsTable(this);
  late final $PokemonFormTypeLinksTable pokemonFormTypeLinks =
      $PokemonFormTypeLinksTable(this);
  late final $VersionGroupsTable versionGroups = $VersionGroupsTable(this);
  late final $MovesTable moves = $MovesTable(this);
  late final $MoveLearnMethodsTable moveLearnMethods = $MoveLearnMethodsTable(
    this,
  );
  late final $PokemonMoveLinksTable pokemonMoveLinks = $PokemonMoveLinksTable(
    this,
  );
  late final $TypeDamageRelationsTable typeDamageRelations =
      $TypeDamageRelationsTable(this);
  late final $TriviaGamesTable triviaGames = $TriviaGamesTable(this);
  late final Index idxPokemonName = Index(
    'idx_pokemon_name',
    'CREATE INDEX idx_pokemon_name ON pokemons (name)',
  );
  late final Index idxPokemonNumber = Index(
    'idx_pokemon_number',
    'CREATE INDEX idx_pokemon_number ON pokemons (national_dex_number)',
  );
  late final Index idxAbilityName = Index(
    'idx_ability_name',
    'CREATE INDEX idx_ability_name ON abilities (name)',
  );
  late final Index idxSpeciesEvolutionChain = Index(
    'idx_species_evolution_chain',
    'CREATE INDEX idx_species_evolution_chain ON pokemon_species (evolution_chain_id)',
  );
  late final Index idxEvolutionFromSpecies = Index(
    'idx_evolution_from_species',
    'CREATE INDEX idx_evolution_from_species ON pokemon_evolutions (from_species_id)',
  );
  late final Index idxEvolutionToSpecies = Index(
    'idx_evolution_to_species',
    'CREATE INDEX idx_evolution_to_species ON pokemon_evolutions (to_species_id)',
  );
  late final Index idxVarietySpecies = Index(
    'idx_variety_species',
    'CREATE INDEX idx_variety_species ON pokemon_varieties (species_id)',
  );
  late final Index idxFormPokemon = Index(
    'idx_form_pokemon',
    'CREATE INDEX idx_form_pokemon ON pokemon_forms (pokemon_id)',
  );
  late final Index idxMoveName = Index(
    'idx_move_name',
    'CREATE INDEX idx_move_name ON moves (name)',
  );
  late final Index idxPokemonMovesFilter = Index(
    'idx_pokemon_moves_filter',
    'CREATE INDEX idx_pokemon_moves_filter ON pokemon_move_links (pokemon_id, version_group_id, learn_method_id)',
  );
  late final Index idxDamageDefendingType = Index(
    'idx_damage_defending_type',
    'CREATE INDEX idx_damage_defending_type ON type_damage_relations (defending_type_id)',
  );
  late final Index idxTriviaGamesScore = Index(
    'idx_trivia_games_score',
    'CREATE INDEX idx_trivia_games_score ON trivia_games (score)',
  );
  late final Index idxTriviaGamesPlayedAt = Index(
    'idx_trivia_games_played_at',
    'CREATE INDEX idx_trivia_games_played_at ON trivia_games (played_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    pokemons,
    pokemonTypes,
    pokemonTypeLinks,
    favorites,
    syncRecords,
    pokemonDetails,
    abilities,
    pokemonAbilityLinks,
    pokemonSpecies,
    eggGroups,
    speciesEggGroupLinks,
    pokemonEvolutions,
    pokemonVarieties,
    pokemonForms,
    pokemonFormTypeLinks,
    versionGroups,
    moves,
    moveLearnMethods,
    pokemonMoveLinks,
    typeDamageRelations,
    triviaGames,
    idxPokemonName,
    idxPokemonNumber,
    idxAbilityName,
    idxSpeciesEvolutionChain,
    idxEvolutionFromSpecies,
    idxEvolutionToSpecies,
    idxVarietySpecies,
    idxFormPokemon,
    idxMoveName,
    idxPokemonMovesFilter,
    idxDamageDefendingType,
    idxTriviaGamesScore,
    idxTriviaGamesPlayedAt,
  ];
}

typedef $$PokemonsTableCreateCompanionBuilder = PokemonsCompanion Function({
  Value<int> id,
  required int nationalDexNumber,
  required String name,
  Value<String?> artworkUrl,
  Value<String?> spriteUrl,
  Value<DateTime?> updatedAt,
});
typedef $$PokemonsTableUpdateCompanionBuilder = PokemonsCompanion Function({
  Value<int> id,
  Value<int> nationalDexNumber,
  Value<String> name,
  Value<String?> artworkUrl,
  Value<String?> spriteUrl,
  Value<DateTime?> updatedAt,
});

final class $$PokemonsTableReferences
    extends BaseReferences<_$AppDatabase, $PokemonsTable, PokemonRow> {
  $$PokemonsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PokemonTypeLinksTable, List<PokemonTypeLink>>
  _pokemonTypeLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pokemonTypeLinks,
    aliasName: 'pokemons__id__pokemon_type_links__pokemon_id',
  );

  $$PokemonTypeLinksTableProcessedTableManager get pokemonTypeLinksRefs {
    final manager = $$PokemonTypeLinksTableTableManager(
      $_db,
      $_db.pokemonTypeLinks,
    ).filter((f) => f.pokemonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonTypeLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FavoritesTable, List<Favorite>>
  _favoritesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.favorites,
    aliasName: 'pokemons__id__favorites__pokemon_id',
  );

  $$FavoritesTableProcessedTableManager get favoritesRefs {
    final manager = $$FavoritesTableTableManager(
      $_db,
      $_db.favorites,
    ).filter((f) => f.pokemonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_favoritesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PokemonDetailsTable, List<PokemonDetailRow>>
  _pokemonDetailsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pokemonDetails,
    aliasName: 'pokemons__id__pokemon_details__pokemon_id',
  );

  $$PokemonDetailsTableProcessedTableManager get pokemonDetailsRefs {
    final manager = $$PokemonDetailsTableTableManager(
      $_db,
      $_db.pokemonDetails,
    ).filter((f) => f.pokemonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pokemonDetailsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PokemonAbilityLinksTable,
    List<PokemonAbilityLinkRow>
  >
  _pokemonAbilityLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonAbilityLinks,
        aliasName: 'pokemons__id__pokemon_ability_links__pokemon_id',
      );

  $$PokemonAbilityLinksTableProcessedTableManager get pokemonAbilityLinksRefs {
    final manager = $$PokemonAbilityLinksTableTableManager(
      $_db,
      $_db.pokemonAbilityLinks,
    ).filter((f) => f.pokemonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonAbilityLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PokemonMoveLinksTable, List<PokemonMoveLinkRow>>
  _pokemonMoveLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pokemonMoveLinks,
    aliasName: 'pokemons__id__pokemon_move_links__pokemon_id',
  );

  $$PokemonMoveLinksTableProcessedTableManager get pokemonMoveLinksRefs {
    final manager = $$PokemonMoveLinksTableTableManager(
      $_db,
      $_db.pokemonMoveLinks,
    ).filter((f) => f.pokemonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonMoveLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PokemonsTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonsTable> {
  $$PokemonsTableFilterComposer({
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

  ColumnFilters<int> get nationalDexNumber => $composableBuilder(
    column: $table.nationalDexNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artworkUrl => $composableBuilder(
    column: $table.artworkUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonTypeLinksRefs(
    Expression<bool> Function($$PokemonTypeLinksTableFilterComposer f) f,
  ) {
    final $$PokemonTypeLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonTypeLinks,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypeLinksTableFilterComposer(
            $db: $db,
            $table: $db.pokemonTypeLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> favoritesRefs(
    Expression<bool> Function($$FavoritesTableFilterComposer f) f,
  ) {
    final $$FavoritesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableFilterComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pokemonDetailsRefs(
    Expression<bool> Function($$PokemonDetailsTableFilterComposer f) f,
  ) {
    final $$PokemonDetailsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonDetails,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonDetailsTableFilterComposer(
            $db: $db,
            $table: $db.pokemonDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pokemonAbilityLinksRefs(
    Expression<bool> Function($$PokemonAbilityLinksTableFilterComposer f) f,
  ) {
    final $$PokemonAbilityLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonAbilityLinks,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonAbilityLinksTableFilterComposer(
            $db: $db,
            $table: $db.pokemonAbilityLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pokemonMoveLinksRefs(
    Expression<bool> Function($$PokemonMoveLinksTableFilterComposer f) f,
  ) {
    final $$PokemonMoveLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveLinks,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveLinksTableFilterComposer(
            $db: $db,
            $table: $db.pokemonMoveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PokemonsTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonsTable> {
  $$PokemonsTableOrderingComposer({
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

  ColumnOrderings<int> get nationalDexNumber => $composableBuilder(
    column: $table.nationalDexNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artworkUrl => $composableBuilder(
    column: $table.artworkUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PokemonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonsTable> {
  $$PokemonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get nationalDexNumber => $composableBuilder(
    column: $table.nationalDexNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get artworkUrl => $composableBuilder(
    column: $table.artworkUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get spriteUrl =>
      $composableBuilder(column: $table.spriteUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> pokemonTypeLinksRefs<T extends Object>(
    Expression<T> Function($$PokemonTypeLinksTableAnnotationComposer a) f,
  ) {
    final $$PokemonTypeLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonTypeLinks,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypeLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonTypeLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> favoritesRefs<T extends Object>(
    Expression<T> Function($$FavoritesTableAnnotationComposer a) f,
  ) {
    final $$FavoritesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableAnnotationComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pokemonDetailsRefs<T extends Object>(
    Expression<T> Function($$PokemonDetailsTableAnnotationComposer a) f,
  ) {
    final $$PokemonDetailsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonDetails,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonDetailsTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonDetails,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pokemonAbilityLinksRefs<T extends Object>(
    Expression<T> Function($$PokemonAbilityLinksTableAnnotationComposer a) f,
  ) {
    final $$PokemonAbilityLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonAbilityLinks,
          getReferencedColumn: (t) => t.pokemonId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonAbilityLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonAbilityLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> pokemonMoveLinksRefs<T extends Object>(
    Expression<T> Function($$PokemonMoveLinksTableAnnotationComposer a) f,
  ) {
    final $$PokemonMoveLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveLinks,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonMoveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PokemonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonsTable,
          PokemonRow,
          $$PokemonsTableFilterComposer,
          $$PokemonsTableOrderingComposer,
          $$PokemonsTableAnnotationComposer,
          $$PokemonsTableCreateCompanionBuilder,
          $$PokemonsTableUpdateCompanionBuilder,
          (PokemonRow, $$PokemonsTableReferences),
          PokemonRow,
          PrefetchHooks Function({
            bool pokemonTypeLinksRefs,
            bool favoritesRefs,
            bool pokemonDetailsRefs,
            bool pokemonAbilityLinksRefs,
            bool pokemonMoveLinksRefs,
          })
        > {
  $$PokemonsTableTableManager(_$AppDatabase db, $PokemonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> nationalDexNumber = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> artworkUrl = const Value.absent(),
                Value<String?> spriteUrl = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => PokemonsCompanion(
                id: id,
                nationalDexNumber: nationalDexNumber,
                name: name,
                artworkUrl: artworkUrl,
                spriteUrl: spriteUrl,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int nationalDexNumber,
                required String name,
                Value<String?> artworkUrl = const Value.absent(),
                Value<String?> spriteUrl = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => PokemonsCompanion.insert(
                id: id,
                nationalDexNumber: nationalDexNumber,
                name: name,
                artworkUrl: artworkUrl,
                spriteUrl: spriteUrl,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonsTable, PokemonRow>(table),
                  $$PokemonsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pokemonTypeLinksRefs = false,
                favoritesRefs = false,
                pokemonDetailsRefs = false,
                pokemonAbilityLinksRefs = false,
                pokemonMoveLinksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pokemonTypeLinksRefs) db.pokemonTypeLinks,
                    if (favoritesRefs) db.favorites,
                    if (pokemonDetailsRefs) db.pokemonDetails,
                    if (pokemonAbilityLinksRefs) db.pokemonAbilityLinks,
                    if (pokemonMoveLinksRefs) db.pokemonMoveLinks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pokemonTypeLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonRow,
                          $PokemonsTable,
                          PokemonTypeLink,
                          $PokemonTypeLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonsTableReferences
                              ._pokemonTypeLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonsTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonTypeLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                      if (favoritesRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonRow,
                          $PokemonsTable,
                          Favorite,
                          $FavoritesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonsTableReferences
                              ._favoritesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonsTableReferences(
                                db,
                                table,
                                p0,
                              ).favoritesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                      if (pokemonDetailsRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonRow,
                          $PokemonsTable,
                          PokemonDetailRow,
                          $PokemonDetailsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonsTableReferences
                              ._pokemonDetailsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonsTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonDetailsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                      if (pokemonAbilityLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonRow,
                          $PokemonsTable,
                          PokemonAbilityLinkRow,
                          $PokemonAbilityLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonsTableReferences
                              ._pokemonAbilityLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonsTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonAbilityLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                      if (pokemonMoveLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonRow,
                          $PokemonsTable,
                          PokemonMoveLinkRow,
                          $PokemonMoveLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonsTableReferences
                              ._pokemonMoveLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonsTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonMoveLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PokemonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonsTable,
      PokemonRow,
      $$PokemonsTableFilterComposer,
      $$PokemonsTableOrderingComposer,
      $$PokemonsTableAnnotationComposer,
      $$PokemonsTableCreateCompanionBuilder,
      $$PokemonsTableUpdateCompanionBuilder,
      (PokemonRow, $$PokemonsTableReferences),
      PokemonRow,
      PrefetchHooks Function({
        bool pokemonTypeLinksRefs,
        bool favoritesRefs,
        bool pokemonDetailsRefs,
        bool pokemonAbilityLinksRefs,
        bool pokemonMoveLinksRefs,
      })
    >;
typedef $$PokemonTypesTableCreateCompanionBuilder =
    PokemonTypesCompanion Function({Value<int> id, required String name});
typedef $$PokemonTypesTableUpdateCompanionBuilder =
    PokemonTypesCompanion Function({Value<int> id, Value<String> name});

final class $$PokemonTypesTableReferences
    extends BaseReferences<_$AppDatabase, $PokemonTypesTable, PokemonTypeRow> {
  $$PokemonTypesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PokemonTypeLinksTable, List<PokemonTypeLink>>
  _pokemonTypeLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pokemonTypeLinks,
    aliasName: 'pokemon_types__id__pokemon_type_links__type_id',
  );

  $$PokemonTypeLinksTableProcessedTableManager get pokemonTypeLinksRefs {
    final manager = $$PokemonTypeLinksTableTableManager(
      $_db,
      $_db.pokemonTypeLinks,
    ).filter((f) => f.typeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonTypeLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PokemonFormTypeLinksTable,
    List<PokemonFormTypeLinkRow>
  >
  _pokemonFormTypeLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonFormTypeLinks,
        aliasName: 'pokemon_types__id__pokemon_form_type_links__type_id',
      );

  $$PokemonFormTypeLinksTableProcessedTableManager
  get pokemonFormTypeLinksRefs {
    final manager = $$PokemonFormTypeLinksTableTableManager(
      $_db,
      $_db.pokemonFormTypeLinks,
    ).filter((f) => f.typeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonFormTypeLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MovesTable, List<MoveRow>> _movesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.moves,
    aliasName: 'pokemon_types__id__moves__type_id',
  );

  $$MovesTableProcessedTableManager get movesRefs {
    final manager = $$MovesTableTableManager(
      $_db,
      $_db.moves,
    ).filter((f) => f.typeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_movesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $TypeDamageRelationsTable,
    List<TypeDamageRelationRow>
  >
  _outgoingDamageRelationsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.typeDamageRelations,
        aliasName:
            'pokemon_types__id__type_damage_relations__attacking_type_id',
      );

  $$TypeDamageRelationsTableProcessedTableManager get outgoingDamageRelations {
    final manager = $$TypeDamageRelationsTableTableManager(
      $_db,
      $_db.typeDamageRelations,
    ).filter((f) => f.attackingTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _outgoingDamageRelationsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $TypeDamageRelationsTable,
    List<TypeDamageRelationRow>
  >
  _incomingDamageRelationsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.typeDamageRelations,
        aliasName:
            'pokemon_types__id__type_damage_relations__defending_type_id',
      );

  $$TypeDamageRelationsTableProcessedTableManager get incomingDamageRelations {
    final manager = $$TypeDamageRelationsTableTableManager(
      $_db,
      $_db.typeDamageRelations,
    ).filter((f) => f.defendingTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _incomingDamageRelationsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PokemonTypesTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonTypesTable> {
  $$PokemonTypesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonTypeLinksRefs(
    Expression<bool> Function($$PokemonTypeLinksTableFilterComposer f) f,
  ) {
    final $$PokemonTypeLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonTypeLinks,
      getReferencedColumn: (t) => t.typeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypeLinksTableFilterComposer(
            $db: $db,
            $table: $db.pokemonTypeLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pokemonFormTypeLinksRefs(
    Expression<bool> Function($$PokemonFormTypeLinksTableFilterComposer f) f,
  ) {
    final $$PokemonFormTypeLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonFormTypeLinks,
      getReferencedColumn: (t) => t.typeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonFormTypeLinksTableFilterComposer(
            $db: $db,
            $table: $db.pokemonFormTypeLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movesRefs(
    Expression<bool> Function($$MovesTableFilterComposer f) f,
  ) {
    final $$MovesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moves,
      getReferencedColumn: (t) => t.typeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovesTableFilterComposer(
            $db: $db,
            $table: $db.moves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outgoingDamageRelations(
    Expression<bool> Function($$TypeDamageRelationsTableFilterComposer f) f,
  ) {
    final $$TypeDamageRelationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.typeDamageRelations,
      getReferencedColumn: (t) => t.attackingTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TypeDamageRelationsTableFilterComposer(
            $db: $db,
            $table: $db.typeDamageRelations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomingDamageRelations(
    Expression<bool> Function($$TypeDamageRelationsTableFilterComposer f) f,
  ) {
    final $$TypeDamageRelationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.typeDamageRelations,
      getReferencedColumn: (t) => t.defendingTypeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TypeDamageRelationsTableFilterComposer(
            $db: $db,
            $table: $db.typeDamageRelations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PokemonTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonTypesTable> {
  $$PokemonTypesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PokemonTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonTypesTable> {
  $$PokemonTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> pokemonTypeLinksRefs<T extends Object>(
    Expression<T> Function($$PokemonTypeLinksTableAnnotationComposer a) f,
  ) {
    final $$PokemonTypeLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonTypeLinks,
      getReferencedColumn: (t) => t.typeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypeLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonTypeLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pokemonFormTypeLinksRefs<T extends Object>(
    Expression<T> Function($$PokemonFormTypeLinksTableAnnotationComposer a) f,
  ) {
    final $$PokemonFormTypeLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonFormTypeLinks,
          getReferencedColumn: (t) => t.typeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonFormTypeLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonFormTypeLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> movesRefs<T extends Object>(
    Expression<T> Function($$MovesTableAnnotationComposer a) f,
  ) {
    final $$MovesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moves,
      getReferencedColumn: (t) => t.typeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovesTableAnnotationComposer(
            $db: $db,
            $table: $db.moves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outgoingDamageRelations<T extends Object>(
    Expression<T> Function($$TypeDamageRelationsTableAnnotationComposer a) f,
  ) {
    final $$TypeDamageRelationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.typeDamageRelations,
          getReferencedColumn: (t) => t.attackingTypeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TypeDamageRelationsTableAnnotationComposer(
                $db: $db,
                $table: $db.typeDamageRelations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> incomingDamageRelations<T extends Object>(
    Expression<T> Function($$TypeDamageRelationsTableAnnotationComposer a) f,
  ) {
    final $$TypeDamageRelationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.typeDamageRelations,
          getReferencedColumn: (t) => t.defendingTypeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TypeDamageRelationsTableAnnotationComposer(
                $db: $db,
                $table: $db.typeDamageRelations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PokemonTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonTypesTable,
          PokemonTypeRow,
          $$PokemonTypesTableFilterComposer,
          $$PokemonTypesTableOrderingComposer,
          $$PokemonTypesTableAnnotationComposer,
          $$PokemonTypesTableCreateCompanionBuilder,
          $$PokemonTypesTableUpdateCompanionBuilder,
          (PokemonTypeRow, $$PokemonTypesTableReferences),
          PokemonTypeRow,
          PrefetchHooks Function({
            bool pokemonTypeLinksRefs,
            bool pokemonFormTypeLinksRefs,
            bool movesRefs,
            bool outgoingDamageRelations,
            bool incomingDamageRelations,
          })
        > {
  $$PokemonTypesTableTableManager(_$AppDatabase db, $PokemonTypesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => PokemonTypesCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => PokemonTypesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonTypesTable, PokemonTypeRow>(table),
                  $$PokemonTypesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pokemonTypeLinksRefs = false,
                pokemonFormTypeLinksRefs = false,
                movesRefs = false,
                outgoingDamageRelations = false,
                incomingDamageRelations = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pokemonTypeLinksRefs) db.pokemonTypeLinks,
                    if (pokemonFormTypeLinksRefs) db.pokemonFormTypeLinks,
                    if (movesRefs) db.moves,
                    if (outgoingDamageRelations) db.typeDamageRelations,
                    if (incomingDamageRelations) db.typeDamageRelations,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pokemonTypeLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonTypeRow,
                          $PokemonTypesTable,
                          PokemonTypeLink,
                          $PokemonTypeLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonTypesTableReferences
                              ._pokemonTypeLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonTypeLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'type_id',
                          typedResults: items,
                        ),
                      if (pokemonFormTypeLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonTypeRow,
                          $PokemonTypesTable,
                          PokemonFormTypeLinkRow,
                          $PokemonFormTypeLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonTypesTableReferences
                              ._pokemonFormTypeLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonFormTypeLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'type_id',
                          typedResults: items,
                        ),
                      if (movesRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonTypeRow,
                          $PokemonTypesTable,
                          MoveRow,
                          $MovesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonTypesTableReferences
                              ._movesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).movesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'type_id',
                          typedResults: items,
                        ),
                      if (outgoingDamageRelations)
                        await $_getPrefetchedDataByColumns<
                          PokemonTypeRow,
                          $PokemonTypesTable,
                          TypeDamageRelationRow,
                          $TypeDamageRelationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonTypesTableReferences
                              ._outgoingDamageRelationsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).outgoingDamageRelations,
                          currentColumn: 'id',
                          referencedColumn: 'attacking_type_id',
                          typedResults: items,
                        ),
                      if (incomingDamageRelations)
                        await $_getPrefetchedDataByColumns<
                          PokemonTypeRow,
                          $PokemonTypesTable,
                          TypeDamageRelationRow,
                          $TypeDamageRelationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonTypesTableReferences
                              ._incomingDamageRelationsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonTypesTableReferences(
                                db,
                                table,
                                p0,
                              ).incomingDamageRelations,
                          currentColumn: 'id',
                          referencedColumn: 'defending_type_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PokemonTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonTypesTable,
      PokemonTypeRow,
      $$PokemonTypesTableFilterComposer,
      $$PokemonTypesTableOrderingComposer,
      $$PokemonTypesTableAnnotationComposer,
      $$PokemonTypesTableCreateCompanionBuilder,
      $$PokemonTypesTableUpdateCompanionBuilder,
      (PokemonTypeRow, $$PokemonTypesTableReferences),
      PokemonTypeRow,
      PrefetchHooks Function({
        bool pokemonTypeLinksRefs,
        bool pokemonFormTypeLinksRefs,
        bool movesRefs,
        bool outgoingDamageRelations,
        bool incomingDamageRelations,
      })
    >;
typedef $$PokemonTypeLinksTableCreateCompanionBuilder =
    PokemonTypeLinksCompanion Function({
      required int pokemonId,
      required int typeId,
      required int slot,
      Value<int> rowid,
    });
typedef $$PokemonTypeLinksTableUpdateCompanionBuilder =
    PokemonTypeLinksCompanion Function({
      Value<int> pokemonId,
      Value<int> typeId,
      Value<int> slot,
      Value<int> rowid,
    });

final class $$PokemonTypeLinksTableReferences
    extends
        BaseReferences<_$AppDatabase, $PokemonTypeLinksTable, PokemonTypeLink> {
  $$PokemonTypeLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonsTable _pokemonIdTable(_$AppDatabase db) =>
      db.pokemons.createAlias('pokemon_type_links__pokemon_id__pokemons__id');

  $$PokemonsTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonsTableTableManager(
      $_db,
      $_db.pokemons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PokemonTypesTable _typeIdTable(_$AppDatabase db) => db.pokemonTypes
      .createAlias('pokemon_type_links__type_id__pokemon_types__id');

  $$PokemonTypesTableProcessedTableManager get typeId {
    final $_column = $_itemColumn<int>('type_id')!;

    final manager = $$PokemonTypesTableTableManager(
      $_db,
      $_db.pokemonTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_typeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PokemonTypeLinksTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonTypeLinksTable> {
  $$PokemonTypeLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonsTableFilterComposer get pokemonId {
    final $$PokemonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableFilterComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonTypesTableFilterComposer get typeId {
    final $$PokemonTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonTypeLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonTypeLinksTable> {
  $$PokemonTypeLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonsTableOrderingComposer get pokemonId {
    final $$PokemonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableOrderingComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonTypesTableOrderingComposer get typeId {
    final $$PokemonTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonTypeLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonTypeLinksTable> {
  $$PokemonTypeLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  $$PokemonsTableAnnotationComposer get pokemonId {
    final $$PokemonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonTypesTableAnnotationComposer get typeId {
    final $$PokemonTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonTypeLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonTypeLinksTable,
          PokemonTypeLink,
          $$PokemonTypeLinksTableFilterComposer,
          $$PokemonTypeLinksTableOrderingComposer,
          $$PokemonTypeLinksTableAnnotationComposer,
          $$PokemonTypeLinksTableCreateCompanionBuilder,
          $$PokemonTypeLinksTableUpdateCompanionBuilder,
          (PokemonTypeLink, $$PokemonTypeLinksTableReferences),
          PokemonTypeLink,
          PrefetchHooks Function({bool pokemonId, bool typeId})
        > {
  $$PokemonTypeLinksTableTableManager(
    _$AppDatabase db,
    $PokemonTypeLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonTypeLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonTypeLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonTypeLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                Value<int> typeId = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PokemonTypeLinksCompanion(
                pokemonId: pokemonId,
                typeId: typeId,
                slot: slot,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int pokemonId,
                required int typeId,
                required int slot,
                Value<int> rowid = const Value.absent(),
              }) => PokemonTypeLinksCompanion.insert(
                pokemonId: pokemonId,
                typeId: typeId,
                slot: slot,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonTypeLinksTable, PokemonTypeLink>(table),
                  $$PokemonTypeLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonId = false, typeId = false}) {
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
                    if (pokemonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pokemonId,
                        referencedTable: $$PokemonTypeLinksTableReferences
                            ._pokemonIdTable(db),
                        referencedColumn: $$PokemonTypeLinksTableReferences
                            ._pokemonIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (typeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.typeId,
                        referencedTable: $$PokemonTypeLinksTableReferences
                            ._typeIdTable(db),
                        referencedColumn: $$PokemonTypeLinksTableReferences
                            ._typeIdTable(db)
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

typedef $$PokemonTypeLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonTypeLinksTable,
      PokemonTypeLink,
      $$PokemonTypeLinksTableFilterComposer,
      $$PokemonTypeLinksTableOrderingComposer,
      $$PokemonTypeLinksTableAnnotationComposer,
      $$PokemonTypeLinksTableCreateCompanionBuilder,
      $$PokemonTypeLinksTableUpdateCompanionBuilder,
      (PokemonTypeLink, $$PokemonTypeLinksTableReferences),
      PokemonTypeLink,
      PrefetchHooks Function({bool pokemonId, bool typeId})
    >;
typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  Value<int> pokemonId,
  required DateTime createdAt,
});
typedef $$FavoritesTableUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<int> pokemonId,
  Value<DateTime> createdAt,
});

final class $$FavoritesTableReferences
    extends BaseReferences<_$AppDatabase, $FavoritesTable, Favorite> {
  $$FavoritesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PokemonsTable _pokemonIdTable(_$AppDatabase db) =>
      db.pokemons.createAlias('favorites__pokemon_id__pokemons__id');

  $$PokemonsTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonsTableTableManager(
      $_db,
      $_db.pokemons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonsTableFilterComposer get pokemonId {
    final $$PokemonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableFilterComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonsTableOrderingComposer get pokemonId {
    final $$PokemonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableOrderingComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PokemonsTableAnnotationComposer get pokemonId {
    final $$PokemonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoritesTable,
          Favorite,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (Favorite, $$FavoritesTableReferences),
          Favorite,
          PrefetchHooks Function({bool pokemonId})
        > {
  $$FavoritesTableTableManager(_$AppDatabase db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> pokemonId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) => FavoritesCompanion(pokemonId: pokemonId, createdAt: createdAt),
          createCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                required DateTime createdAt,
              }) => FavoritesCompanion.insert(
                pokemonId: pokemonId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoritesTable, Favorite>(table),
                  $$FavoritesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonId = false}) {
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
                    if (pokemonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pokemonId,
                        referencedTable: $$FavoritesTableReferences
                            ._pokemonIdTable(db),
                        referencedColumn: $$FavoritesTableReferences
                            ._pokemonIdTable(db)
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

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoritesTable,
      Favorite,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (Favorite, $$FavoritesTableReferences),
      Favorite,
      PrefetchHooks Function({bool pokemonId})
    >;
typedef $$SyncRecordsTableCreateCompanionBuilder =
    SyncRecordsCompanion Function({
      required String resourceKey,
      Value<DateTime?> lastSuccessAt,
      required String status,
      Value<String?> paginationMarker,
      Value<int> rowid,
    });
typedef $$SyncRecordsTableUpdateCompanionBuilder =
    SyncRecordsCompanion Function({
      Value<String> resourceKey,
      Value<DateTime?> lastSuccessAt,
      Value<String> status,
      Value<String?> paginationMarker,
      Value<int> rowid,
    });

class $$SyncRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncRecordsTable> {
  $$SyncRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get resourceKey => $composableBuilder(
    column: $table.resourceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paginationMarker => $composableBuilder(
    column: $table.paginationMarker,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncRecordsTable> {
  $$SyncRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get resourceKey => $composableBuilder(
    column: $table.resourceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paginationMarker => $composableBuilder(
    column: $table.paginationMarker,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncRecordsTable> {
  $$SyncRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get resourceKey => $composableBuilder(
    column: $table.resourceKey,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSuccessAt => $composableBuilder(
    column: $table.lastSuccessAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get paginationMarker => $composableBuilder(
    column: $table.paginationMarker,
    builder: (column) => column,
  );
}

class $$SyncRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncRecordsTable,
          SyncRecord,
          $$SyncRecordsTableFilterComposer,
          $$SyncRecordsTableOrderingComposer,
          $$SyncRecordsTableAnnotationComposer,
          $$SyncRecordsTableCreateCompanionBuilder,
          $$SyncRecordsTableUpdateCompanionBuilder,
          (
            SyncRecord,
            BaseReferences<_$AppDatabase, $SyncRecordsTable, SyncRecord>,
          ),
          SyncRecord,
          PrefetchHooks Function()
        > {
  $$SyncRecordsTableTableManager(_$AppDatabase db, $SyncRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> resourceKey = const Value.absent(),
                Value<DateTime?> lastSuccessAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> paginationMarker = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncRecordsCompanion(
                resourceKey: resourceKey,
                lastSuccessAt: lastSuccessAt,
                status: status,
                paginationMarker: paginationMarker,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String resourceKey,
                Value<DateTime?> lastSuccessAt = const Value.absent(),
                required String status,
                Value<String?> paginationMarker = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncRecordsCompanion.insert(
                resourceKey: resourceKey,
                lastSuccessAt: lastSuccessAt,
                status: status,
                paginationMarker: paginationMarker,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncRecordsTable, SyncRecord>(table),
                  BaseReferences<_$AppDatabase, $SyncRecordsTable, SyncRecord>(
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

typedef $$SyncRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncRecordsTable,
      SyncRecord,
      $$SyncRecordsTableFilterComposer,
      $$SyncRecordsTableOrderingComposer,
      $$SyncRecordsTableAnnotationComposer,
      $$SyncRecordsTableCreateCompanionBuilder,
      $$SyncRecordsTableUpdateCompanionBuilder,
      (
        SyncRecord,
        BaseReferences<_$AppDatabase, $SyncRecordsTable, SyncRecord>,
      ),
      SyncRecord,
      PrefetchHooks Function()
    >;
typedef $$PokemonDetailsTableCreateCompanionBuilder =
    PokemonDetailsCompanion Function({
      Value<int> pokemonId,
      required int height,
      required int weight,
      required int hp,
      required int attack,
      required int defense,
      required int specialAttack,
      required int specialDefense,
      required int speed,
      Value<String?> shinySpriteUrl,
      Value<String?> shinyArtworkUrl,
      required DateTime updatedAt,
    });
typedef $$PokemonDetailsTableUpdateCompanionBuilder =
    PokemonDetailsCompanion Function({
      Value<int> pokemonId,
      Value<int> height,
      Value<int> weight,
      Value<int> hp,
      Value<int> attack,
      Value<int> defense,
      Value<int> specialAttack,
      Value<int> specialDefense,
      Value<int> speed,
      Value<String?> shinySpriteUrl,
      Value<String?> shinyArtworkUrl,
      Value<DateTime> updatedAt,
    });

final class $$PokemonDetailsTableReferences
    extends
        BaseReferences<_$AppDatabase, $PokemonDetailsTable, PokemonDetailRow> {
  $$PokemonDetailsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonsTable _pokemonIdTable(_$AppDatabase db) =>
      db.pokemons.createAlias('pokemon_details__pokemon_id__pokemons__id');

  $$PokemonsTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonsTableTableManager(
      $_db,
      $_db.pokemons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PokemonDetailsTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonDetailsTable> {
  $$PokemonDetailsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hp => $composableBuilder(
    column: $table.hp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attack => $composableBuilder(
    column: $table.attack,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defense => $composableBuilder(
    column: $table.defense,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get specialAttack => $composableBuilder(
    column: $table.specialAttack,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get specialDefense => $composableBuilder(
    column: $table.specialDefense,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shinyArtworkUrl => $composableBuilder(
    column: $table.shinyArtworkUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonsTableFilterComposer get pokemonId {
    final $$PokemonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableFilterComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonDetailsTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonDetailsTable> {
  $$PokemonDetailsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hp => $composableBuilder(
    column: $table.hp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attack => $composableBuilder(
    column: $table.attack,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defense => $composableBuilder(
    column: $table.defense,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get specialAttack => $composableBuilder(
    column: $table.specialAttack,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get specialDefense => $composableBuilder(
    column: $table.specialDefense,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shinyArtworkUrl => $composableBuilder(
    column: $table.shinyArtworkUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonsTableOrderingComposer get pokemonId {
    final $$PokemonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableOrderingComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonDetailsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonDetailsTable> {
  $$PokemonDetailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<int> get hp =>
      $composableBuilder(column: $table.hp, builder: (column) => column);

  GeneratedColumn<int> get attack =>
      $composableBuilder(column: $table.attack, builder: (column) => column);

  GeneratedColumn<int> get defense =>
      $composableBuilder(column: $table.defense, builder: (column) => column);

  GeneratedColumn<int> get specialAttack => $composableBuilder(
    column: $table.specialAttack,
    builder: (column) => column,
  );

  GeneratedColumn<int> get specialDefense => $composableBuilder(
    column: $table.specialDefense,
    builder: (column) => column,
  );

  GeneratedColumn<int> get speed =>
      $composableBuilder(column: $table.speed, builder: (column) => column);

  GeneratedColumn<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shinyArtworkUrl => $composableBuilder(
    column: $table.shinyArtworkUrl,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PokemonsTableAnnotationComposer get pokemonId {
    final $$PokemonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonDetailsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonDetailsTable,
          PokemonDetailRow,
          $$PokemonDetailsTableFilterComposer,
          $$PokemonDetailsTableOrderingComposer,
          $$PokemonDetailsTableAnnotationComposer,
          $$PokemonDetailsTableCreateCompanionBuilder,
          $$PokemonDetailsTableUpdateCompanionBuilder,
          (PokemonDetailRow, $$PokemonDetailsTableReferences),
          PokemonDetailRow,
          PrefetchHooks Function({bool pokemonId})
        > {
  $$PokemonDetailsTableTableManager(
    _$AppDatabase db,
    $PokemonDetailsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonDetailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonDetailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonDetailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> weight = const Value.absent(),
                Value<int> hp = const Value.absent(),
                Value<int> attack = const Value.absent(),
                Value<int> defense = const Value.absent(),
                Value<int> specialAttack = const Value.absent(),
                Value<int> specialDefense = const Value.absent(),
                Value<int> speed = const Value.absent(),
                Value<String?> shinySpriteUrl = const Value.absent(),
                Value<String?> shinyArtworkUrl = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PokemonDetailsCompanion(
                pokemonId: pokemonId,
                height: height,
                weight: weight,
                hp: hp,
                attack: attack,
                defense: defense,
                specialAttack: specialAttack,
                specialDefense: specialDefense,
                speed: speed,
                shinySpriteUrl: shinySpriteUrl,
                shinyArtworkUrl: shinyArtworkUrl,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                required int height,
                required int weight,
                required int hp,
                required int attack,
                required int defense,
                required int specialAttack,
                required int specialDefense,
                required int speed,
                Value<String?> shinySpriteUrl = const Value.absent(),
                Value<String?> shinyArtworkUrl = const Value.absent(),
                required DateTime updatedAt,
              }) => PokemonDetailsCompanion.insert(
                pokemonId: pokemonId,
                height: height,
                weight: weight,
                hp: hp,
                attack: attack,
                defense: defense,
                specialAttack: specialAttack,
                specialDefense: specialDefense,
                speed: speed,
                shinySpriteUrl: shinySpriteUrl,
                shinyArtworkUrl: shinyArtworkUrl,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonDetailsTable, PokemonDetailRow>(table),
                  $$PokemonDetailsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonId = false}) {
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
                    if (pokemonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pokemonId,
                        referencedTable: $$PokemonDetailsTableReferences
                            ._pokemonIdTable(db),
                        referencedColumn: $$PokemonDetailsTableReferences
                            ._pokemonIdTable(db)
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

typedef $$PokemonDetailsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonDetailsTable,
      PokemonDetailRow,
      $$PokemonDetailsTableFilterComposer,
      $$PokemonDetailsTableOrderingComposer,
      $$PokemonDetailsTableAnnotationComposer,
      $$PokemonDetailsTableCreateCompanionBuilder,
      $$PokemonDetailsTableUpdateCompanionBuilder,
      (PokemonDetailRow, $$PokemonDetailsTableReferences),
      PokemonDetailRow,
      PrefetchHooks Function({bool pokemonId})
    >;
typedef $$AbilitiesTableCreateCompanionBuilder = AbilitiesCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> effectSummary,
});
typedef $$AbilitiesTableUpdateCompanionBuilder = AbilitiesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> effectSummary,
});

final class $$AbilitiesTableReferences
    extends BaseReferences<_$AppDatabase, $AbilitiesTable, AbilityRow> {
  $$AbilitiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $PokemonAbilityLinksTable,
    List<PokemonAbilityLinkRow>
  >
  _pokemonAbilityLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonAbilityLinks,
        aliasName: 'abilities__id__pokemon_ability_links__ability_id',
      );

  $$PokemonAbilityLinksTableProcessedTableManager get pokemonAbilityLinksRefs {
    final manager = $$PokemonAbilityLinksTableTableManager(
      $_db,
      $_db.pokemonAbilityLinks,
    ).filter((f) => f.abilityId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonAbilityLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AbilitiesTableFilterComposer
    extends Composer<_$AppDatabase, $AbilitiesTable> {
  $$AbilitiesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectSummary => $composableBuilder(
    column: $table.effectSummary,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonAbilityLinksRefs(
    Expression<bool> Function($$PokemonAbilityLinksTableFilterComposer f) f,
  ) {
    final $$PokemonAbilityLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonAbilityLinks,
      getReferencedColumn: (t) => t.abilityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonAbilityLinksTableFilterComposer(
            $db: $db,
            $table: $db.pokemonAbilityLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AbilitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $AbilitiesTable> {
  $$AbilitiesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectSummary => $composableBuilder(
    column: $table.effectSummary,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AbilitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AbilitiesTable> {
  $$AbilitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get effectSummary => $composableBuilder(
    column: $table.effectSummary,
    builder: (column) => column,
  );

  Expression<T> pokemonAbilityLinksRefs<T extends Object>(
    Expression<T> Function($$PokemonAbilityLinksTableAnnotationComposer a) f,
  ) {
    final $$PokemonAbilityLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonAbilityLinks,
          getReferencedColumn: (t) => t.abilityId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonAbilityLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonAbilityLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AbilitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AbilitiesTable,
          AbilityRow,
          $$AbilitiesTableFilterComposer,
          $$AbilitiesTableOrderingComposer,
          $$AbilitiesTableAnnotationComposer,
          $$AbilitiesTableCreateCompanionBuilder,
          $$AbilitiesTableUpdateCompanionBuilder,
          (AbilityRow, $$AbilitiesTableReferences),
          AbilityRow,
          PrefetchHooks Function({bool pokemonAbilityLinksRefs})
        > {
  $$AbilitiesTableTableManager(_$AppDatabase db, $AbilitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AbilitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AbilitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AbilitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> effectSummary = const Value.absent(),
              }) => AbilitiesCompanion(
                id: id,
                name: name,
                effectSummary: effectSummary,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> effectSummary = const Value.absent(),
              }) => AbilitiesCompanion.insert(
                id: id,
                name: name,
                effectSummary: effectSummary,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AbilitiesTable, AbilityRow>(table),
                  $$AbilitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonAbilityLinksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pokemonAbilityLinksRefs) db.pokemonAbilityLinks,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pokemonAbilityLinksRefs)
                    await $_getPrefetchedDataByColumns<
                      AbilityRow,
                      $AbilitiesTable,
                      PokemonAbilityLinkRow,
                      $PokemonAbilityLinksTable
                    >(
                      currentTable: table,
                      referencedTable: $$AbilitiesTableReferences
                          ._pokemonAbilityLinksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AbilitiesTableReferences(
                            db,
                            table,
                            p0,
                          ).pokemonAbilityLinksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'ability_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AbilitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AbilitiesTable,
      AbilityRow,
      $$AbilitiesTableFilterComposer,
      $$AbilitiesTableOrderingComposer,
      $$AbilitiesTableAnnotationComposer,
      $$AbilitiesTableCreateCompanionBuilder,
      $$AbilitiesTableUpdateCompanionBuilder,
      (AbilityRow, $$AbilitiesTableReferences),
      AbilityRow,
      PrefetchHooks Function({bool pokemonAbilityLinksRefs})
    >;
typedef $$PokemonAbilityLinksTableCreateCompanionBuilder =
    PokemonAbilityLinksCompanion Function({
      required int pokemonId,
      required int abilityId,
      required int slot,
      required bool isHidden,
      Value<int> rowid,
    });
typedef $$PokemonAbilityLinksTableUpdateCompanionBuilder =
    PokemonAbilityLinksCompanion Function({
      Value<int> pokemonId,
      Value<int> abilityId,
      Value<int> slot,
      Value<bool> isHidden,
      Value<int> rowid,
    });

final class $$PokemonAbilityLinksTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PokemonAbilityLinksTable,
          PokemonAbilityLinkRow
        > {
  $$PokemonAbilityLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonsTable _pokemonIdTable(_$AppDatabase db) => db.pokemons
      .createAlias('pokemon_ability_links__pokemon_id__pokemons__id');

  $$PokemonsTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonsTableTableManager(
      $_db,
      $_db.pokemons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AbilitiesTable _abilityIdTable(_$AppDatabase db) => db.abilities
      .createAlias('pokemon_ability_links__ability_id__abilities__id');

  $$AbilitiesTableProcessedTableManager get abilityId {
    final $_column = $_itemColumn<int>('ability_id')!;

    final manager = $$AbilitiesTableTableManager(
      $_db,
      $_db.abilities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_abilityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PokemonAbilityLinksTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonAbilityLinksTable> {
  $$PokemonAbilityLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonsTableFilterComposer get pokemonId {
    final $$PokemonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableFilterComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AbilitiesTableFilterComposer get abilityId {
    final $$AbilitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.abilityId,
      referencedTable: $db.abilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AbilitiesTableFilterComposer(
            $db: $db,
            $table: $db.abilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonAbilityLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonAbilityLinksTable> {
  $$PokemonAbilityLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonsTableOrderingComposer get pokemonId {
    final $$PokemonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableOrderingComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AbilitiesTableOrderingComposer get abilityId {
    final $$AbilitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.abilityId,
      referencedTable: $db.abilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AbilitiesTableOrderingComposer(
            $db: $db,
            $table: $db.abilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonAbilityLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonAbilityLinksTable> {
  $$PokemonAbilityLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => column);

  $$PokemonsTableAnnotationComposer get pokemonId {
    final $$PokemonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AbilitiesTableAnnotationComposer get abilityId {
    final $$AbilitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.abilityId,
      referencedTable: $db.abilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AbilitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.abilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonAbilityLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonAbilityLinksTable,
          PokemonAbilityLinkRow,
          $$PokemonAbilityLinksTableFilterComposer,
          $$PokemonAbilityLinksTableOrderingComposer,
          $$PokemonAbilityLinksTableAnnotationComposer,
          $$PokemonAbilityLinksTableCreateCompanionBuilder,
          $$PokemonAbilityLinksTableUpdateCompanionBuilder,
          (PokemonAbilityLinkRow, $$PokemonAbilityLinksTableReferences),
          PokemonAbilityLinkRow,
          PrefetchHooks Function({bool pokemonId, bool abilityId})
        > {
  $$PokemonAbilityLinksTableTableManager(
    _$AppDatabase db,
    $PokemonAbilityLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonAbilityLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonAbilityLinksTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PokemonAbilityLinksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                Value<int> abilityId = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PokemonAbilityLinksCompanion(
                pokemonId: pokemonId,
                abilityId: abilityId,
                slot: slot,
                isHidden: isHidden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int pokemonId,
                required int abilityId,
                required int slot,
                required bool isHidden,
                Value<int> rowid = const Value.absent(),
              }) => PokemonAbilityLinksCompanion.insert(
                pokemonId: pokemonId,
                abilityId: abilityId,
                slot: slot,
                isHidden: isHidden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonAbilityLinksTable, PokemonAbilityLinkRow>(
                    table,
                  ),
                  $$PokemonAbilityLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonId = false, abilityId = false}) {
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
                    if (pokemonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pokemonId,
                        referencedTable: $$PokemonAbilityLinksTableReferences
                            ._pokemonIdTable(db),
                        referencedColumn: $$PokemonAbilityLinksTableReferences
                            ._pokemonIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (abilityId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.abilityId,
                        referencedTable: $$PokemonAbilityLinksTableReferences
                            ._abilityIdTable(db),
                        referencedColumn: $$PokemonAbilityLinksTableReferences
                            ._abilityIdTable(db)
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

typedef $$PokemonAbilityLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonAbilityLinksTable,
      PokemonAbilityLinkRow,
      $$PokemonAbilityLinksTableFilterComposer,
      $$PokemonAbilityLinksTableOrderingComposer,
      $$PokemonAbilityLinksTableAnnotationComposer,
      $$PokemonAbilityLinksTableCreateCompanionBuilder,
      $$PokemonAbilityLinksTableUpdateCompanionBuilder,
      (PokemonAbilityLinkRow, $$PokemonAbilityLinksTableReferences),
      PokemonAbilityLinkRow,
      PrefetchHooks Function({bool pokemonId, bool abilityId})
    >;
typedef $$PokemonSpeciesTableCreateCompanionBuilder =
    PokemonSpeciesCompanion Function({
      Value<int> id,
      required String name,
      Value<int?> generationId,
      Value<int?> evolutionChainId,
      Value<String?> genus,
      Value<String?> description,
      required bool isLegendary,
      required bool isMythical,
      required bool isBaby,
      Value<int?> genderRate,
      Value<int?> hatchCounter,
      required DateTime updatedAt,
    });
typedef $$PokemonSpeciesTableUpdateCompanionBuilder =
    PokemonSpeciesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int?> generationId,
      Value<int?> evolutionChainId,
      Value<String?> genus,
      Value<String?> description,
      Value<bool> isLegendary,
      Value<bool> isMythical,
      Value<bool> isBaby,
      Value<int?> genderRate,
      Value<int?> hatchCounter,
      Value<DateTime> updatedAt,
    });

final class $$PokemonSpeciesTableReferences
    extends
        BaseReferences<_$AppDatabase, $PokemonSpeciesTable, PokemonSpeciesRow> {
  $$PokemonSpeciesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $SpeciesEggGroupLinksTable,
    List<SpeciesEggGroupLinkRow>
  >
  _speciesEggGroupLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.speciesEggGroupLinks,
        aliasName: 'pokemon_species__id__species_egg_group_links__species_id',
      );

  $$SpeciesEggGroupLinksTableProcessedTableManager
  get speciesEggGroupLinksRefs {
    final manager = $$SpeciesEggGroupLinksTableTableManager(
      $_db,
      $_db.speciesEggGroupLinks,
    ).filter((f) => f.speciesId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _speciesEggGroupLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PokemonEvolutionsTable, List<PokemonEvolutionRow>>
  _outgoingEvolutionsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pokemonEvolutions,
    aliasName: 'pokemon_species__id__pokemon_evolutions__from_species_id',
  );

  $$PokemonEvolutionsTableProcessedTableManager get outgoingEvolutions {
    final manager = $$PokemonEvolutionsTableTableManager(
      $_db,
      $_db.pokemonEvolutions,
    ).filter((f) => f.fromSpeciesId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outgoingEvolutionsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PokemonEvolutionsTable, List<PokemonEvolutionRow>>
  _incomingEvolutionsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pokemonEvolutions,
    aliasName: 'pokemon_species__id__pokemon_evolutions__to_species_id',
  );

  $$PokemonEvolutionsTableProcessedTableManager get incomingEvolutions {
    final manager = $$PokemonEvolutionsTableTableManager(
      $_db,
      $_db.pokemonEvolutions,
    ).filter((f) => f.toSpeciesId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_incomingEvolutionsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PokemonVarietiesTable, List<PokemonVarietyRow>>
  _pokemonVarietiesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pokemonVarieties,
    aliasName: 'pokemon_species__id__pokemon_varieties__species_id',
  );

  $$PokemonVarietiesTableProcessedTableManager get pokemonVarietiesRefs {
    final manager = $$PokemonVarietiesTableTableManager(
      $_db,
      $_db.pokemonVarieties,
    ).filter((f) => f.speciesId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonVarietiesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PokemonSpeciesTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonSpeciesTable> {
  $$PokemonSpeciesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generationId => $composableBuilder(
    column: $table.generationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get evolutionChainId => $composableBuilder(
    column: $table.evolutionChainId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genus => $composableBuilder(
    column: $table.genus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLegendary => $composableBuilder(
    column: $table.isLegendary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMythical => $composableBuilder(
    column: $table.isMythical,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBaby => $composableBuilder(
    column: $table.isBaby,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get genderRate => $composableBuilder(
    column: $table.genderRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hatchCounter => $composableBuilder(
    column: $table.hatchCounter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> speciesEggGroupLinksRefs(
    Expression<bool> Function($$SpeciesEggGroupLinksTableFilterComposer f) f,
  ) {
    final $$SpeciesEggGroupLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.speciesEggGroupLinks,
      getReferencedColumn: (t) => t.speciesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeciesEggGroupLinksTableFilterComposer(
            $db: $db,
            $table: $db.speciesEggGroupLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outgoingEvolutions(
    Expression<bool> Function($$PokemonEvolutionsTableFilterComposer f) f,
  ) {
    final $$PokemonEvolutionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonEvolutions,
      getReferencedColumn: (t) => t.fromSpeciesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEvolutionsTableFilterComposer(
            $db: $db,
            $table: $db.pokemonEvolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomingEvolutions(
    Expression<bool> Function($$PokemonEvolutionsTableFilterComposer f) f,
  ) {
    final $$PokemonEvolutionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonEvolutions,
      getReferencedColumn: (t) => t.toSpeciesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonEvolutionsTableFilterComposer(
            $db: $db,
            $table: $db.pokemonEvolutions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pokemonVarietiesRefs(
    Expression<bool> Function($$PokemonVarietiesTableFilterComposer f) f,
  ) {
    final $$PokemonVarietiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonVarieties,
      getReferencedColumn: (t) => t.speciesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonVarietiesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonVarieties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PokemonSpeciesTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonSpeciesTable> {
  $$PokemonSpeciesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generationId => $composableBuilder(
    column: $table.generationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get evolutionChainId => $composableBuilder(
    column: $table.evolutionChainId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genus => $composableBuilder(
    column: $table.genus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLegendary => $composableBuilder(
    column: $table.isLegendary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMythical => $composableBuilder(
    column: $table.isMythical,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBaby => $composableBuilder(
    column: $table.isBaby,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get genderRate => $composableBuilder(
    column: $table.genderRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hatchCounter => $composableBuilder(
    column: $table.hatchCounter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PokemonSpeciesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonSpeciesTable> {
  $$PokemonSpeciesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get generationId => $composableBuilder(
    column: $table.generationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get evolutionChainId => $composableBuilder(
    column: $table.evolutionChainId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genus =>
      $composableBuilder(column: $table.genus, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLegendary => $composableBuilder(
    column: $table.isLegendary,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMythical => $composableBuilder(
    column: $table.isMythical,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBaby =>
      $composableBuilder(column: $table.isBaby, builder: (column) => column);

  GeneratedColumn<int> get genderRate => $composableBuilder(
    column: $table.genderRate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hatchCounter => $composableBuilder(
    column: $table.hatchCounter,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> speciesEggGroupLinksRefs<T extends Object>(
    Expression<T> Function($$SpeciesEggGroupLinksTableAnnotationComposer a) f,
  ) {
    final $$SpeciesEggGroupLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.speciesEggGroupLinks,
          getReferencedColumn: (t) => t.speciesId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SpeciesEggGroupLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.speciesEggGroupLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> outgoingEvolutions<T extends Object>(
    Expression<T> Function($$PokemonEvolutionsTableAnnotationComposer a) f,
  ) {
    final $$PokemonEvolutionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonEvolutions,
          getReferencedColumn: (t) => t.fromSpeciesId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonEvolutionsTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonEvolutions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> incomingEvolutions<T extends Object>(
    Expression<T> Function($$PokemonEvolutionsTableAnnotationComposer a) f,
  ) {
    final $$PokemonEvolutionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonEvolutions,
          getReferencedColumn: (t) => t.toSpeciesId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonEvolutionsTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonEvolutions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> pokemonVarietiesRefs<T extends Object>(
    Expression<T> Function($$PokemonVarietiesTableAnnotationComposer a) f,
  ) {
    final $$PokemonVarietiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonVarieties,
      getReferencedColumn: (t) => t.speciesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonVarietiesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonVarieties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PokemonSpeciesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonSpeciesTable,
          PokemonSpeciesRow,
          $$PokemonSpeciesTableFilterComposer,
          $$PokemonSpeciesTableOrderingComposer,
          $$PokemonSpeciesTableAnnotationComposer,
          $$PokemonSpeciesTableCreateCompanionBuilder,
          $$PokemonSpeciesTableUpdateCompanionBuilder,
          (PokemonSpeciesRow, $$PokemonSpeciesTableReferences),
          PokemonSpeciesRow,
          PrefetchHooks Function({
            bool speciesEggGroupLinksRefs,
            bool outgoingEvolutions,
            bool incomingEvolutions,
            bool pokemonVarietiesRefs,
          })
        > {
  $$PokemonSpeciesTableTableManager(
    _$AppDatabase db,
    $PokemonSpeciesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonSpeciesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonSpeciesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonSpeciesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> generationId = const Value.absent(),
                Value<int?> evolutionChainId = const Value.absent(),
                Value<String?> genus = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> isLegendary = const Value.absent(),
                Value<bool> isMythical = const Value.absent(),
                Value<bool> isBaby = const Value.absent(),
                Value<int?> genderRate = const Value.absent(),
                Value<int?> hatchCounter = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PokemonSpeciesCompanion(
                id: id,
                name: name,
                generationId: generationId,
                evolutionChainId: evolutionChainId,
                genus: genus,
                description: description,
                isLegendary: isLegendary,
                isMythical: isMythical,
                isBaby: isBaby,
                genderRate: genderRate,
                hatchCounter: hatchCounter,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int?> generationId = const Value.absent(),
                Value<int?> evolutionChainId = const Value.absent(),
                Value<String?> genus = const Value.absent(),
                Value<String?> description = const Value.absent(),
                required bool isLegendary,
                required bool isMythical,
                required bool isBaby,
                Value<int?> genderRate = const Value.absent(),
                Value<int?> hatchCounter = const Value.absent(),
                required DateTime updatedAt,
              }) => PokemonSpeciesCompanion.insert(
                id: id,
                name: name,
                generationId: generationId,
                evolutionChainId: evolutionChainId,
                genus: genus,
                description: description,
                isLegendary: isLegendary,
                isMythical: isMythical,
                isBaby: isBaby,
                genderRate: genderRate,
                hatchCounter: hatchCounter,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonSpeciesTable, PokemonSpeciesRow>(table),
                  $$PokemonSpeciesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                speciesEggGroupLinksRefs = false,
                outgoingEvolutions = false,
                incomingEvolutions = false,
                pokemonVarietiesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (speciesEggGroupLinksRefs) db.speciesEggGroupLinks,
                    if (outgoingEvolutions) db.pokemonEvolutions,
                    if (incomingEvolutions) db.pokemonEvolutions,
                    if (pokemonVarietiesRefs) db.pokemonVarieties,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (speciesEggGroupLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonSpeciesRow,
                          $PokemonSpeciesTable,
                          SpeciesEggGroupLinkRow,
                          $SpeciesEggGroupLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonSpeciesTableReferences
                              ._speciesEggGroupLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonSpeciesTableReferences(
                                db,
                                table,
                                p0,
                              ).speciesEggGroupLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'species_id',
                          typedResults: items,
                        ),
                      if (outgoingEvolutions)
                        await $_getPrefetchedDataByColumns<
                          PokemonSpeciesRow,
                          $PokemonSpeciesTable,
                          PokemonEvolutionRow,
                          $PokemonEvolutionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonSpeciesTableReferences
                              ._outgoingEvolutionsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonSpeciesTableReferences(
                                db,
                                table,
                                p0,
                              ).outgoingEvolutions,
                          currentColumn: 'id',
                          referencedColumn: 'from_species_id',
                          typedResults: items,
                        ),
                      if (incomingEvolutions)
                        await $_getPrefetchedDataByColumns<
                          PokemonSpeciesRow,
                          $PokemonSpeciesTable,
                          PokemonEvolutionRow,
                          $PokemonEvolutionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonSpeciesTableReferences
                              ._incomingEvolutionsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonSpeciesTableReferences(
                                db,
                                table,
                                p0,
                              ).incomingEvolutions,
                          currentColumn: 'id',
                          referencedColumn: 'to_species_id',
                          typedResults: items,
                        ),
                      if (pokemonVarietiesRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonSpeciesRow,
                          $PokemonSpeciesTable,
                          PokemonVarietyRow,
                          $PokemonVarietiesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonSpeciesTableReferences
                              ._pokemonVarietiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonSpeciesTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonVarietiesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'species_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PokemonSpeciesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonSpeciesTable,
      PokemonSpeciesRow,
      $$PokemonSpeciesTableFilterComposer,
      $$PokemonSpeciesTableOrderingComposer,
      $$PokemonSpeciesTableAnnotationComposer,
      $$PokemonSpeciesTableCreateCompanionBuilder,
      $$PokemonSpeciesTableUpdateCompanionBuilder,
      (PokemonSpeciesRow, $$PokemonSpeciesTableReferences),
      PokemonSpeciesRow,
      PrefetchHooks Function({
        bool speciesEggGroupLinksRefs,
        bool outgoingEvolutions,
        bool incomingEvolutions,
        bool pokemonVarietiesRefs,
      })
    >;
typedef $$EggGroupsTableCreateCompanionBuilder = EggGroupsCompanion Function({
  Value<int> id,
  required String name,
});
typedef $$EggGroupsTableUpdateCompanionBuilder = EggGroupsCompanion Function({
  Value<int> id,
  Value<String> name,
});

final class $$EggGroupsTableReferences
    extends BaseReferences<_$AppDatabase, $EggGroupsTable, EggGroupRow> {
  $$EggGroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $SpeciesEggGroupLinksTable,
    List<SpeciesEggGroupLinkRow>
  >
  _speciesEggGroupLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.speciesEggGroupLinks,
        aliasName: 'egg_groups__id__species_egg_group_links__egg_group_id',
      );

  $$SpeciesEggGroupLinksTableProcessedTableManager
  get speciesEggGroupLinksRefs {
    final manager = $$SpeciesEggGroupLinksTableTableManager(
      $_db,
      $_db.speciesEggGroupLinks,
    ).filter((f) => f.eggGroupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _speciesEggGroupLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EggGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $EggGroupsTable> {
  $$EggGroupsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> speciesEggGroupLinksRefs(
    Expression<bool> Function($$SpeciesEggGroupLinksTableFilterComposer f) f,
  ) {
    final $$SpeciesEggGroupLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.speciesEggGroupLinks,
      getReferencedColumn: (t) => t.eggGroupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpeciesEggGroupLinksTableFilterComposer(
            $db: $db,
            $table: $db.speciesEggGroupLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EggGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $EggGroupsTable> {
  $$EggGroupsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EggGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EggGroupsTable> {
  $$EggGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> speciesEggGroupLinksRefs<T extends Object>(
    Expression<T> Function($$SpeciesEggGroupLinksTableAnnotationComposer a) f,
  ) {
    final $$SpeciesEggGroupLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.speciesEggGroupLinks,
          getReferencedColumn: (t) => t.eggGroupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SpeciesEggGroupLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.speciesEggGroupLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$EggGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EggGroupsTable,
          EggGroupRow,
          $$EggGroupsTableFilterComposer,
          $$EggGroupsTableOrderingComposer,
          $$EggGroupsTableAnnotationComposer,
          $$EggGroupsTableCreateCompanionBuilder,
          $$EggGroupsTableUpdateCompanionBuilder,
          (EggGroupRow, $$EggGroupsTableReferences),
          EggGroupRow,
          PrefetchHooks Function({bool speciesEggGroupLinksRefs})
        > {
  $$EggGroupsTableTableManager(_$AppDatabase db, $EggGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EggGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EggGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EggGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => EggGroupsCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => EggGroupsCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EggGroupsTable, EggGroupRow>(table),
                  $$EggGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({speciesEggGroupLinksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (speciesEggGroupLinksRefs) db.speciesEggGroupLinks,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (speciesEggGroupLinksRefs)
                    await $_getPrefetchedDataByColumns<
                      EggGroupRow,
                      $EggGroupsTable,
                      SpeciesEggGroupLinkRow,
                      $SpeciesEggGroupLinksTable
                    >(
                      currentTable: table,
                      referencedTable: $$EggGroupsTableReferences
                          ._speciesEggGroupLinksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$EggGroupsTableReferences(
                            db,
                            table,
                            p0,
                          ).speciesEggGroupLinksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'egg_group_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EggGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EggGroupsTable,
      EggGroupRow,
      $$EggGroupsTableFilterComposer,
      $$EggGroupsTableOrderingComposer,
      $$EggGroupsTableAnnotationComposer,
      $$EggGroupsTableCreateCompanionBuilder,
      $$EggGroupsTableUpdateCompanionBuilder,
      (EggGroupRow, $$EggGroupsTableReferences),
      EggGroupRow,
      PrefetchHooks Function({bool speciesEggGroupLinksRefs})
    >;
typedef $$SpeciesEggGroupLinksTableCreateCompanionBuilder =
    SpeciesEggGroupLinksCompanion Function({
      required int speciesId,
      required int eggGroupId,
      Value<int> rowid,
    });
typedef $$SpeciesEggGroupLinksTableUpdateCompanionBuilder =
    SpeciesEggGroupLinksCompanion Function({
      Value<int> speciesId,
      Value<int> eggGroupId,
      Value<int> rowid,
    });

final class $$SpeciesEggGroupLinksTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SpeciesEggGroupLinksTable,
          SpeciesEggGroupLinkRow
        > {
  $$SpeciesEggGroupLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonSpeciesTable _speciesIdTable(_$AppDatabase db) => db
      .pokemonSpecies
      .createAlias('species_egg_group_links__species_id__pokemon_species__id');

  $$PokemonSpeciesTableProcessedTableManager get speciesId {
    final $_column = $_itemColumn<int>('species_id')!;

    final manager = $$PokemonSpeciesTableTableManager(
      $_db,
      $_db.pokemonSpecies,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_speciesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EggGroupsTable _eggGroupIdTable(_$AppDatabase db) => db.eggGroups
      .createAlias('species_egg_group_links__egg_group_id__egg_groups__id');

  $$EggGroupsTableProcessedTableManager get eggGroupId {
    final $_column = $_itemColumn<int>('egg_group_id')!;

    final manager = $$EggGroupsTableTableManager(
      $_db,
      $_db.eggGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eggGroupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SpeciesEggGroupLinksTableFilterComposer
    extends Composer<_$AppDatabase, $SpeciesEggGroupLinksTable> {
  $$SpeciesEggGroupLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PokemonSpeciesTableFilterComposer get speciesId {
    final $$PokemonSpeciesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EggGroupsTableFilterComposer get eggGroupId {
    final $$EggGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eggGroupId,
      referencedTable: $db.eggGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EggGroupsTableFilterComposer(
            $db: $db,
            $table: $db.eggGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeciesEggGroupLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $SpeciesEggGroupLinksTable> {
  $$SpeciesEggGroupLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PokemonSpeciesTableOrderingComposer get speciesId {
    final $$PokemonSpeciesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EggGroupsTableOrderingComposer get eggGroupId {
    final $$EggGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eggGroupId,
      referencedTable: $db.eggGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EggGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.eggGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeciesEggGroupLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpeciesEggGroupLinksTable> {
  $$SpeciesEggGroupLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PokemonSpeciesTableAnnotationComposer get speciesId {
    final $$PokemonSpeciesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EggGroupsTableAnnotationComposer get eggGroupId {
    final $$EggGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eggGroupId,
      referencedTable: $db.eggGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EggGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.eggGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpeciesEggGroupLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpeciesEggGroupLinksTable,
          SpeciesEggGroupLinkRow,
          $$SpeciesEggGroupLinksTableFilterComposer,
          $$SpeciesEggGroupLinksTableOrderingComposer,
          $$SpeciesEggGroupLinksTableAnnotationComposer,
          $$SpeciesEggGroupLinksTableCreateCompanionBuilder,
          $$SpeciesEggGroupLinksTableUpdateCompanionBuilder,
          (SpeciesEggGroupLinkRow, $$SpeciesEggGroupLinksTableReferences),
          SpeciesEggGroupLinkRow,
          PrefetchHooks Function({bool speciesId, bool eggGroupId})
        > {
  $$SpeciesEggGroupLinksTableTableManager(
    _$AppDatabase db,
    $SpeciesEggGroupLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpeciesEggGroupLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpeciesEggGroupLinksTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SpeciesEggGroupLinksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> speciesId = const Value.absent(),
                Value<int> eggGroupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpeciesEggGroupLinksCompanion(
                speciesId: speciesId,
                eggGroupId: eggGroupId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int speciesId,
                required int eggGroupId,
                Value<int> rowid = const Value.absent(),
              }) => SpeciesEggGroupLinksCompanion.insert(
                speciesId: speciesId,
                eggGroupId: eggGroupId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $SpeciesEggGroupLinksTable,
                    SpeciesEggGroupLinkRow
                  >(table),
                  $$SpeciesEggGroupLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({speciesId = false, eggGroupId = false}) {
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
                    if (speciesId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.speciesId,
                        referencedTable: $$SpeciesEggGroupLinksTableReferences
                            ._speciesIdTable(db),
                        referencedColumn: $$SpeciesEggGroupLinksTableReferences
                            ._speciesIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (eggGroupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.eggGroupId,
                        referencedTable: $$SpeciesEggGroupLinksTableReferences
                            ._eggGroupIdTable(db),
                        referencedColumn: $$SpeciesEggGroupLinksTableReferences
                            ._eggGroupIdTable(db)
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

typedef $$SpeciesEggGroupLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpeciesEggGroupLinksTable,
      SpeciesEggGroupLinkRow,
      $$SpeciesEggGroupLinksTableFilterComposer,
      $$SpeciesEggGroupLinksTableOrderingComposer,
      $$SpeciesEggGroupLinksTableAnnotationComposer,
      $$SpeciesEggGroupLinksTableCreateCompanionBuilder,
      $$SpeciesEggGroupLinksTableUpdateCompanionBuilder,
      (SpeciesEggGroupLinkRow, $$SpeciesEggGroupLinksTableReferences),
      SpeciesEggGroupLinkRow,
      PrefetchHooks Function({bool speciesId, bool eggGroupId})
    >;
typedef $$PokemonEvolutionsTableCreateCompanionBuilder =
    PokemonEvolutionsCompanion Function({
      Value<int> id,
      required int fromSpeciesId,
      required int toSpeciesId,
      required String trigger,
      Value<int?> minimumLevel,
      Value<String?> item,
      Value<String?> heldItem,
      Value<String?> timeOfDay,
      Value<int?> minimumHappiness,
      Value<int?> minimumAffection,
      Value<int?> minimumBeauty,
      Value<String?> knownMove,
      Value<String?> knownMoveType,
      Value<String?> location,
      Value<String?> gender,
      Value<String?> tradeSpecies,
      Value<String?> partySpecies,
      Value<String?> partyType,
      Value<int?> relativePhysicalStats,
      Value<bool> needsOverworldRain,
      Value<bool> turnUpsideDown,
    });
typedef $$PokemonEvolutionsTableUpdateCompanionBuilder =
    PokemonEvolutionsCompanion Function({
      Value<int> id,
      Value<int> fromSpeciesId,
      Value<int> toSpeciesId,
      Value<String> trigger,
      Value<int?> minimumLevel,
      Value<String?> item,
      Value<String?> heldItem,
      Value<String?> timeOfDay,
      Value<int?> minimumHappiness,
      Value<int?> minimumAffection,
      Value<int?> minimumBeauty,
      Value<String?> knownMove,
      Value<String?> knownMoveType,
      Value<String?> location,
      Value<String?> gender,
      Value<String?> tradeSpecies,
      Value<String?> partySpecies,
      Value<String?> partyType,
      Value<int?> relativePhysicalStats,
      Value<bool> needsOverworldRain,
      Value<bool> turnUpsideDown,
    });

final class $$PokemonEvolutionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PokemonEvolutionsTable,
          PokemonEvolutionRow
        > {
  $$PokemonEvolutionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonSpeciesTable _fromSpeciesIdTable(_$AppDatabase db) => db
      .pokemonSpecies
      .createAlias('pokemon_evolutions__from_species_id__pokemon_species__id');

  $$PokemonSpeciesTableProcessedTableManager get fromSpeciesId {
    final $_column = $_itemColumn<int>('from_species_id')!;

    final manager = $$PokemonSpeciesTableTableManager(
      $_db,
      $_db.pokemonSpecies,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fromSpeciesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PokemonSpeciesTable _toSpeciesIdTable(_$AppDatabase db) => db
      .pokemonSpecies
      .createAlias('pokemon_evolutions__to_species_id__pokemon_species__id');

  $$PokemonSpeciesTableProcessedTableManager get toSpeciesId {
    final $_column = $_itemColumn<int>('to_species_id')!;

    final manager = $$PokemonSpeciesTableTableManager(
      $_db,
      $_db.pokemonSpecies,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toSpeciesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PokemonEvolutionsTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonEvolutionsTable> {
  $$PokemonEvolutionsTableFilterComposer({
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

  ColumnFilters<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minimumLevel => $composableBuilder(
    column: $table.minimumLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get heldItem => $composableBuilder(
    column: $table.heldItem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeOfDay => $composableBuilder(
    column: $table.timeOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minimumHappiness => $composableBuilder(
    column: $table.minimumHappiness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minimumAffection => $composableBuilder(
    column: $table.minimumAffection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minimumBeauty => $composableBuilder(
    column: $table.minimumBeauty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get knownMove => $composableBuilder(
    column: $table.knownMove,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get knownMoveType => $composableBuilder(
    column: $table.knownMoveType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tradeSpecies => $composableBuilder(
    column: $table.tradeSpecies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partySpecies => $composableBuilder(
    column: $table.partySpecies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partyType => $composableBuilder(
    column: $table.partyType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get relativePhysicalStats => $composableBuilder(
    column: $table.relativePhysicalStats,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsOverworldRain => $composableBuilder(
    column: $table.needsOverworldRain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get turnUpsideDown => $composableBuilder(
    column: $table.turnUpsideDown,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonSpeciesTableFilterComposer get fromSpeciesId {
    final $$PokemonSpeciesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromSpeciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonSpeciesTableFilterComposer get toSpeciesId {
    final $$PokemonSpeciesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toSpeciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonEvolutionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonEvolutionsTable> {
  $$PokemonEvolutionsTableOrderingComposer({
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

  ColumnOrderings<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minimumLevel => $composableBuilder(
    column: $table.minimumLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get heldItem => $composableBuilder(
    column: $table.heldItem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeOfDay => $composableBuilder(
    column: $table.timeOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minimumHappiness => $composableBuilder(
    column: $table.minimumHappiness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minimumAffection => $composableBuilder(
    column: $table.minimumAffection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minimumBeauty => $composableBuilder(
    column: $table.minimumBeauty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get knownMove => $composableBuilder(
    column: $table.knownMove,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get knownMoveType => $composableBuilder(
    column: $table.knownMoveType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tradeSpecies => $composableBuilder(
    column: $table.tradeSpecies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partySpecies => $composableBuilder(
    column: $table.partySpecies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partyType => $composableBuilder(
    column: $table.partyType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get relativePhysicalStats => $composableBuilder(
    column: $table.relativePhysicalStats,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsOverworldRain => $composableBuilder(
    column: $table.needsOverworldRain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get turnUpsideDown => $composableBuilder(
    column: $table.turnUpsideDown,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonSpeciesTableOrderingComposer get fromSpeciesId {
    final $$PokemonSpeciesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromSpeciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonSpeciesTableOrderingComposer get toSpeciesId {
    final $$PokemonSpeciesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toSpeciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonEvolutionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonEvolutionsTable> {
  $$PokemonEvolutionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumn<int> get minimumLevel => $composableBuilder(
    column: $table.minimumLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<String> get heldItem =>
      $composableBuilder(column: $table.heldItem, builder: (column) => column);

  GeneratedColumn<String> get timeOfDay =>
      $composableBuilder(column: $table.timeOfDay, builder: (column) => column);

  GeneratedColumn<int> get minimumHappiness => $composableBuilder(
    column: $table.minimumHappiness,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minimumAffection => $composableBuilder(
    column: $table.minimumAffection,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minimumBeauty => $composableBuilder(
    column: $table.minimumBeauty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get knownMove =>
      $composableBuilder(column: $table.knownMove, builder: (column) => column);

  GeneratedColumn<String> get knownMoveType => $composableBuilder(
    column: $table.knownMoveType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get tradeSpecies => $composableBuilder(
    column: $table.tradeSpecies,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partySpecies => $composableBuilder(
    column: $table.partySpecies,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partyType =>
      $composableBuilder(column: $table.partyType, builder: (column) => column);

  GeneratedColumn<int> get relativePhysicalStats => $composableBuilder(
    column: $table.relativePhysicalStats,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get needsOverworldRain => $composableBuilder(
    column: $table.needsOverworldRain,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get turnUpsideDown => $composableBuilder(
    column: $table.turnUpsideDown,
    builder: (column) => column,
  );

  $$PokemonSpeciesTableAnnotationComposer get fromSpeciesId {
    final $$PokemonSpeciesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromSpeciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonSpeciesTableAnnotationComposer get toSpeciesId {
    final $$PokemonSpeciesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toSpeciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonEvolutionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonEvolutionsTable,
          PokemonEvolutionRow,
          $$PokemonEvolutionsTableFilterComposer,
          $$PokemonEvolutionsTableOrderingComposer,
          $$PokemonEvolutionsTableAnnotationComposer,
          $$PokemonEvolutionsTableCreateCompanionBuilder,
          $$PokemonEvolutionsTableUpdateCompanionBuilder,
          (PokemonEvolutionRow, $$PokemonEvolutionsTableReferences),
          PokemonEvolutionRow,
          PrefetchHooks Function({bool fromSpeciesId, bool toSpeciesId})
        > {
  $$PokemonEvolutionsTableTableManager(
    _$AppDatabase db,
    $PokemonEvolutionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonEvolutionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonEvolutionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonEvolutionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> fromSpeciesId = const Value.absent(),
                Value<int> toSpeciesId = const Value.absent(),
                Value<String> trigger = const Value.absent(),
                Value<int?> minimumLevel = const Value.absent(),
                Value<String?> item = const Value.absent(),
                Value<String?> heldItem = const Value.absent(),
                Value<String?> timeOfDay = const Value.absent(),
                Value<int?> minimumHappiness = const Value.absent(),
                Value<int?> minimumAffection = const Value.absent(),
                Value<int?> minimumBeauty = const Value.absent(),
                Value<String?> knownMove = const Value.absent(),
                Value<String?> knownMoveType = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<String?> tradeSpecies = const Value.absent(),
                Value<String?> partySpecies = const Value.absent(),
                Value<String?> partyType = const Value.absent(),
                Value<int?> relativePhysicalStats = const Value.absent(),
                Value<bool> needsOverworldRain = const Value.absent(),
                Value<bool> turnUpsideDown = const Value.absent(),
              }) => PokemonEvolutionsCompanion(
                id: id,
                fromSpeciesId: fromSpeciesId,
                toSpeciesId: toSpeciesId,
                trigger: trigger,
                minimumLevel: minimumLevel,
                item: item,
                heldItem: heldItem,
                timeOfDay: timeOfDay,
                minimumHappiness: minimumHappiness,
                minimumAffection: minimumAffection,
                minimumBeauty: minimumBeauty,
                knownMove: knownMove,
                knownMoveType: knownMoveType,
                location: location,
                gender: gender,
                tradeSpecies: tradeSpecies,
                partySpecies: partySpecies,
                partyType: partyType,
                relativePhysicalStats: relativePhysicalStats,
                needsOverworldRain: needsOverworldRain,
                turnUpsideDown: turnUpsideDown,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int fromSpeciesId,
                required int toSpeciesId,
                required String trigger,
                Value<int?> minimumLevel = const Value.absent(),
                Value<String?> item = const Value.absent(),
                Value<String?> heldItem = const Value.absent(),
                Value<String?> timeOfDay = const Value.absent(),
                Value<int?> minimumHappiness = const Value.absent(),
                Value<int?> minimumAffection = const Value.absent(),
                Value<int?> minimumBeauty = const Value.absent(),
                Value<String?> knownMove = const Value.absent(),
                Value<String?> knownMoveType = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<String?> tradeSpecies = const Value.absent(),
                Value<String?> partySpecies = const Value.absent(),
                Value<String?> partyType = const Value.absent(),
                Value<int?> relativePhysicalStats = const Value.absent(),
                Value<bool> needsOverworldRain = const Value.absent(),
                Value<bool> turnUpsideDown = const Value.absent(),
              }) => PokemonEvolutionsCompanion.insert(
                id: id,
                fromSpeciesId: fromSpeciesId,
                toSpeciesId: toSpeciesId,
                trigger: trigger,
                minimumLevel: minimumLevel,
                item: item,
                heldItem: heldItem,
                timeOfDay: timeOfDay,
                minimumHappiness: minimumHappiness,
                minimumAffection: minimumAffection,
                minimumBeauty: minimumBeauty,
                knownMove: knownMove,
                knownMoveType: knownMoveType,
                location: location,
                gender: gender,
                tradeSpecies: tradeSpecies,
                partySpecies: partySpecies,
                partyType: partyType,
                relativePhysicalStats: relativePhysicalStats,
                needsOverworldRain: needsOverworldRain,
                turnUpsideDown: turnUpsideDown,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonEvolutionsTable, PokemonEvolutionRow>(
                    table,
                  ),
                  $$PokemonEvolutionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({fromSpeciesId = false, toSpeciesId = false}) {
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
                        if (fromSpeciesId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fromSpeciesId,
                            referencedTable: $$PokemonEvolutionsTableReferences
                                ._fromSpeciesIdTable(db),
                            referencedColumn: $$PokemonEvolutionsTableReferences
                                ._fromSpeciesIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (toSpeciesId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.toSpeciesId,
                            referencedTable: $$PokemonEvolutionsTableReferences
                                ._toSpeciesIdTable(db),
                            referencedColumn: $$PokemonEvolutionsTableReferences
                                ._toSpeciesIdTable(db)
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

typedef $$PokemonEvolutionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonEvolutionsTable,
      PokemonEvolutionRow,
      $$PokemonEvolutionsTableFilterComposer,
      $$PokemonEvolutionsTableOrderingComposer,
      $$PokemonEvolutionsTableAnnotationComposer,
      $$PokemonEvolutionsTableCreateCompanionBuilder,
      $$PokemonEvolutionsTableUpdateCompanionBuilder,
      (PokemonEvolutionRow, $$PokemonEvolutionsTableReferences),
      PokemonEvolutionRow,
      PrefetchHooks Function({bool fromSpeciesId, bool toSpeciesId})
    >;
typedef $$PokemonVarietiesTableCreateCompanionBuilder =
    PokemonVarietiesCompanion Function({
      Value<int> pokemonId,
      required int speciesId,
      required String name,
      required bool isDefault,
      Value<String?> spriteUrl,
      Value<String?> artworkUrl,
      Value<String?> shinySpriteUrl,
      Value<String?> shinyArtworkUrl,
    });
typedef $$PokemonVarietiesTableUpdateCompanionBuilder =
    PokemonVarietiesCompanion Function({
      Value<int> pokemonId,
      Value<int> speciesId,
      Value<String> name,
      Value<bool> isDefault,
      Value<String?> spriteUrl,
      Value<String?> artworkUrl,
      Value<String?> shinySpriteUrl,
      Value<String?> shinyArtworkUrl,
    });

final class $$PokemonVarietiesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PokemonVarietiesTable,
          PokemonVarietyRow
        > {
  $$PokemonVarietiesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonSpeciesTable _speciesIdTable(_$AppDatabase db) => db
      .pokemonSpecies
      .createAlias('pokemon_varieties__species_id__pokemon_species__id');

  $$PokemonSpeciesTableProcessedTableManager get speciesId {
    final $_column = $_itemColumn<int>('species_id')!;

    final manager = $$PokemonSpeciesTableTableManager(
      $_db,
      $_db.pokemonSpecies,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_speciesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PokemonFormsTable, List<PokemonFormRow>>
  _pokemonFormsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pokemonForms,
    aliasName: 'pokemon_varieties__pokemon_id__pokemon_forms__pokemon_id',
  );

  $$PokemonFormsTableProcessedTableManager get pokemonFormsRefs {
    final manager = $$PokemonFormsTableTableManager($_db, $_db.pokemonForms)
        .filter(
          (f) =>
              f.pokemonId.pokemonId.sqlEquals($_itemColumn<int>('pokemon_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_pokemonFormsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PokemonVarietiesTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonVarietiesTable> {
  $$PokemonVarietiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get pokemonId => $composableBuilder(
    column: $table.pokemonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artworkUrl => $composableBuilder(
    column: $table.artworkUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shinyArtworkUrl => $composableBuilder(
    column: $table.shinyArtworkUrl,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonSpeciesTableFilterComposer get speciesId {
    final $$PokemonSpeciesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> pokemonFormsRefs(
    Expression<bool> Function($$PokemonFormsTableFilterComposer f) f,
  ) {
    final $$PokemonFormsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonForms,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonFormsTableFilterComposer(
            $db: $db,
            $table: $db.pokemonForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PokemonVarietiesTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonVarietiesTable> {
  $$PokemonVarietiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get pokemonId => $composableBuilder(
    column: $table.pokemonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artworkUrl => $composableBuilder(
    column: $table.artworkUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shinyArtworkUrl => $composableBuilder(
    column: $table.shinyArtworkUrl,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonSpeciesTableOrderingComposer get speciesId {
    final $$PokemonSpeciesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonVarietiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonVarietiesTable> {
  $$PokemonVarietiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get pokemonId =>
      $composableBuilder(column: $table.pokemonId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<String> get spriteUrl =>
      $composableBuilder(column: $table.spriteUrl, builder: (column) => column);

  GeneratedColumn<String> get artworkUrl => $composableBuilder(
    column: $table.artworkUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shinyArtworkUrl => $composableBuilder(
    column: $table.shinyArtworkUrl,
    builder: (column) => column,
  );

  $$PokemonSpeciesTableAnnotationComposer get speciesId {
    final $$PokemonSpeciesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.speciesId,
      referencedTable: $db.pokemonSpecies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonSpeciesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonSpecies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> pokemonFormsRefs<T extends Object>(
    Expression<T> Function($$PokemonFormsTableAnnotationComposer a) f,
  ) {
    final $$PokemonFormsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonForms,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonFormsTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PokemonVarietiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonVarietiesTable,
          PokemonVarietyRow,
          $$PokemonVarietiesTableFilterComposer,
          $$PokemonVarietiesTableOrderingComposer,
          $$PokemonVarietiesTableAnnotationComposer,
          $$PokemonVarietiesTableCreateCompanionBuilder,
          $$PokemonVarietiesTableUpdateCompanionBuilder,
          (PokemonVarietyRow, $$PokemonVarietiesTableReferences),
          PokemonVarietyRow,
          PrefetchHooks Function({bool speciesId, bool pokemonFormsRefs})
        > {
  $$PokemonVarietiesTableTableManager(
    _$AppDatabase db,
    $PokemonVarietiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonVarietiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonVarietiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonVarietiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                Value<int> speciesId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<String?> spriteUrl = const Value.absent(),
                Value<String?> artworkUrl = const Value.absent(),
                Value<String?> shinySpriteUrl = const Value.absent(),
                Value<String?> shinyArtworkUrl = const Value.absent(),
              }) => PokemonVarietiesCompanion(
                pokemonId: pokemonId,
                speciesId: speciesId,
                name: name,
                isDefault: isDefault,
                spriteUrl: spriteUrl,
                artworkUrl: artworkUrl,
                shinySpriteUrl: shinySpriteUrl,
                shinyArtworkUrl: shinyArtworkUrl,
              ),
          createCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                required int speciesId,
                required String name,
                required bool isDefault,
                Value<String?> spriteUrl = const Value.absent(),
                Value<String?> artworkUrl = const Value.absent(),
                Value<String?> shinySpriteUrl = const Value.absent(),
                Value<String?> shinyArtworkUrl = const Value.absent(),
              }) => PokemonVarietiesCompanion.insert(
                pokemonId: pokemonId,
                speciesId: speciesId,
                name: name,
                isDefault: isDefault,
                spriteUrl: spriteUrl,
                artworkUrl: artworkUrl,
                shinySpriteUrl: shinySpriteUrl,
                shinyArtworkUrl: shinyArtworkUrl,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonVarietiesTable, PokemonVarietyRow>(table),
                  $$PokemonVarietiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({speciesId = false, pokemonFormsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pokemonFormsRefs) db.pokemonForms,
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
                        if (speciesId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.speciesId,
                            referencedTable: $$PokemonVarietiesTableReferences
                                ._speciesIdTable(db),
                            referencedColumn: $$PokemonVarietiesTableReferences
                                ._speciesIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pokemonFormsRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonVarietyRow,
                          $PokemonVarietiesTable,
                          PokemonFormRow,
                          $PokemonFormsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonVarietiesTableReferences
                              ._pokemonFormsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonVarietiesTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonFormsRefs,
                          currentColumn: 'pokemon_id',
                          referencedColumn: 'pokemon_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PokemonVarietiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonVarietiesTable,
      PokemonVarietyRow,
      $$PokemonVarietiesTableFilterComposer,
      $$PokemonVarietiesTableOrderingComposer,
      $$PokemonVarietiesTableAnnotationComposer,
      $$PokemonVarietiesTableCreateCompanionBuilder,
      $$PokemonVarietiesTableUpdateCompanionBuilder,
      (PokemonVarietyRow, $$PokemonVarietiesTableReferences),
      PokemonVarietyRow,
      PrefetchHooks Function({bool speciesId, bool pokemonFormsRefs})
    >;
typedef $$PokemonFormsTableCreateCompanionBuilder =
    PokemonFormsCompanion Function({
      Value<int> id,
      required int pokemonId,
      required String name,
      Value<String?> formName,
      required bool isDefault,
      required bool isMega,
      required bool isBattleOnly,
      Value<String?> spriteUrl,
      Value<String?> shinySpriteUrl,
    });
typedef $$PokemonFormsTableUpdateCompanionBuilder =
    PokemonFormsCompanion Function({
      Value<int> id,
      Value<int> pokemonId,
      Value<String> name,
      Value<String?> formName,
      Value<bool> isDefault,
      Value<bool> isMega,
      Value<bool> isBattleOnly,
      Value<String?> spriteUrl,
      Value<String?> shinySpriteUrl,
    });

final class $$PokemonFormsTableReferences
    extends BaseReferences<_$AppDatabase, $PokemonFormsTable, PokemonFormRow> {
  $$PokemonFormsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PokemonVarietiesTable _pokemonIdTable(_$AppDatabase db) => db
      .pokemonVarieties
      .createAlias('pokemon_forms__pokemon_id__pokemon_varieties__pokemon_id');

  $$PokemonVarietiesTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonVarietiesTableTableManager(
      $_db,
      $_db.pokemonVarieties,
    ).filter((f) => f.pokemonId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $PokemonFormTypeLinksTable,
    List<PokemonFormTypeLinkRow>
  >
  _pokemonFormTypeLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pokemonFormTypeLinks,
        aliasName: 'pokemon_forms__id__pokemon_form_type_links__form_id',
      );

  $$PokemonFormTypeLinksTableProcessedTableManager
  get pokemonFormTypeLinksRefs {
    final manager = $$PokemonFormTypeLinksTableTableManager(
      $_db,
      $_db.pokemonFormTypeLinks,
    ).filter((f) => f.formId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonFormTypeLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PokemonFormsTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonFormsTable> {
  $$PokemonFormsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formName => $composableBuilder(
    column: $table.formName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMega => $composableBuilder(
    column: $table.isMega,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBattleOnly => $composableBuilder(
    column: $table.isBattleOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonVarietiesTableFilterComposer get pokemonId {
    final $$PokemonVarietiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonVarieties,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonVarietiesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonVarieties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> pokemonFormTypeLinksRefs(
    Expression<bool> Function($$PokemonFormTypeLinksTableFilterComposer f) f,
  ) {
    final $$PokemonFormTypeLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonFormTypeLinks,
      getReferencedColumn: (t) => t.formId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonFormTypeLinksTableFilterComposer(
            $db: $db,
            $table: $db.pokemonFormTypeLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PokemonFormsTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonFormsTable> {
  $$PokemonFormsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formName => $composableBuilder(
    column: $table.formName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMega => $composableBuilder(
    column: $table.isMega,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBattleOnly => $composableBuilder(
    column: $table.isBattleOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spriteUrl => $composableBuilder(
    column: $table.spriteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonVarietiesTableOrderingComposer get pokemonId {
    final $$PokemonVarietiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonVarieties,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonVarietiesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonVarieties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonFormsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonFormsTable> {
  $$PokemonFormsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get formName =>
      $composableBuilder(column: $table.formName, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<bool> get isMega =>
      $composableBuilder(column: $table.isMega, builder: (column) => column);

  GeneratedColumn<bool> get isBattleOnly => $composableBuilder(
    column: $table.isBattleOnly,
    builder: (column) => column,
  );

  GeneratedColumn<String> get spriteUrl =>
      $composableBuilder(column: $table.spriteUrl, builder: (column) => column);

  GeneratedColumn<String> get shinySpriteUrl => $composableBuilder(
    column: $table.shinySpriteUrl,
    builder: (column) => column,
  );

  $$PokemonVarietiesTableAnnotationComposer get pokemonId {
    final $$PokemonVarietiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemonVarieties,
      getReferencedColumn: (t) => t.pokemonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonVarietiesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonVarieties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> pokemonFormTypeLinksRefs<T extends Object>(
    Expression<T> Function($$PokemonFormTypeLinksTableAnnotationComposer a) f,
  ) {
    final $$PokemonFormTypeLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.pokemonFormTypeLinks,
          getReferencedColumn: (t) => t.formId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PokemonFormTypeLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.pokemonFormTypeLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PokemonFormsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonFormsTable,
          PokemonFormRow,
          $$PokemonFormsTableFilterComposer,
          $$PokemonFormsTableOrderingComposer,
          $$PokemonFormsTableAnnotationComposer,
          $$PokemonFormsTableCreateCompanionBuilder,
          $$PokemonFormsTableUpdateCompanionBuilder,
          (PokemonFormRow, $$PokemonFormsTableReferences),
          PokemonFormRow,
          PrefetchHooks Function({
            bool pokemonId,
            bool pokemonFormTypeLinksRefs,
          })
        > {
  $$PokemonFormsTableTableManager(_$AppDatabase db, $PokemonFormsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonFormsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonFormsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonFormsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> pokemonId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> formName = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isMega = const Value.absent(),
                Value<bool> isBattleOnly = const Value.absent(),
                Value<String?> spriteUrl = const Value.absent(),
                Value<String?> shinySpriteUrl = const Value.absent(),
              }) => PokemonFormsCompanion(
                id: id,
                pokemonId: pokemonId,
                name: name,
                formName: formName,
                isDefault: isDefault,
                isMega: isMega,
                isBattleOnly: isBattleOnly,
                spriteUrl: spriteUrl,
                shinySpriteUrl: shinySpriteUrl,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int pokemonId,
                required String name,
                Value<String?> formName = const Value.absent(),
                required bool isDefault,
                required bool isMega,
                required bool isBattleOnly,
                Value<String?> spriteUrl = const Value.absent(),
                Value<String?> shinySpriteUrl = const Value.absent(),
              }) => PokemonFormsCompanion.insert(
                id: id,
                pokemonId: pokemonId,
                name: name,
                formName: formName,
                isDefault: isDefault,
                isMega: isMega,
                isBattleOnly: isBattleOnly,
                spriteUrl: spriteUrl,
                shinySpriteUrl: shinySpriteUrl,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonFormsTable, PokemonFormRow>(table),
                  $$PokemonFormsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({pokemonId = false, pokemonFormTypeLinksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pokemonFormTypeLinksRefs) db.pokemonFormTypeLinks,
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
                        if (pokemonId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pokemonId,
                            referencedTable: $$PokemonFormsTableReferences
                                ._pokemonIdTable(db),
                            referencedColumn: $$PokemonFormsTableReferences
                                ._pokemonIdTable(db)
                                .pokemonId,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pokemonFormTypeLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          PokemonFormRow,
                          $PokemonFormsTable,
                          PokemonFormTypeLinkRow,
                          $PokemonFormTypeLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$PokemonFormsTableReferences
                              ._pokemonFormTypeLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PokemonFormsTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonFormTypeLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'form_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PokemonFormsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonFormsTable,
      PokemonFormRow,
      $$PokemonFormsTableFilterComposer,
      $$PokemonFormsTableOrderingComposer,
      $$PokemonFormsTableAnnotationComposer,
      $$PokemonFormsTableCreateCompanionBuilder,
      $$PokemonFormsTableUpdateCompanionBuilder,
      (PokemonFormRow, $$PokemonFormsTableReferences),
      PokemonFormRow,
      PrefetchHooks Function({bool pokemonId, bool pokemonFormTypeLinksRefs})
    >;
typedef $$PokemonFormTypeLinksTableCreateCompanionBuilder =
    PokemonFormTypeLinksCompanion Function({
      required int formId,
      required int typeId,
      required int slot,
      Value<int> rowid,
    });
typedef $$PokemonFormTypeLinksTableUpdateCompanionBuilder =
    PokemonFormTypeLinksCompanion Function({
      Value<int> formId,
      Value<int> typeId,
      Value<int> slot,
      Value<int> rowid,
    });

final class $$PokemonFormTypeLinksTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PokemonFormTypeLinksTable,
          PokemonFormTypeLinkRow
        > {
  $$PokemonFormTypeLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonFormsTable _formIdTable(_$AppDatabase db) => db.pokemonForms
      .createAlias('pokemon_form_type_links__form_id__pokemon_forms__id');

  $$PokemonFormsTableProcessedTableManager get formId {
    final $_column = $_itemColumn<int>('form_id')!;

    final manager = $$PokemonFormsTableTableManager(
      $_db,
      $_db.pokemonForms,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_formIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PokemonTypesTable _typeIdTable(_$AppDatabase db) => db.pokemonTypes
      .createAlias('pokemon_form_type_links__type_id__pokemon_types__id');

  $$PokemonTypesTableProcessedTableManager get typeId {
    final $_column = $_itemColumn<int>('type_id')!;

    final manager = $$PokemonTypesTableTableManager(
      $_db,
      $_db.pokemonTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_typeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PokemonFormTypeLinksTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonFormTypeLinksTable> {
  $$PokemonFormTypeLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonFormsTableFilterComposer get formId {
    final $$PokemonFormsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.formId,
      referencedTable: $db.pokemonForms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonFormsTableFilterComposer(
            $db: $db,
            $table: $db.pokemonForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonTypesTableFilterComposer get typeId {
    final $$PokemonTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonFormTypeLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonFormTypeLinksTable> {
  $$PokemonFormTypeLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonFormsTableOrderingComposer get formId {
    final $$PokemonFormsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.formId,
      referencedTable: $db.pokemonForms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonFormsTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonTypesTableOrderingComposer get typeId {
    final $$PokemonTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonFormTypeLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonFormTypeLinksTable> {
  $$PokemonFormTypeLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  $$PokemonFormsTableAnnotationComposer get formId {
    final $$PokemonFormsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.formId,
      referencedTable: $db.pokemonForms,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonFormsTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonForms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonTypesTableAnnotationComposer get typeId {
    final $$PokemonTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonFormTypeLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonFormTypeLinksTable,
          PokemonFormTypeLinkRow,
          $$PokemonFormTypeLinksTableFilterComposer,
          $$PokemonFormTypeLinksTableOrderingComposer,
          $$PokemonFormTypeLinksTableAnnotationComposer,
          $$PokemonFormTypeLinksTableCreateCompanionBuilder,
          $$PokemonFormTypeLinksTableUpdateCompanionBuilder,
          (PokemonFormTypeLinkRow, $$PokemonFormTypeLinksTableReferences),
          PokemonFormTypeLinkRow,
          PrefetchHooks Function({bool formId, bool typeId})
        > {
  $$PokemonFormTypeLinksTableTableManager(
    _$AppDatabase db,
    $PokemonFormTypeLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonFormTypeLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonFormTypeLinksTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PokemonFormTypeLinksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> formId = const Value.absent(),
                Value<int> typeId = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PokemonFormTypeLinksCompanion(
                formId: formId,
                typeId: typeId,
                slot: slot,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int formId,
                required int typeId,
                required int slot,
                Value<int> rowid = const Value.absent(),
              }) => PokemonFormTypeLinksCompanion.insert(
                formId: formId,
                typeId: typeId,
                slot: slot,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PokemonFormTypeLinksTable,
                    PokemonFormTypeLinkRow
                  >(table),
                  $$PokemonFormTypeLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({formId = false, typeId = false}) {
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
                    if (formId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.formId,
                        referencedTable: $$PokemonFormTypeLinksTableReferences
                            ._formIdTable(db),
                        referencedColumn: $$PokemonFormTypeLinksTableReferences
                            ._formIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (typeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.typeId,
                        referencedTable: $$PokemonFormTypeLinksTableReferences
                            ._typeIdTable(db),
                        referencedColumn: $$PokemonFormTypeLinksTableReferences
                            ._typeIdTable(db)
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

typedef $$PokemonFormTypeLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonFormTypeLinksTable,
      PokemonFormTypeLinkRow,
      $$PokemonFormTypeLinksTableFilterComposer,
      $$PokemonFormTypeLinksTableOrderingComposer,
      $$PokemonFormTypeLinksTableAnnotationComposer,
      $$PokemonFormTypeLinksTableCreateCompanionBuilder,
      $$PokemonFormTypeLinksTableUpdateCompanionBuilder,
      (PokemonFormTypeLinkRow, $$PokemonFormTypeLinksTableReferences),
      PokemonFormTypeLinkRow,
      PrefetchHooks Function({bool formId, bool typeId})
    >;
typedef $$VersionGroupsTableCreateCompanionBuilder =
    VersionGroupsCompanion Function({
      Value<int> id,
      required String name,
      Value<int?> generationId,
      Value<int?> sortOrder,
    });
typedef $$VersionGroupsTableUpdateCompanionBuilder =
    VersionGroupsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int?> generationId,
      Value<int?> sortOrder,
    });

final class $$VersionGroupsTableReferences
    extends
        BaseReferences<_$AppDatabase, $VersionGroupsTable, VersionGroupRow> {
  $$VersionGroupsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$PokemonMoveLinksTable, List<PokemonMoveLinkRow>>
  _pokemonMoveLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pokemonMoveLinks,
    aliasName: 'version_groups__id__pokemon_move_links__version_group_id',
  );

  $$PokemonMoveLinksTableProcessedTableManager get pokemonMoveLinksRefs {
    final manager = $$PokemonMoveLinksTableTableManager(
      $_db,
      $_db.pokemonMoveLinks,
    ).filter((f) => f.versionGroupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonMoveLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VersionGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $VersionGroupsTable> {
  $$VersionGroupsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generationId => $composableBuilder(
    column: $table.generationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonMoveLinksRefs(
    Expression<bool> Function($$PokemonMoveLinksTableFilterComposer f) f,
  ) {
    final $$PokemonMoveLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveLinks,
      getReferencedColumn: (t) => t.versionGroupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveLinksTableFilterComposer(
            $db: $db,
            $table: $db.pokemonMoveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VersionGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $VersionGroupsTable> {
  $$VersionGroupsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generationId => $composableBuilder(
    column: $table.generationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VersionGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VersionGroupsTable> {
  $$VersionGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get generationId => $composableBuilder(
    column: $table.generationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> pokemonMoveLinksRefs<T extends Object>(
    Expression<T> Function($$PokemonMoveLinksTableAnnotationComposer a) f,
  ) {
    final $$PokemonMoveLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveLinks,
      getReferencedColumn: (t) => t.versionGroupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonMoveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VersionGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VersionGroupsTable,
          VersionGroupRow,
          $$VersionGroupsTableFilterComposer,
          $$VersionGroupsTableOrderingComposer,
          $$VersionGroupsTableAnnotationComposer,
          $$VersionGroupsTableCreateCompanionBuilder,
          $$VersionGroupsTableUpdateCompanionBuilder,
          (VersionGroupRow, $$VersionGroupsTableReferences),
          VersionGroupRow,
          PrefetchHooks Function({bool pokemonMoveLinksRefs})
        > {
  $$VersionGroupsTableTableManager(_$AppDatabase db, $VersionGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VersionGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VersionGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VersionGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> generationId = const Value.absent(),
                Value<int?> sortOrder = const Value.absent(),
              }) => VersionGroupsCompanion(
                id: id,
                name: name,
                generationId: generationId,
                sortOrder: sortOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int?> generationId = const Value.absent(),
                Value<int?> sortOrder = const Value.absent(),
              }) => VersionGroupsCompanion.insert(
                id: id,
                name: name,
                generationId: generationId,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VersionGroupsTable, VersionGroupRow>(table),
                  $$VersionGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonMoveLinksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pokemonMoveLinksRefs) db.pokemonMoveLinks,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pokemonMoveLinksRefs)
                    await $_getPrefetchedDataByColumns<
                      VersionGroupRow,
                      $VersionGroupsTable,
                      PokemonMoveLinkRow,
                      $PokemonMoveLinksTable
                    >(
                      currentTable: table,
                      referencedTable: $$VersionGroupsTableReferences
                          ._pokemonMoveLinksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$VersionGroupsTableReferences(
                            db,
                            table,
                            p0,
                          ).pokemonMoveLinksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'version_group_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$VersionGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VersionGroupsTable,
      VersionGroupRow,
      $$VersionGroupsTableFilterComposer,
      $$VersionGroupsTableOrderingComposer,
      $$VersionGroupsTableAnnotationComposer,
      $$VersionGroupsTableCreateCompanionBuilder,
      $$VersionGroupsTableUpdateCompanionBuilder,
      (VersionGroupRow, $$VersionGroupsTableReferences),
      VersionGroupRow,
      PrefetchHooks Function({bool pokemonMoveLinksRefs})
    >;
typedef $$MovesTableCreateCompanionBuilder = MovesCompanion Function({
  Value<int> id,
  required String name,
  Value<int?> typeId,
  Value<String?> damageClass,
  Value<int?> power,
  Value<int?> accuracy,
  Value<int?> pp,
  Value<int?> priority,
  Value<String?> effectSummary,
});
typedef $$MovesTableUpdateCompanionBuilder = MovesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int?> typeId,
  Value<String?> damageClass,
  Value<int?> power,
  Value<int?> accuracy,
  Value<int?> pp,
  Value<int?> priority,
  Value<String?> effectSummary,
});

final class $$MovesTableReferences
    extends BaseReferences<_$AppDatabase, $MovesTable, MoveRow> {
  $$MovesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PokemonTypesTable _typeIdTable(_$AppDatabase db) =>
      db.pokemonTypes.createAlias('moves__type_id__pokemon_types__id');

  $$PokemonTypesTableProcessedTableManager? get typeId {
    final $_column = $_itemColumn<int>('type_id');
    if ($_column == null) return null;
    final manager = $$PokemonTypesTableTableManager(
      $_db,
      $_db.pokemonTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_typeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PokemonMoveLinksTable, List<PokemonMoveLinkRow>>
  _pokemonMoveLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pokemonMoveLinks,
    aliasName: 'moves__id__pokemon_move_links__move_id',
  );

  $$PokemonMoveLinksTableProcessedTableManager get pokemonMoveLinksRefs {
    final manager = $$PokemonMoveLinksTableTableManager(
      $_db,
      $_db.pokemonMoveLinks,
    ).filter((f) => f.moveId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonMoveLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MovesTableFilterComposer extends Composer<_$AppDatabase, $MovesTable> {
  $$MovesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get damageClass => $composableBuilder(
    column: $table.damageClass,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pp => $composableBuilder(
    column: $table.pp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectSummary => $composableBuilder(
    column: $table.effectSummary,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonTypesTableFilterComposer get typeId {
    final $$PokemonTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> pokemonMoveLinksRefs(
    Expression<bool> Function($$PokemonMoveLinksTableFilterComposer f) f,
  ) {
    final $$PokemonMoveLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveLinks,
      getReferencedColumn: (t) => t.moveId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveLinksTableFilterComposer(
            $db: $db,
            $table: $db.pokemonMoveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MovesTableOrderingComposer
    extends Composer<_$AppDatabase, $MovesTable> {
  $$MovesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get damageClass => $composableBuilder(
    column: $table.damageClass,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pp => $composableBuilder(
    column: $table.pp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectSummary => $composableBuilder(
    column: $table.effectSummary,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonTypesTableOrderingComposer get typeId {
    final $$PokemonTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MovesTable> {
  $$MovesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get damageClass => $composableBuilder(
    column: $table.damageClass,
    builder: (column) => column,
  );

  GeneratedColumn<int> get power =>
      $composableBuilder(column: $table.power, builder: (column) => column);

  GeneratedColumn<int> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<int> get pp =>
      $composableBuilder(column: $table.pp, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get effectSummary => $composableBuilder(
    column: $table.effectSummary,
    builder: (column) => column,
  );

  $$PokemonTypesTableAnnotationComposer get typeId {
    final $$PokemonTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.typeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> pokemonMoveLinksRefs<T extends Object>(
    Expression<T> Function($$PokemonMoveLinksTableAnnotationComposer a) f,
  ) {
    final $$PokemonMoveLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveLinks,
      getReferencedColumn: (t) => t.moveId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonMoveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MovesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MovesTable,
          MoveRow,
          $$MovesTableFilterComposer,
          $$MovesTableOrderingComposer,
          $$MovesTableAnnotationComposer,
          $$MovesTableCreateCompanionBuilder,
          $$MovesTableUpdateCompanionBuilder,
          (MoveRow, $$MovesTableReferences),
          MoveRow,
          PrefetchHooks Function({bool typeId, bool pokemonMoveLinksRefs})
        > {
  $$MovesTableTableManager(_$AppDatabase db, $MovesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MovesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MovesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MovesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> typeId = const Value.absent(),
                Value<String?> damageClass = const Value.absent(),
                Value<int?> power = const Value.absent(),
                Value<int?> accuracy = const Value.absent(),
                Value<int?> pp = const Value.absent(),
                Value<int?> priority = const Value.absent(),
                Value<String?> effectSummary = const Value.absent(),
              }) => MovesCompanion(
                id: id,
                name: name,
                typeId: typeId,
                damageClass: damageClass,
                power: power,
                accuracy: accuracy,
                pp: pp,
                priority: priority,
                effectSummary: effectSummary,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int?> typeId = const Value.absent(),
                Value<String?> damageClass = const Value.absent(),
                Value<int?> power = const Value.absent(),
                Value<int?> accuracy = const Value.absent(),
                Value<int?> pp = const Value.absent(),
                Value<int?> priority = const Value.absent(),
                Value<String?> effectSummary = const Value.absent(),
              }) => MovesCompanion.insert(
                id: id,
                name: name,
                typeId: typeId,
                damageClass: damageClass,
                power: power,
                accuracy: accuracy,
                pp: pp,
                priority: priority,
                effectSummary: effectSummary,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MovesTable, MoveRow>(table),
                  $$MovesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({typeId = false, pokemonMoveLinksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pokemonMoveLinksRefs) db.pokemonMoveLinks,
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
                        if (typeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.typeId,
                            referencedTable: $$MovesTableReferences
                                ._typeIdTable(db),
                            referencedColumn: $$MovesTableReferences
                                ._typeIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pokemonMoveLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          MoveRow,
                          $MovesTable,
                          PokemonMoveLinkRow,
                          $PokemonMoveLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$MovesTableReferences
                              ._pokemonMoveLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MovesTableReferences(
                                db,
                                table,
                                p0,
                              ).pokemonMoveLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'move_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MovesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MovesTable,
      MoveRow,
      $$MovesTableFilterComposer,
      $$MovesTableOrderingComposer,
      $$MovesTableAnnotationComposer,
      $$MovesTableCreateCompanionBuilder,
      $$MovesTableUpdateCompanionBuilder,
      (MoveRow, $$MovesTableReferences),
      MoveRow,
      PrefetchHooks Function({bool typeId, bool pokemonMoveLinksRefs})
    >;
typedef $$MoveLearnMethodsTableCreateCompanionBuilder =
    MoveLearnMethodsCompanion Function({Value<int> id, required String name});
typedef $$MoveLearnMethodsTableUpdateCompanionBuilder =
    MoveLearnMethodsCompanion Function({Value<int> id, Value<String> name});

final class $$MoveLearnMethodsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MoveLearnMethodsTable,
          MoveLearnMethodRow
        > {
  $$MoveLearnMethodsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$PokemonMoveLinksTable, List<PokemonMoveLinkRow>>
  _pokemonMoveLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pokemonMoveLinks,
    aliasName: 'move_learn_methods__id__pokemon_move_links__learn_method_id',
  );

  $$PokemonMoveLinksTableProcessedTableManager get pokemonMoveLinksRefs {
    final manager = $$PokemonMoveLinksTableTableManager(
      $_db,
      $_db.pokemonMoveLinks,
    ).filter((f) => f.learnMethodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pokemonMoveLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MoveLearnMethodsTableFilterComposer
    extends Composer<_$AppDatabase, $MoveLearnMethodsTable> {
  $$MoveLearnMethodsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pokemonMoveLinksRefs(
    Expression<bool> Function($$PokemonMoveLinksTableFilterComposer f) f,
  ) {
    final $$PokemonMoveLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveLinks,
      getReferencedColumn: (t) => t.learnMethodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveLinksTableFilterComposer(
            $db: $db,
            $table: $db.pokemonMoveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MoveLearnMethodsTableOrderingComposer
    extends Composer<_$AppDatabase, $MoveLearnMethodsTable> {
  $$MoveLearnMethodsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MoveLearnMethodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoveLearnMethodsTable> {
  $$MoveLearnMethodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> pokemonMoveLinksRefs<T extends Object>(
    Expression<T> Function($$PokemonMoveLinksTableAnnotationComposer a) f,
  ) {
    final $$PokemonMoveLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pokemonMoveLinks,
      getReferencedColumn: (t) => t.learnMethodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonMoveLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonMoveLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MoveLearnMethodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoveLearnMethodsTable,
          MoveLearnMethodRow,
          $$MoveLearnMethodsTableFilterComposer,
          $$MoveLearnMethodsTableOrderingComposer,
          $$MoveLearnMethodsTableAnnotationComposer,
          $$MoveLearnMethodsTableCreateCompanionBuilder,
          $$MoveLearnMethodsTableUpdateCompanionBuilder,
          (MoveLearnMethodRow, $$MoveLearnMethodsTableReferences),
          MoveLearnMethodRow,
          PrefetchHooks Function({bool pokemonMoveLinksRefs})
        > {
  $$MoveLearnMethodsTableTableManager(
    _$AppDatabase db,
    $MoveLearnMethodsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoveLearnMethodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoveLearnMethodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoveLearnMethodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => MoveLearnMethodsCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => MoveLearnMethodsCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MoveLearnMethodsTable, MoveLearnMethodRow>(
                    table,
                  ),
                  $$MoveLearnMethodsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pokemonMoveLinksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pokemonMoveLinksRefs) db.pokemonMoveLinks,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pokemonMoveLinksRefs)
                    await $_getPrefetchedDataByColumns<
                      MoveLearnMethodRow,
                      $MoveLearnMethodsTable,
                      PokemonMoveLinkRow,
                      $PokemonMoveLinksTable
                    >(
                      currentTable: table,
                      referencedTable: $$MoveLearnMethodsTableReferences
                          ._pokemonMoveLinksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MoveLearnMethodsTableReferences(
                            db,
                            table,
                            p0,
                          ).pokemonMoveLinksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'learn_method_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MoveLearnMethodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoveLearnMethodsTable,
      MoveLearnMethodRow,
      $$MoveLearnMethodsTableFilterComposer,
      $$MoveLearnMethodsTableOrderingComposer,
      $$MoveLearnMethodsTableAnnotationComposer,
      $$MoveLearnMethodsTableCreateCompanionBuilder,
      $$MoveLearnMethodsTableUpdateCompanionBuilder,
      (MoveLearnMethodRow, $$MoveLearnMethodsTableReferences),
      MoveLearnMethodRow,
      PrefetchHooks Function({bool pokemonMoveLinksRefs})
    >;
typedef $$PokemonMoveLinksTableCreateCompanionBuilder =
    PokemonMoveLinksCompanion Function({
      required int pokemonId,
      required int moveId,
      required int versionGroupId,
      required int learnMethodId,
      required int levelLearned,
      Value<int?> sortOrder,
      Value<int> rowid,
    });
typedef $$PokemonMoveLinksTableUpdateCompanionBuilder =
    PokemonMoveLinksCompanion Function({
      Value<int> pokemonId,
      Value<int> moveId,
      Value<int> versionGroupId,
      Value<int> learnMethodId,
      Value<int> levelLearned,
      Value<int?> sortOrder,
      Value<int> rowid,
    });

final class $$PokemonMoveLinksTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PokemonMoveLinksTable,
          PokemonMoveLinkRow
        > {
  $$PokemonMoveLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonsTable _pokemonIdTable(_$AppDatabase db) =>
      db.pokemons.createAlias('pokemon_move_links__pokemon_id__pokemons__id');

  $$PokemonsTableProcessedTableManager get pokemonId {
    final $_column = $_itemColumn<int>('pokemon_id')!;

    final manager = $$PokemonsTableTableManager(
      $_db,
      $_db.pokemons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pokemonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MovesTable _moveIdTable(_$AppDatabase db) =>
      db.moves.createAlias('pokemon_move_links__move_id__moves__id');

  $$MovesTableProcessedTableManager get moveId {
    final $_column = $_itemColumn<int>('move_id')!;

    final manager = $$MovesTableTableManager(
      $_db,
      $_db.moves,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_moveIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VersionGroupsTable _versionGroupIdTable(_$AppDatabase db) => db
      .versionGroups
      .createAlias('pokemon_move_links__version_group_id__version_groups__id');

  $$VersionGroupsTableProcessedTableManager get versionGroupId {
    final $_column = $_itemColumn<int>('version_group_id')!;

    final manager = $$VersionGroupsTableTableManager(
      $_db,
      $_db.versionGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_versionGroupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MoveLearnMethodsTable _learnMethodIdTable(_$AppDatabase db) =>
      db.moveLearnMethods.createAlias(
        'pokemon_move_links__learn_method_id__move_learn_methods__id',
      );

  $$MoveLearnMethodsTableProcessedTableManager get learnMethodId {
    final $_column = $_itemColumn<int>('learn_method_id')!;

    final manager = $$MoveLearnMethodsTableTableManager(
      $_db,
      $_db.moveLearnMethods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_learnMethodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PokemonMoveLinksTableFilterComposer
    extends Composer<_$AppDatabase, $PokemonMoveLinksTable> {
  $$PokemonMoveLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get levelLearned => $composableBuilder(
    column: $table.levelLearned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonsTableFilterComposer get pokemonId {
    final $$PokemonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableFilterComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MovesTableFilterComposer get moveId {
    final $$MovesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moveId,
      referencedTable: $db.moves,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovesTableFilterComposer(
            $db: $db,
            $table: $db.moves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VersionGroupsTableFilterComposer get versionGroupId {
    final $$VersionGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.versionGroupId,
      referencedTable: $db.versionGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VersionGroupsTableFilterComposer(
            $db: $db,
            $table: $db.versionGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MoveLearnMethodsTableFilterComposer get learnMethodId {
    final $$MoveLearnMethodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnMethodId,
      referencedTable: $db.moveLearnMethods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoveLearnMethodsTableFilterComposer(
            $db: $db,
            $table: $db.moveLearnMethods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonMoveLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $PokemonMoveLinksTable> {
  $$PokemonMoveLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get levelLearned => $composableBuilder(
    column: $table.levelLearned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonsTableOrderingComposer get pokemonId {
    final $$PokemonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableOrderingComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MovesTableOrderingComposer get moveId {
    final $$MovesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moveId,
      referencedTable: $db.moves,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovesTableOrderingComposer(
            $db: $db,
            $table: $db.moves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VersionGroupsTableOrderingComposer get versionGroupId {
    final $$VersionGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.versionGroupId,
      referencedTable: $db.versionGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VersionGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.versionGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MoveLearnMethodsTableOrderingComposer get learnMethodId {
    final $$MoveLearnMethodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnMethodId,
      referencedTable: $db.moveLearnMethods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoveLearnMethodsTableOrderingComposer(
            $db: $db,
            $table: $db.moveLearnMethods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonMoveLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $PokemonMoveLinksTable> {
  $$PokemonMoveLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get levelLearned => $composableBuilder(
    column: $table.levelLearned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$PokemonsTableAnnotationComposer get pokemonId {
    final $$PokemonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pokemonId,
      referencedTable: $db.pokemons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonsTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MovesTableAnnotationComposer get moveId {
    final $$MovesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.moveId,
      referencedTable: $db.moves,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MovesTableAnnotationComposer(
            $db: $db,
            $table: $db.moves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VersionGroupsTableAnnotationComposer get versionGroupId {
    final $$VersionGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.versionGroupId,
      referencedTable: $db.versionGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VersionGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.versionGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MoveLearnMethodsTableAnnotationComposer get learnMethodId {
    final $$MoveLearnMethodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.learnMethodId,
      referencedTable: $db.moveLearnMethods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoveLearnMethodsTableAnnotationComposer(
            $db: $db,
            $table: $db.moveLearnMethods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PokemonMoveLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PokemonMoveLinksTable,
          PokemonMoveLinkRow,
          $$PokemonMoveLinksTableFilterComposer,
          $$PokemonMoveLinksTableOrderingComposer,
          $$PokemonMoveLinksTableAnnotationComposer,
          $$PokemonMoveLinksTableCreateCompanionBuilder,
          $$PokemonMoveLinksTableUpdateCompanionBuilder,
          (PokemonMoveLinkRow, $$PokemonMoveLinksTableReferences),
          PokemonMoveLinkRow,
          PrefetchHooks Function({
            bool pokemonId,
            bool moveId,
            bool versionGroupId,
            bool learnMethodId,
          })
        > {
  $$PokemonMoveLinksTableTableManager(
    _$AppDatabase db,
    $PokemonMoveLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PokemonMoveLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PokemonMoveLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PokemonMoveLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> pokemonId = const Value.absent(),
                Value<int> moveId = const Value.absent(),
                Value<int> versionGroupId = const Value.absent(),
                Value<int> learnMethodId = const Value.absent(),
                Value<int> levelLearned = const Value.absent(),
                Value<int?> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PokemonMoveLinksCompanion(
                pokemonId: pokemonId,
                moveId: moveId,
                versionGroupId: versionGroupId,
                learnMethodId: learnMethodId,
                levelLearned: levelLearned,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int pokemonId,
                required int moveId,
                required int versionGroupId,
                required int learnMethodId,
                required int levelLearned,
                Value<int?> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PokemonMoveLinksCompanion.insert(
                pokemonId: pokemonId,
                moveId: moveId,
                versionGroupId: versionGroupId,
                learnMethodId: learnMethodId,
                levelLearned: levelLearned,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PokemonMoveLinksTable, PokemonMoveLinkRow>(
                    table,
                  ),
                  $$PokemonMoveLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pokemonId = false,
                moveId = false,
                versionGroupId = false,
                learnMethodId = false,
              }) {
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
                        if (pokemonId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pokemonId,
                            referencedTable: $$PokemonMoveLinksTableReferences
                                ._pokemonIdTable(db),
                            referencedColumn: $$PokemonMoveLinksTableReferences
                                ._pokemonIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (moveId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.moveId,
                            referencedTable: $$PokemonMoveLinksTableReferences
                                ._moveIdTable(db),
                            referencedColumn: $$PokemonMoveLinksTableReferences
                                ._moveIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (versionGroupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.versionGroupId,
                            referencedTable: $$PokemonMoveLinksTableReferences
                                ._versionGroupIdTable(db),
                            referencedColumn: $$PokemonMoveLinksTableReferences
                                ._versionGroupIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (learnMethodId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.learnMethodId,
                            referencedTable: $$PokemonMoveLinksTableReferences
                                ._learnMethodIdTable(db),
                            referencedColumn: $$PokemonMoveLinksTableReferences
                                ._learnMethodIdTable(db)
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

typedef $$PokemonMoveLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PokemonMoveLinksTable,
      PokemonMoveLinkRow,
      $$PokemonMoveLinksTableFilterComposer,
      $$PokemonMoveLinksTableOrderingComposer,
      $$PokemonMoveLinksTableAnnotationComposer,
      $$PokemonMoveLinksTableCreateCompanionBuilder,
      $$PokemonMoveLinksTableUpdateCompanionBuilder,
      (PokemonMoveLinkRow, $$PokemonMoveLinksTableReferences),
      PokemonMoveLinkRow,
      PrefetchHooks Function({
        bool pokemonId,
        bool moveId,
        bool versionGroupId,
        bool learnMethodId,
      })
    >;
typedef $$TypeDamageRelationsTableCreateCompanionBuilder =
    TypeDamageRelationsCompanion Function({
      required int attackingTypeId,
      required int defendingTypeId,
      required int damageFactor,
      Value<int> rowid,
    });
typedef $$TypeDamageRelationsTableUpdateCompanionBuilder =
    TypeDamageRelationsCompanion Function({
      Value<int> attackingTypeId,
      Value<int> defendingTypeId,
      Value<int> damageFactor,
      Value<int> rowid,
    });

final class $$TypeDamageRelationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TypeDamageRelationsTable,
          TypeDamageRelationRow
        > {
  $$TypeDamageRelationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PokemonTypesTable _attackingTypeIdTable(_$AppDatabase db) =>
      db.pokemonTypes.createAlias(
        'type_damage_relations__attacking_type_id__pokemon_types__id',
      );

  $$PokemonTypesTableProcessedTableManager get attackingTypeId {
    final $_column = $_itemColumn<int>('attacking_type_id')!;

    final manager = $$PokemonTypesTableTableManager(
      $_db,
      $_db.pokemonTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_attackingTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PokemonTypesTable _defendingTypeIdTable(_$AppDatabase db) =>
      db.pokemonTypes.createAlias(
        'type_damage_relations__defending_type_id__pokemon_types__id',
      );

  $$PokemonTypesTableProcessedTableManager get defendingTypeId {
    final $_column = $_itemColumn<int>('defending_type_id')!;

    final manager = $$PokemonTypesTableTableManager(
      $_db,
      $_db.pokemonTypes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_defendingTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TypeDamageRelationsTableFilterComposer
    extends Composer<_$AppDatabase, $TypeDamageRelationsTable> {
  $$TypeDamageRelationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get damageFactor => $composableBuilder(
    column: $table.damageFactor,
    builder: (column) => ColumnFilters(column),
  );

  $$PokemonTypesTableFilterComposer get attackingTypeId {
    final $$PokemonTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attackingTypeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonTypesTableFilterComposer get defendingTypeId {
    final $$PokemonTypesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.defendingTypeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableFilterComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TypeDamageRelationsTableOrderingComposer
    extends Composer<_$AppDatabase, $TypeDamageRelationsTable> {
  $$TypeDamageRelationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get damageFactor => $composableBuilder(
    column: $table.damageFactor,
    builder: (column) => ColumnOrderings(column),
  );

  $$PokemonTypesTableOrderingComposer get attackingTypeId {
    final $$PokemonTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attackingTypeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonTypesTableOrderingComposer get defendingTypeId {
    final $$PokemonTypesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.defendingTypeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableOrderingComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TypeDamageRelationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TypeDamageRelationsTable> {
  $$TypeDamageRelationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get damageFactor => $composableBuilder(
    column: $table.damageFactor,
    builder: (column) => column,
  );

  $$PokemonTypesTableAnnotationComposer get attackingTypeId {
    final $$PokemonTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attackingTypeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PokemonTypesTableAnnotationComposer get defendingTypeId {
    final $$PokemonTypesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.defendingTypeId,
      referencedTable: $db.pokemonTypes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PokemonTypesTableAnnotationComposer(
            $db: $db,
            $table: $db.pokemonTypes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TypeDamageRelationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TypeDamageRelationsTable,
          TypeDamageRelationRow,
          $$TypeDamageRelationsTableFilterComposer,
          $$TypeDamageRelationsTableOrderingComposer,
          $$TypeDamageRelationsTableAnnotationComposer,
          $$TypeDamageRelationsTableCreateCompanionBuilder,
          $$TypeDamageRelationsTableUpdateCompanionBuilder,
          (TypeDamageRelationRow, $$TypeDamageRelationsTableReferences),
          TypeDamageRelationRow,
          PrefetchHooks Function({bool attackingTypeId, bool defendingTypeId})
        > {
  $$TypeDamageRelationsTableTableManager(
    _$AppDatabase db,
    $TypeDamageRelationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TypeDamageRelationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TypeDamageRelationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TypeDamageRelationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> attackingTypeId = const Value.absent(),
                Value<int> defendingTypeId = const Value.absent(),
                Value<int> damageFactor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TypeDamageRelationsCompanion(
                attackingTypeId: attackingTypeId,
                defendingTypeId: defendingTypeId,
                damageFactor: damageFactor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int attackingTypeId,
                required int defendingTypeId,
                required int damageFactor,
                Value<int> rowid = const Value.absent(),
              }) => TypeDamageRelationsCompanion.insert(
                attackingTypeId: attackingTypeId,
                defendingTypeId: defendingTypeId,
                damageFactor: damageFactor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TypeDamageRelationsTable, TypeDamageRelationRow>(
                    table,
                  ),
                  $$TypeDamageRelationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({attackingTypeId = false, defendingTypeId = false}) {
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
                        if (attackingTypeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.attackingTypeId,
                            referencedTable:
                                $$TypeDamageRelationsTableReferences
                                    ._attackingTypeIdTable(db),
                            referencedColumn:
                                $$TypeDamageRelationsTableReferences
                                    ._attackingTypeIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (defendingTypeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.defendingTypeId,
                            referencedTable:
                                $$TypeDamageRelationsTableReferences
                                    ._defendingTypeIdTable(db),
                            referencedColumn:
                                $$TypeDamageRelationsTableReferences
                                    ._defendingTypeIdTable(db)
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

typedef $$TypeDamageRelationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TypeDamageRelationsTable,
      TypeDamageRelationRow,
      $$TypeDamageRelationsTableFilterComposer,
      $$TypeDamageRelationsTableOrderingComposer,
      $$TypeDamageRelationsTableAnnotationComposer,
      $$TypeDamageRelationsTableCreateCompanionBuilder,
      $$TypeDamageRelationsTableUpdateCompanionBuilder,
      (TypeDamageRelationRow, $$TypeDamageRelationsTableReferences),
      TypeDamageRelationRow,
      PrefetchHooks Function({bool attackingTypeId, bool defendingTypeId})
    >;
typedef $$TriviaGamesTableCreateCompanionBuilder =
    TriviaGamesCompanion Function({
      Value<int> id,
      required DateTime playedAt,
      required int score,
      required int correctAnswers,
      required int totalQuestions,
      Value<int?> durationSeconds,
    });
typedef $$TriviaGamesTableUpdateCompanionBuilder =
    TriviaGamesCompanion Function({
      Value<int> id,
      Value<DateTime> playedAt,
      Value<int> score,
      Value<int> correctAnswers,
      Value<int> totalQuestions,
      Value<int?> durationSeconds,
    });

class $$TriviaGamesTableFilterComposer
    extends Composer<_$AppDatabase, $TriviaGamesTable> {
  $$TriviaGamesTableFilterComposer({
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

  ColumnFilters<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TriviaGamesTableOrderingComposer
    extends Composer<_$AppDatabase, $TriviaGamesTable> {
  $$TriviaGamesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TriviaGamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TriviaGamesTable> {
  $$TriviaGamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get playedAt =>
      $composableBuilder(column: $table.playedAt, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );
}

class $$TriviaGamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TriviaGamesTable,
          TriviaGameRow,
          $$TriviaGamesTableFilterComposer,
          $$TriviaGamesTableOrderingComposer,
          $$TriviaGamesTableAnnotationComposer,
          $$TriviaGamesTableCreateCompanionBuilder,
          $$TriviaGamesTableUpdateCompanionBuilder,
          (
            TriviaGameRow,
            BaseReferences<_$AppDatabase, $TriviaGamesTable, TriviaGameRow>,
          ),
          TriviaGameRow,
          PrefetchHooks Function()
        > {
  $$TriviaGamesTableTableManager(_$AppDatabase db, $TriviaGamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TriviaGamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TriviaGamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TriviaGamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> playedAt = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<int> correctAnswers = const Value.absent(),
                Value<int> totalQuestions = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
              }) => TriviaGamesCompanion(
                id: id,
                playedAt: playedAt,
                score: score,
                correctAnswers: correctAnswers,
                totalQuestions: totalQuestions,
                durationSeconds: durationSeconds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime playedAt,
                required int score,
                required int correctAnswers,
                required int totalQuestions,
                Value<int?> durationSeconds = const Value.absent(),
              }) => TriviaGamesCompanion.insert(
                id: id,
                playedAt: playedAt,
                score: score,
                correctAnswers: correctAnswers,
                totalQuestions: totalQuestions,
                durationSeconds: durationSeconds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TriviaGamesTable, TriviaGameRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TriviaGamesTable,
                    TriviaGameRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TriviaGamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TriviaGamesTable,
      TriviaGameRow,
      $$TriviaGamesTableFilterComposer,
      $$TriviaGamesTableOrderingComposer,
      $$TriviaGamesTableAnnotationComposer,
      $$TriviaGamesTableCreateCompanionBuilder,
      $$TriviaGamesTableUpdateCompanionBuilder,
      (
        TriviaGameRow,
        BaseReferences<_$AppDatabase, $TriviaGamesTable, TriviaGameRow>,
      ),
      TriviaGameRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PokemonsTableTableManager get pokemons =>
      $$PokemonsTableTableManager(_db, _db.pokemons);
  $$PokemonTypesTableTableManager get pokemonTypes =>
      $$PokemonTypesTableTableManager(_db, _db.pokemonTypes);
  $$PokemonTypeLinksTableTableManager get pokemonTypeLinks =>
      $$PokemonTypeLinksTableTableManager(_db, _db.pokemonTypeLinks);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$SyncRecordsTableTableManager get syncRecords =>
      $$SyncRecordsTableTableManager(_db, _db.syncRecords);
  $$PokemonDetailsTableTableManager get pokemonDetails =>
      $$PokemonDetailsTableTableManager(_db, _db.pokemonDetails);
  $$AbilitiesTableTableManager get abilities =>
      $$AbilitiesTableTableManager(_db, _db.abilities);
  $$PokemonAbilityLinksTableTableManager get pokemonAbilityLinks =>
      $$PokemonAbilityLinksTableTableManager(_db, _db.pokemonAbilityLinks);
  $$PokemonSpeciesTableTableManager get pokemonSpecies =>
      $$PokemonSpeciesTableTableManager(_db, _db.pokemonSpecies);
  $$EggGroupsTableTableManager get eggGroups =>
      $$EggGroupsTableTableManager(_db, _db.eggGroups);
  $$SpeciesEggGroupLinksTableTableManager get speciesEggGroupLinks =>
      $$SpeciesEggGroupLinksTableTableManager(_db, _db.speciesEggGroupLinks);
  $$PokemonEvolutionsTableTableManager get pokemonEvolutions =>
      $$PokemonEvolutionsTableTableManager(_db, _db.pokemonEvolutions);
  $$PokemonVarietiesTableTableManager get pokemonVarieties =>
      $$PokemonVarietiesTableTableManager(_db, _db.pokemonVarieties);
  $$PokemonFormsTableTableManager get pokemonForms =>
      $$PokemonFormsTableTableManager(_db, _db.pokemonForms);
  $$PokemonFormTypeLinksTableTableManager get pokemonFormTypeLinks =>
      $$PokemonFormTypeLinksTableTableManager(_db, _db.pokemonFormTypeLinks);
  $$VersionGroupsTableTableManager get versionGroups =>
      $$VersionGroupsTableTableManager(_db, _db.versionGroups);
  $$MovesTableTableManager get moves =>
      $$MovesTableTableManager(_db, _db.moves);
  $$MoveLearnMethodsTableTableManager get moveLearnMethods =>
      $$MoveLearnMethodsTableTableManager(_db, _db.moveLearnMethods);
  $$PokemonMoveLinksTableTableManager get pokemonMoveLinks =>
      $$PokemonMoveLinksTableTableManager(_db, _db.pokemonMoveLinks);
  $$TypeDamageRelationsTableTableManager get typeDamageRelations =>
      $$TypeDamageRelationsTableTableManager(_db, _db.typeDamageRelations);
  $$TriviaGamesTableTableManager get triviaGames =>
      $$TriviaGamesTableTableManager(_db, _db.triviaGames);
}
