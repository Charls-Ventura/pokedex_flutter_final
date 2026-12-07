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

final _originalDate = DateTime.utc(2026, 12, 3, 9, 30);

final _timestamp = _originalDate.millisecondsSinceEpoch ~/ 1000;

const _expectedTables = {
  'pokemons',
  'pokemon_types',
  'pokemon_type_links',
  'favorites',
  'sync_records',
  'pokemon_details',
  'abilities',
  'pokemon_ability_links',
  'pokemon_species',
  'egg_groups',
  'species_egg_group_links',
  'pokemon_evolutions',
  'pokemon_varieties',
  'pokemon_forms',
  'pokemon_form_type_links',
  'version_groups',
  'moves',
  'move_learn_methods',
  'pokemon_move_links',
  'type_damage_relations',
  'trivia_games',
};

const _expectedIndexes = {
  'idx_pokemon_name',
  'idx_pokemon_number',
  'idx_ability_name',
  'idx_species_evolution_chain',
  'idx_evolution_from_species',
  'idx_evolution_to_species',
  'idx_variety_species',
  'idx_form_pokemon',
  'idx_move_name',
  'idx_pokemon_moves_filter',
  'idx_damage_defending_type',
  'idx_trivia_games_score',
  'idx_trivia_games_played_at',
};

Pokemon _pikachu({String name = 'pikachu'}) {
  return Pokemon(
    id: 25,
    nationalDexNumber: 25,
    name: name,
    types: [const PokemonType(id: 13, name: 'electric', slot: 1)],
  );
}

Future<int> _readSchemaVersion(AppDatabase db) async {
  final row = await db.customSelect('PRAGMA user_version').getSingle();

  return row.read<int>('user_version');
}

Future<Set<String>> _readObjects(AppDatabase db, String type) async {
  final rows = await db.customSelect('''
    SELECT name
    FROM sqlite_master
    WHERE type = '$type'
    ''').get();

  return rows.map((row) => row.read<String>('name')).toSet();
}

Future<void> _verifySchema(AppDatabase db) async {
  expect(db.schemaVersion, 6);

  expect(await _readSchemaVersion(db), 6);

  expect(await _readObjects(db, 'table'), containsAll(_expectedTables));

  expect(await _readObjects(db, 'index'), containsAll(_expectedIndexes));

  final speciesColumns = await db
      .customSelect('PRAGMA table_info(pokemon_species)')
      .get();

  final columnNames = speciesColumns
      .map((row) => row.read<String>('name'))
      .toSet();

  expect(columnNames, containsAll({'gender_rate', 'hatch_counter'}));

  expect(await db.select(db.triviaGames).get(), isEmpty);

  final foreignKeys = await db.customSelect('PRAGMA foreign_keys').getSingle();

  expect(foreignKeys.read<int>('foreign_keys'), 1);

  expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
}

// Reproduce el esquema utilizado antes de la fase 4.
const _schemaV1 = '''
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
''';

// Reproduce las tablas incorporadas durante la fase 4.1.
const _schemaV2 = '''
CREATE TABLE pokemon_details (
  pokemon_id INTEGER NOT NULL PRIMARY KEY
    REFERENCES pokemons(id),
  height INTEGER NOT NULL,
  weight INTEGER NOT NULL,
  hp INTEGER NOT NULL,
  attack INTEGER NOT NULL,
  defense INTEGER NOT NULL,
  special_attack INTEGER NOT NULL,
  special_defense INTEGER NOT NULL,
  speed INTEGER NOT NULL,
  shiny_sprite_url TEXT,
  shiny_artwork_url TEXT,
  updated_at INTEGER NOT NULL
);

CREATE TABLE abilities (
  id INTEGER NOT NULL PRIMARY KEY,
  name TEXT NOT NULL,
  effect_summary TEXT
);

CREATE INDEX idx_ability_name
ON abilities (name);

CREATE TABLE pokemon_ability_links (
  pokemon_id INTEGER NOT NULL
    REFERENCES pokemons(id),
  ability_id INTEGER NOT NULL
    REFERENCES abilities(id),
  slot INTEGER NOT NULL,
  is_hidden INTEGER NOT NULL
    CHECK (is_hidden IN (0, 1)),
  PRIMARY KEY (pokemon_id, ability_id),
  UNIQUE (pokemon_id, slot)
);
''';

