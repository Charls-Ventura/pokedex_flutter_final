import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata_local_data_source.dart';
import 'package:pokedex_flutter/features/favorites/data/local/favorite_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';

Pokemon _pikachu({String name = 'pikachu'}) {
  return Pokemon(
    id: 25,
    nationalDexNumber: 25,
    name: name,
    types: [const PokemonType(id: 13, name: 'electric', slot: 1)],
  );
}

Future<int> _readSchemaVersion(AppDatabase db) async {
  final result = await db.customSelect('PRAGMA user_version').getSingle();

  return result.read<int>('user_version');
}

Future<Set<String>> _readTableNames(AppDatabase db) async {
  final rows = await db.customSelect('''
    SELECT name
    FROM sqlite_master
    WHERE type = 'table'
    ''').get();

  return rows.map((row) => row.read<String>('name')).toSet();
}

Future<void> _insertDetails(AppDatabase db) async {
  await db.transaction(() async {
    await db.customStatement(
      '''
      INSERT INTO pokemon_details (
        pokemon_id,
        height,
        weight,
        hp,
        attack,
        defense,
        special_attack,
        special_defense,
        speed,
        shiny_sprite_url,
        updated_at
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        25,
        4,
        60,
        35,
        55,
        40,
        50,
        50,
        90,
        'https://example.com/shiny/25.png',
        DateTime.utc(2026, 12, 4).millisecondsSinceEpoch ~/ 1000,
      ],
    );

    await db.customStatement(
      '''
      INSERT INTO abilities (
        id,
        name,
        effect_summary
      )
      VALUES (?, ?, ?)
      ''',
      [9, 'static', 'Puede paralizar al atacante por contacto.'],
    );

    await db.customStatement(
      '''
      INSERT INTO abilities (
        id,
        name,
        effect_summary
      )
      VALUES (?, ?, ?)
      ''',
      [31, 'lightning-rod', 'Atrae movimientos de tipo eléctrico.'],
    );

    await db.customStatement(
      '''
      INSERT INTO pokemon_ability_links (
        pokemon_id,
        ability_id,
        slot,
        is_hidden
      )
      VALUES (?, ?, ?, ?)
      ''',
      [25, 9, 1, 0],
    );

    await db.customStatement(
      '''
      INSERT INTO pokemon_ability_links (
        pokemon_id,
        ability_id,
        slot,
        is_hidden
      )
      VALUES (?, ?, ?, ?)
      ''',
      [25, 31, 3, 1],
    );
  });
}

void main() {
  group('Migracion de SQLite v1 a v2', () {
    test('Una instalacion nueva crea las ocho tablas', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(db.close);

      expect(db.schemaVersion, 2);

      expect(await _readSchemaVersion(db), 2);

      final tables = await _readTableNames(db);

      expect(
        tables,
        containsAll([
          'pokemons',
          'pokemon_types',
          'pokemon_type_links',
          'favorites',
          'sync_records',
          'pokemon_details',
          'abilities',
          'pokemon_ability_links',
        ]),
      );

      expect(await db.select(db.pokemonDetails).get(), isEmpty);

      expect(await db.select(db.abilities).get(), isEmpty);

      expect(await db.select(db.pokemonAbilityLinks).get(), isEmpty);
    });

    test(
      'La migracion conserva catalogo, favoritos y sincronizacion',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'pokedex_migration_v1_',
        );

        final file = File(
          '${directory.path}'
          '${Platform.pathSeparator}'
          'pokedex.sqlite',
        );

        final originalDate = DateTime.utc(2026, 12, 3, 9, 30);

        final timestamp = originalDate.millisecondsSinceEpoch ~/ 1000;

        final db = AppDatabase.forTesting(
          NativeDatabase(
            file,
            setup: (raw) {
              // Reproduce el esquema anterior a la fase 4.
              raw.execute('''
                CREATE TABLE pokemons (
                  id INTEGER NOT NULL PRIMARY KEY,
                  national_dex_number INTEGER NOT NULL,
                  name TEXT NOT NULL,
                  artwork_url TEXT,
                  sprite_url TEXT,
                  updated_at INTEGER
                );

                CREATE TABLE pokemon_types (
                  id INTEGER NOT NULL PRIMARY KEY,
                  name TEXT NOT NULL
                );

                CREATE TABLE pokemon_type_links (
                  pokemon_id INTEGER NOT NULL
                    REFERENCES pokemons(id),
                  type_id INTEGER NOT NULL
                    REFERENCES pokemon_types(id),
                  slot INTEGER NOT NULL,
                  PRIMARY KEY (pokemon_id, type_id)
                );

                CREATE TABLE favorites (
                  pokemon_id INTEGER NOT NULL PRIMARY KEY
                    REFERENCES pokemons(id),
                  created_at INTEGER NOT NULL
                );

                CREATE TABLE sync_records (
                  resource_key TEXT NOT NULL PRIMARY KEY,
                  last_success_at INTEGER,
                  status TEXT NOT NULL,
                  pagination_marker TEXT
                );

                CREATE INDEX idx_pokemon_name
                ON pokemons (name);

                CREATE INDEX idx_pokemon_number
                ON pokemons (national_dex_number);
              ''');

              raw.execute(
                '''
                INSERT INTO pokemons (
                  id,
                  national_dex_number,
                  name,
                  updated_at
                )
                VALUES (25, 25, 'pikachu', ?)
                ''',
                [timestamp],
              );

              raw.execute('''
                INSERT INTO pokemon_types (
                  id,
                  name
                )
                VALUES (13, 'electric')
                ''');

              raw.execute('''
                INSERT INTO pokemon_type_links (
                  pokemon_id,
                  type_id,
                  slot
                )
                VALUES (25, 13, 1)
                ''');

              raw.execute(
                '''
                INSERT INTO favorites (
                  pokemon_id,
                  created_at
                )
                VALUES (25, ?)
                ''',
                [timestamp],
              );

              raw.execute(
                '''
                INSERT INTO sync_records (
                  resource_key,
                  last_success_at,
                  status,
                  pagination_marker
                )
                VALUES ('catalog', ?, 'completed', '20')
                ''',
                [timestamp],
              );

              raw.execute('PRAGMA user_version = 1');
            },
          ),
        );

        try {
          // Drift ejecuta automáticamente la migración.
          expect(await _readSchemaVersion(db), 2);

          final local = PokemonLocalDataSource(db);

          final favorites = FavoriteLocalDataSource(db);

          final metadata = SyncMetadataLocalDataSource(db);

          final pokemon = await local.watchPokemonEntityById(25).first;

          expect(pokemon?.id, 25);
          expect(pokemon?.name, 'pikachu');

          expect(pokemon?.types.single.name, 'electric');

          final saved = await favorites.watchFavorites().first;

          expect(saved.length, 1);
          expect(saved.single.pokemonId, 25);

          expect(saved.single.createdAt.toUtc(), originalDate);

          final progress = await metadata.watchMetadata('catalog').first;

          expect(progress?.status, SyncStatus.completed);

          expect(progress?.paginationMarker, '20');

          expect(progress?.lastSuccessAt?.toUtc(), originalDate);

          final tables = await _readTableNames(db);

          expect(
            tables,
            containsAll([
              'pokemon_details',
              'abilities',
              'pokemon_ability_links',
            ]),
          );

          final invalidReferences = await db
              .customSelect('PRAGMA foreign_key_check')
              .get();

          expect(invalidReferences, isEmpty);

          await _insertDetails(db);
        } finally {
          await db.close();
        }

        final reopened = AppDatabase.forTesting(NativeDatabase(file));

        try {
          expect(await _readSchemaVersion(reopened), 2);

          final details = await reopened
              .select(reopened.pokemonDetails)
              .getSingle();

          expect(details.pokemonId, 25);
          expect(details.hp, 35);
          expect(details.speed, 90);

          final saved = await FavoriteLocalDataSource(reopened)
              .watchFavorites()
              .first;

          expect(saved.single.pokemonId, 25);
        } finally {
          await reopened.close();

          await directory.delete(recursive: true);
        }
      },
    );

    test('Actualizar el catalogo conserva detalles y habilidades', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(db.close);

      final local = PokemonLocalDataSource(db);

      final favorites = FavoriteLocalDataSource(db);

      await local.upsertPokemons([_pikachu()]);

      await favorites.addFavorite(25);

      await _insertDetails(db);

      // Simula una actualización normal del catálogo.
      await local.upsertPokemons([_pikachu(name: 'pikachu-updated')]);

      final pokemon = await local.watchPokemonEntityById(25).first;

      expect(pokemon?.name, 'pikachu-updated');

      final details = await db.select(db.pokemonDetails).getSingle();

      expect(details.pokemonId, 25);
      expect(details.height, 4);
      expect(details.weight, 60);

      final total =
          details.hp +
          details.attack +
          details.defense +
          details.specialAttack +
          details.specialDefense +
          details.speed;

      expect(total, 320);

      final abilities = await db.select(db.abilities).get();

      expect(abilities.length, 2);

      final links = await db.select(db.pokemonAbilityLinks).get();

      expect(links.length, 2);

      expect(links.where((link) => link.isHidden).single.abilityId, 31);

      final saved = await favorites.watchFavorites().first;

      expect(saved.single.pokemonId, 25);
    });
  });
}
