import 'package:drift/drift.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_sort_order.dart';

class PokemonLocalDataSource {
  final AppDatabase db;

  PokemonLocalDataSource(this.db);

  // CONSULTAS BÁSICAS
  Stream<List<PokemonRow>> watchCatalog({int limit = 20, int offset = 0}) {
    final query = db.select(db.pokemons)
      ..orderBy([(p) => OrderingTerm(expression: p.nationalDexNumber)])
      ..limit(limit, offset: offset);

    return query.watch();
  }

  Stream<PokemonRow?> watchById(int id) {
    final query = db.select(db.pokemons)..where((p) => p.id.equals(id));

    return query.watchSingleOrNull();
  }

  Stream<List<PokemonType>> watchTypesForPokemon(int pokemonId) {
    final links = db.pokemonTypeLinks;
    final types = db.pokemonTypes;

    final query =
        db.select(links).join([
            innerJoin(types, types.id.equalsExp(links.typeId)),
          ])
          ..where(links.pokemonId.equals(pokemonId))
          ..orderBy([OrderingTerm(expression: links.slot)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        final typeRow = row.readTable(types);
        final linkRow = row.readTable(links);

        return PokemonType(
          id: typeRow.id,
          name: typeRow.name,
          slot: linkRow.slot,
        );
      }).toList();
    });
  }

  // CATÁLOGO OBSERVABLE
  Stream<List<Pokemon>> watchCatalogEntities({int limit = 20, int offset = 0}) {
    if (limit <= 0 || offset < 0) {
      throw ArgumentError('limit debe ser positivo y offset no negativo');
    }

    return db
        .customSelect(
          _catalogSql,
          variables: [Variable.withInt(limit), Variable.withInt(offset)],
          readsFrom: {db.pokemons, db.pokemonTypeLinks, db.pokemonTypes},
        )
        .watch()
        .map(_mapRowsToPokemon);
  }

  // BÚSQUEDA POR NOMBRE
  Stream<List<Pokemon>> watchSearchByName({
    required String name,
    int limit = 10000,
    int offset = 0,
  }) {
    return watchFilteredCatalog(name: name, limit: limit, offset: offset);
  }

  // BÚSQUEDA, FILTROS Y ORDENACIÓN
  Stream<List<Pokemon>> watchFilteredCatalog({
    required String name,
    String? type,
    int? generation,
    PokemonSortOrder sort = PokemonSortOrder.numberAsc,
    int limit = 10000,
    int offset = 0,
  }) {
    if (limit <= 0 || offset < 0) {
      throw ArgumentError('limit debe ser positivo y offset no negativo');
    }

    final conditions = <String>[];
    final variables = <Variable>[];

    // Búsqueda por nombre, sin distinguir mayúsculas.
    final normalizedName = name.trim();

    if (normalizedName.isNotEmpty) {
      conditions.add('instr(lower(p.name), lower(?)) > 0');

      variables.add(Variable.withString(normalizedName));
    }

    // Filtro por tipo.
    if (type != null && type.isNotEmpty) {
      conditions.add('''
        EXISTS (
          SELECT 1
          FROM pokemon_type_links AS l2
          INNER JOIN pokemon_types AS t2
            ON t2.id = l2.type_id
          WHERE l2.pokemon_id = p.id
            AND lower(t2.name) = lower(?)
        )
      ''');

      variables.add(Variable.withString(type));
    }

    // Filtro por generación.
    if (generation != null) {
      final range = _generationRange(generation);

      conditions.add('p.national_dex_number BETWEEN ? AND ?');

      variables.add(Variable.withInt(range.$1));

      variables.add(Variable.withInt(range.$2));
    }

    final whereClause = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';

    // El ORDER BY se selecciona de un enum conocido.
    // No se introducen nombres de columnas desde el usuario.
    late final String innerOrder;
    late final String outerOrder;

    switch (sort) {
      case PokemonSortOrder.numberAsc:
        innerOrder = '''
          p.national_dex_number ASC,
          p.id ASC
        ''';

        outerOrder = '''
          p.national_dex_number ASC,
          p.id ASC
        ''';

      case PokemonSortOrder.numberDesc:
        innerOrder = '''
          p.national_dex_number DESC,
          p.id DESC
        ''';

        outerOrder = '''
          p.national_dex_number DESC,
          p.id DESC
        ''';

      case PokemonSortOrder.nameAsc:
        innerOrder = '''
          p.name COLLATE NOCASE ASC,
          p.id ASC
        ''';

        outerOrder = '''
          p.name COLLATE NOCASE ASC,
          p.id ASC
        ''';

      case PokemonSortOrder.nameDesc:
        innerOrder = '''
          p.name COLLATE NOCASE DESC,
          p.id ASC
        ''';

        outerOrder = '''
          p.name COLLATE NOCASE DESC,
          p.id ASC
        ''';

      case PokemonSortOrder.totalDesc:
        innerOrder = '''
          (total_stats IS NULL) ASC,
          total_stats DESC,
          p.id ASC
        ''';

        outerOrder = '''
          (p.total_stats IS NULL) ASC,
          p.total_stats DESC,
          p.id ASC
        ''';

      case PokemonSortOrder.totalAsc:
        innerOrder = '''
          (total_stats IS NULL) ASC,
          total_stats ASC,
          p.id ASC
        ''';

        outerOrder = '''
          (p.total_stats IS NULL) ASC,
          p.total_stats ASC,
          p.id ASC
        ''';
    }

    // Primero filtramos y ordenamos los Pokémon.
    // Luego añadimos sus tipos para construir las entidades.
    final sql =
        '''
      SELECT
        p.id,
        p.national_dex_number,
        p.name,
        p.artwork_url,
        p.sprite_url,
        p.updated_at,
        t.id AS type_id,
        t.name AS type_name,
        l.slot AS type_slot

      FROM (
        SELECT
          p.*,
          (
            d.hp +
            d.attack +
            d.defense +
            d.special_attack +
            d.special_defense +
            d.speed
          ) AS total_stats

        FROM pokemons AS p

        LEFT JOIN pokemon_details AS d
          ON d.pokemon_id = p.id

        $whereClause

        ORDER BY $innerOrder
        LIMIT ? OFFSET ?
      ) AS p

      LEFT JOIN pokemon_type_links AS l
        ON l.pokemon_id = p.id

      LEFT JOIN pokemon_types AS t
        ON t.id = l.type_id

      ORDER BY $outerOrder, l.slot ASC
    ''';

    variables.add(Variable.withInt(limit));

    variables.add(Variable.withInt(offset));

    return db
        .customSelect(
          sql,
          variables: variables,
          readsFrom: {
            db.pokemons,
            db.pokemonDetails,
            db.pokemonTypeLinks,
            db.pokemonTypes,
          },
        )
        .watch()
        .map(_mapRowsToPokemon);
  }

  // RANGOS DE GENERACIONES
  (int, int) _generationRange(int generation) {
    return switch (generation) {
      1 => (1, 151),
      2 => (152, 251),
      3 => (252, 386),
      4 => (387, 493),
      5 => (494, 649),
      6 => (650, 721),
      7 => (722, 809),
      8 => (810, 905),
      9 => (906, 1025),
      _ => throw ArgumentError.value(
        generation,
        'generation',
        'Generación no admitida',
      ),
    };
  }

  // CONSULTA INDIVIDUAL
  Stream<Pokemon?> watchPokemonEntityById(int id) {
    return db
        .customSelect(
          _singlePokemonSql,
          variables: [Variable.withInt(id)],
          readsFrom: {db.pokemons, db.pokemonTypeLinks, db.pokemonTypes},
        )
        .watch()
        .map((rows) {
          final results = _mapRowsToPokemon(rows);

          return results.isEmpty ? null : results.first;
        });
  }

  // CONSULTAS SQL BASE
  static const _catalogSql = '''
    SELECT
      p.id,
      p.national_dex_number,
      p.name,
      p.artwork_url,
      p.sprite_url,
      p.updated_at,
      t.id AS type_id,
      t.name AS type_name,
      l.slot AS type_slot

    FROM (
      SELECT *
      FROM pokemons
      ORDER BY national_dex_number, id
      LIMIT ? OFFSET ?
    ) AS p

    LEFT JOIN pokemon_type_links AS l
      ON l.pokemon_id = p.id

    LEFT JOIN pokemon_types AS t
      ON t.id = l.type_id

    ORDER BY p.national_dex_number, p.id, l.slot
  ''';

  static const _singlePokemonSql = '''
    SELECT
      p.id,
      p.national_dex_number,
      p.name,
      p.artwork_url,
      p.sprite_url,
      p.updated_at,
      t.id AS type_id,
      t.name AS type_name,
      l.slot AS type_slot

    FROM pokemons AS p

    LEFT JOIN pokemon_type_links AS l
      ON l.pokemon_id = p.id

    LEFT JOIN pokemon_types AS t
      ON t.id = l.type_id

    WHERE p.id = ?

    ORDER BY l.slot
  ''';

  // --------------------------------------------------
  // CONVERTIR FILAS DE SQLITE EN POKÉMON
  // --------------------------------------------------

  List<Pokemon> _mapRowsToPokemon(List<QueryRow> rows) {
    final groupedTypes = <int, List<PokemonType>>{};
    final baseRows = <int, QueryRow>{};

    for (final row in rows) {
      final id = row.read<int>('id');

      baseRows[id] = row;

      final typeId = row.readNullable<int>('type_id');
      final typeName = row.readNullable<String>('type_name');
      final slot = row.readNullable<int>('type_slot');

      if (typeId != null && typeName != null && slot != null) {
        groupedTypes
            .putIfAbsent(id, () => [])
            .add(PokemonType(id: typeId, name: typeName, slot: slot));
      }
    }

    return baseRows.entries.map((entry) {
      final row = entry.value;
      final localRow = db.pokemons.map(row.data);

      return Pokemon(
        id: entry.key,
        nationalDexNumber: localRow.nationalDexNumber,
        name: localRow.name,
        artworkUrl: localRow.artworkUrl,
        spriteUrl: localRow.spriteUrl,
        updatedAt: localRow.updatedAt,
        types: groupedTypes[entry.key] ?? [],
      );
    }).toList();
  }

  // GUARDAR O ACTUALIZAR POKÉMON
  Future<void> upsertPokemons(List<Pokemon> pokemons) async {
    await db.transaction(() async {
      for (final pokemon in pokemons) {
        await db
            .into(db.pokemons)
            .insertOnConflictUpdate(
              PokemonsCompanion.insert(
                id: Value(pokemon.id),
                nationalDexNumber: pokemon.nationalDexNumber,
                name: pokemon.name,
                artworkUrl: Value(pokemon.artworkUrl),
                spriteUrl: Value(pokemon.spriteUrl),
                updatedAt: Value(pokemon.updatedAt),
              ),
            );

        // Actualizamos las relaciones de tipos.
        await (db.delete(
          db.pokemonTypeLinks,
        )..where((link) => link.pokemonId.equals(pokemon.id))).go();

        for (final type in pokemon.types) {
          await db
              .into(db.pokemonTypes)
              .insertOnConflictUpdate(
                PokemonTypesCompanion.insert(
                  id: Value(type.id),
                  name: type.name,
                ),
              );

          await db
              .into(db.pokemonTypeLinks)
              .insert(
                PokemonTypeLinksCompanion.insert(
                  pokemonId: pokemon.id,
                  typeId: type.id,
                  slot: type.slot,
                ),
              );
        }
      }
    });
  }
}