String get _seedV1 =>
    '''
INSERT INTO pokemons (
  id,
  national_dex_number,
  name,
  updated_at
)
VALUES (25, 25, 'pikachu', $_timestamp);

INSERT INTO pokemon_types (
  id,
  name
)
VALUES (13, 'electric');

INSERT INTO pokemon_type_links (
  pokemon_id,
  type_id,
  slot
)
VALUES (25, 13, 1);

INSERT INTO favorites (
  pokemon_id,
  created_at
)
VALUES (25, $_timestamp);

INSERT INTO sync_records (
  resource_key,
  last_success_at,
  status,
  pagination_marker
)
VALUES (
  'catalog',
  $_timestamp,
  'completed',
  '20'
);
''';

const _seedDetails = '''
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
''';

Future<void> _insertDetails(AppDatabase db) async {
  await db.transaction(() async {
    await db.customStatement(_seedDetails, [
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
      _timestamp,
    ]);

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
      [31, 'lightning-rod', 'Atrae movimientos de tipo electrico.'],
    );

    await db.customStatement('''
      INSERT INTO pokemon_ability_links (
        pokemon_id,
        ability_id,
        slot,
        is_hidden
      )
      VALUES (25, 9, 1, 0)
      ''');

    await db.customStatement('''
      INSERT INTO pokemon_ability_links (
        pokemon_id,
        ability_id,
        slot,
        is_hidden
      )
      VALUES (25, 31, 3, 1)
      ''');
  });
}

AppDatabase _openLegacy(File file, int version) {
  return AppDatabase.forTesting(
    NativeDatabase(
      file,
      setup: (raw) {
        raw.execute(_schemaV1);

        raw.execute(_seedV1);

        if (version == 2) {
          raw.execute(_schemaV2);

          raw.execute(_seedDetails, [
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
            _timestamp,
          ]);

          raw.execute('''
            INSERT INTO abilities (
              id,
              name,
              effect_summary
            )
            VALUES
              (9, 'static', 'Paraliza por contacto'),
              (31, 'lightning-rod', 'Atrae electricidad');

            INSERT INTO pokemon_ability_links (
              pokemon_id,
              ability_id,
              slot,
              is_hidden
            )
            VALUES
              (25, 9, 1, 0),
              (25, 31, 3, 1);
          ''');
        }

        raw.execute('PRAGMA user_version = $version');
      },
    ),
  );
}

Future<void> _verifyLegacyData(AppDatabase db) async {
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

  expect(saved.single.createdAt.toUtc(), _originalDate);

  final progress = await metadata.watchMetadata('catalog').first;

  expect(progress?.status, SyncStatus.completed);

  expect(progress?.paginationMarker, '20');

  expect(progress?.lastSuccessAt?.toUtc(), _originalDate);
}

Future<void> _verifyDetails(AppDatabase db) async {
  final details = await db.select(db.pokemonDetails).getSingle();

  expect(details.pokemonId, 25);
  expect(details.height, 4);
  expect(details.weight, 60);
  expect(details.hp, 35);
  expect(details.speed, 90);

  final total =
      details.hp +
      details.attack +
      details.defense +
      details.specialAttack +
      details.specialDefense +
      details.speed;

  expect(total, 320);

  expect(details.shinySpriteUrl, 'https://example.com/shiny/25.png');

  final abilities = await db.select(db.abilities).get();

  expect(abilities.length, 2);

  final links = await db.select(db.pokemonAbilityLinks).get();

  expect(links.length, 2);

  expect(links.where((link) => link.isHidden).single.abilityId, 31);
}

void main() {
  group('Migraciones de SQLite', () {
    test('Una instalacion nueva crea todas las tablas e indices', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(db.close);

      await _verifySchema(db);

      expect(await db.select(db.pokemonDetails).get(), isEmpty);

      expect(await db.select(db.abilities).get(), isEmpty);

      expect(await db.select(db.pokemonAbilityLinks).get(), isEmpty);

      expect(await db.select(db.pokemonSpecies).get(), isEmpty);

      expect(await db.select(db.pokemonEvolutions).get(), isEmpty);
    });

    test('Migra directamente desde v1 sin perder informacion', () async {
      final directory = await Directory.systemTemp.createTemp(
        'pokedex_migration_v1_',
      );

      final file = File(
        '${directory.path}'
        '${Platform.pathSeparator}'
        'pokedex.sqlite',
      );

      addTearDown(() async {
        await directory.delete(recursive: true);
      });

      final db = _openLegacy(file, 1);

      try {
        await _verifySchema(db);

        await _verifyLegacyData(db);

        expect(await db.select(db.pokemonDetails).get(), isEmpty);

        await _insertDetails(db);

        await _verifyDetails(db);
      } finally {
        await db.close();
      }

      final reopened = AppDatabase.forTesting(NativeDatabase(file));

      try {
        await _verifySchema(reopened);

        await _verifyLegacyData(reopened);

        await _verifyDetails(reopened);
      } finally {
        await reopened.close();
      }
    });

    test('Migra desde v2 conservando estadisticas y habilidades', () async {
      final directory = await Directory.systemTemp.createTemp(
        'pokedex_migration_v2_',
      );

      final file = File(
        '${directory.path}'
        '${Platform.pathSeparator}'
        'pokedex.sqlite',
      );

      addTearDown(() async {
        await directory.delete(recursive: true);
      });

      final db = _openLegacy(file, 2);

      try {
        await _verifySchema(db);

        await _verifyLegacyData(db);

        await _verifyDetails(db);
      } finally {
        await db.close();
      }

      final reopened = AppDatabase.forTesting(NativeDatabase(file));

      try {
        await _verifySchema(reopened);

        await _verifyLegacyData(reopened);

        await _verifyDetails(reopened);
      } finally {
        await reopened.close();
      }
    });

    test('Migra desde v4 conservando datos y crea Trivia', () async {
      final directory = await Directory.systemTemp.createTemp(
        'pokedex_migration_v4_',
      );

      final file = File(
        '${directory.path}'
        '${Platform.pathSeparator}'
        'pokedex.sqlite',
      );

      addTearDown(() async {
        await directory.delete(recursive: true);
      });

      // Preparamos un archivo temporal con los datos
      // que debe conservar una instalacion anterior.
      final previous = AppDatabase.forTesting(NativeDatabase(file));

      try {
        await previous.customStatement('''
          INSERT INTO pokemons (
            id,
            national_dex_number,
            name
          )
          VALUES (25, 25, 'pikachu')
        ''');

        await previous.customStatement(
          '''
          INSERT INTO favorites (
            pokemon_id,
            created_at
          )
          VALUES (25, ?)
        ''',
          [_timestamp],
        );

        await previous.customStatement(
          '''
          INSERT INTO sync_records (
            resource_key,
            last_success_at,
            status,
            pagination_marker
          )
          VALUES ('catalog', ?, 'completed', '20')
        ''',
          [_timestamp],
        );

        // Reconstruimos el estado del esquema v4:
        // Trivia aun no existia en esa version.
        await previous.customStatement('DROP TABLE trivia_games');

        await previous.customStatement('PRAGMA user_version = 4');
      } finally {
        await previous.close();
      }

      // Abrir con AppDatabase debe ejecutar
      // automaticamente la migracion 4 -> 5.
      final migrated = AppDatabase.forTesting(NativeDatabase(file));

      try {
        await _verifySchema(migrated);

        final pokemon = await migrated.select(migrated.pokemons).getSingle();

        expect(pokemon.id, 25);
        expect(pokemon.name, 'pikachu');

        final favorite = await migrated.select(migrated.favorites).getSingle();

        expect(favorite.pokemonId, 25);
        expect(favorite.createdAt.toUtc(), _originalDate);

        final metadata = await migrated
            .select(migrated.syncRecords)
            .getSingle();

        expect(metadata.resourceKey, 'catalog');
        expect(metadata.status, 'completed');
        expect(metadata.paginationMarker, '20');

        final games = await migrated.select(migrated.triviaGames).get();

        expect(games, isEmpty);

        // Comprobar que la nueva tabla permite
        // registrar una partida terminada.
        await migrated.customStatement(
          '''
          INSERT INTO trivia_games (
            played_at,
            score,
            correct_answers,
            total_questions,
            duration_seconds
          )
          VALUES (?, 700, 7, 10, 120)
        ''',
          [_timestamp],
        );

        final savedGame = await migrated
            .select(migrated.triviaGames)
            .getSingle();

        expect(savedGame.score, 700);
        expect(savedGame.correctAnswers, 7);
        expect(savedGame.totalQuestions, 10);
        expect(savedGame.durationSeconds, 120);

        expect(
          await migrated.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      } finally {
        await migrated.close();
      }
    });

    test('Actualizar el catalogo conserva detalles y favoritos', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(db.close);

      final local = PokemonLocalDataSource(db);

      final favorites = FavoriteLocalDataSource(db);

      await local.upsertPokemons([_pikachu()]);

      await favorites.addFavorite(25);

      await _insertDetails(db);

      final originalFavorite = (await favorites.watchFavorites().first).single;

      await local.upsertPokemons([_pikachu(name: 'pikachu-updated')]);

      final pokemon = await local.watchPokemonEntityById(25).first;

      expect(pokemon?.name, 'pikachu-updated');

      await _verifyDetails(db);

      final saved = await favorites.watchFavorites().first;

      expect(saved.length, 1);
      expect(saved.single.pokemonId, 25);

      expect(saved.single.createdAt, originalFavorite.createdAt);
    });

    test('Conserva evoluciones ramificadas y grupos huevo', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(db.close);

      for (final entry in {
        133: 'eevee',
        134: 'vaporeon',
        135: 'jolteon',
        136: 'flareon',
      }.entries) {
        await db.customStatement(
          '''
            INSERT INTO pokemon_species (
              id,
              name,
              generation_id,
              evolution_chain_id,
              is_legendary,
              is_mythical,
              is_baby,
              updated_at
            )
            VALUES (?, ?, 1, 67, 0, 0, 0, ?)
            ''',
          [entry.key, entry.value, _timestamp],
        );
      }

      await db.customStatement('''
          INSERT INTO egg_groups (id, name)
          VALUES (5, 'ground')
          ''');

      await db.customStatement('''
          INSERT INTO species_egg_group_links (
            species_id,
            egg_group_id
          )
          VALUES (133, 5)
          ''');

      // Identificadores sinteticos para la prueba local.
      for (final entry in {
        134: 'water-stone',
        135: 'thunder-stone',
        136: 'fire-stone',
      }.entries) {
        await db.customStatement(
          '''
            INSERT INTO pokemon_evolutions (
              id,
              from_species_id,
              to_species_id,
              trigger,
              item
            )
            VALUES (?, 133, ?, 'use-item', ?)
            ''',
          [entry.key, entry.key, entry.value],
        );
      }

      final species = await db.select(db.pokemonSpecies).get();

      expect(species.length, 4);

      final evolutions = await db.select(db.pokemonEvolutions).get();

      expect(evolutions.length, 3);

      expect(evolutions.every((row) => row.fromSpeciesId == 133), isTrue);

      expect(evolutions.map((row) => row.toSpeciesId).toSet(), {134, 135, 136});

      expect(evolutions.map((row) => row.item).toSet(), {
        'water-stone',
        'thunder-stone',
        'fire-stone',
      });

      final eggGroup = await db.select(db.eggGroups).getSingle();

      expect(eggGroup.name, 'ground');

      final link = await db.select(db.speciesEggGroupLinks).getSingle();

      expect(link.speciesId, 133);
      expect(link.eggGroupId, 5);

      // No es necesario descargar las evoluciones
      // como paginas del catalogo principal.
      expect(await db.select(db.pokemons).get(), isEmpty);

      await _verifySchema(db);
    });

    test('Almacena variedades y formas con tipos independientes', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(db.close);

      await db.customStatement(
        '''
          INSERT INTO pokemon_species (
            id,
            name,
            generation_id,
            is_legendary,
            is_mythical,
            is_baby,
            updated_at
          )
          VALUES (26, 'raichu', 1, 0, 0, 0, ?)
          ''',
        [_timestamp],
      );

      await db.customStatement('''
          INSERT INTO pokemon_types (id, name)
          VALUES (13, 'electric'), (14, 'psychic')
          ''');

      await db.customStatement('''
          INSERT INTO pokemon_varieties (
            pokemon_id,
            species_id,
            name,
            is_default,
            sprite_url
          )
          VALUES
            (
              26,
              26,
              'raichu',
              1,
              'https://example.com/raichu.png'
            ),
            (
              10100,
              26,
              'raichu-alola',
              0,
              'https://example.com/raichu-alola.png'
            )
          ''');

      // Identificadores de forma sinteticos para la prueba.
      await db.customStatement('''
          INSERT INTO pokemon_forms (
            id,
            pokemon_id,
            name,
            form_name,
            is_default,
            is_mega,
            is_battle_only,
            sprite_url,
            shiny_sprite_url
          )
          VALUES
            (
              1,
              26,
              'raichu',
              NULL,
              1,
              0,
              0,
              'https://example.com/raichu.png',
              NULL
            ),
            (
              2,
              10100,
              'raichu-alola',
              'alola',
              1,
              0,
              0,
              'https://example.com/raichu-alola.png',
              'https://example.com/raichu-alola-shiny.png'
            )
          ''');

      await db.customStatement('''
          INSERT INTO pokemon_form_type_links (
            form_id,
            type_id,
            slot
          )
          VALUES
            (1, 13, 1),
            (2, 13, 1),
            (2, 14, 2)
          ''');

      final varieties = await db.select(db.pokemonVarieties).get();

      expect(varieties.length, 2);

      expect(varieties.every((row) => row.speciesId == 26), isTrue);

      expect(varieties.where((row) => row.isDefault).single.pokemonId, 26);

      final forms = await db.select(db.pokemonForms).get();

      expect(forms.length, 2);

      final alola = forms.singleWhere((row) => row.formName == 'alola');

      expect(alola.pokemonId, 10100);
      expect(alola.shinySpriteUrl, isNotNull);

      final links = await db.select(db.pokemonFormTypeLinks).get();

      expect(links.length, 3);

      final alolaTypes = links
          .where((row) => row.formId == alola.id)
          .map((row) => row.typeId)
          .toSet();

      expect(alolaTypes, {13, 14});

      // Una forma inexistente no puede tener relaciones.
      await expectLater(
        db.customStatement('''
            INSERT INTO pokemon_form_type_links (
              form_id,
              type_id,
              slot
            )
            VALUES (999, 13, 1)
            '''),
        throwsA(isA<Exception>()),
      );

      // No se permiten dos tipos ocupando el mismo slot.
      await expectLater(
        db.customStatement('''
            INSERT INTO pokemon_form_type_links (
              form_id,
              type_id,
              slot
            )
            VALUES (1, 14, 1)
            '''),
        throwsA(isA<Exception>()),
      );

      await _verifySchema(db);
    });
  });
}
