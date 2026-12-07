import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';

final _timestamp = DateTime.utc(2026, 12, 4).millisecondsSinceEpoch ~/ 1000;

Future<void> _seedCatalog(AppDatabase db) async {
  await db.customStatement('''
    INSERT INTO pokemons (
      id,
      national_dex_number,
      name
    )
    VALUES
      (25, 25, 'pikachu'),
      (26, 26, 'raichu'),
      (10100, 26, 'raichu-alola'),
      (6, 6, 'charizard')
  ''');

  await db.customStatement('''
    INSERT INTO pokemon_types (id, name)
    VALUES
      (1, 'normal'),
      (3, 'flying'),
      (5, 'ground'),
      (6, 'rock'),
      (7, 'bug'),
      (10, 'fire'),
      (12, 'grass'),
      (13, 'electric'),
      (14, 'psychic')
  ''');

  await db.customStatement('''
    INSERT INTO pokemon_type_links (
      pokemon_id,
      type_id,
      slot
    )
    VALUES
      (25, 13, 1),
      (26, 13, 1),
      (10100, 13, 1),
      (10100, 14, 2),
      (6, 10, 1),
      (6, 3, 2)
  ''');
}

Future<void> _seedMoves(AppDatabase db) async {
  await db.customStatement('''
    INSERT INTO version_groups (
      id,
      name,
      generation_id,
      sort_order
    )
    VALUES
      (18, 'ultra-sun-ultra-moon', 7, 18),
      (25, 'scarlet-violet', 9, 25)
  ''');

  await db.customStatement('''
    INSERT INTO move_learn_methods (id, name)
    VALUES
      (1, 'level-up'),
      (2, 'egg'),
      (3, 'tutor'),
      (4, 'machine')
  ''');

  await db.customStatement('''
    INSERT INTO moves (
      id,
      name,
      type_id,
      damage_class,
      power,
      accuracy,
      pp,
      priority
    )
    VALUES
      (84, 'thunder-shock', 13, 'special', 40, 100, 30, 0),
      (85, 'thunderbolt', 13, 'special', 90, 100, 15, 0),
      (86, 'thunder-wave', 13, 'status', NULL, 90, 20, 0),
      (94, 'psychic', 14, 'special', 90, 100, 10, 0)
  ''');

  // Relaciones sinteticas para comprobar los filtros.
  await db.customStatement('''
    INSERT INTO pokemon_move_links (
      pokemon_id,
      move_id,
      version_group_id,
      learn_method_id,
      level_learned
    )
    VALUES
      (25, 84, 18, 1, 1),
      (25, 84, 25, 1, 1),
      (25, 85, 25, 1, 36),
      (25, 85, 25, 4, 0),
      (25, 86, 25, 4, 0),
      (10100, 94, 18, 1, 1)
  ''');
}

Future<void> _seedDamageRelations(AppDatabase db) async {
  await db.customStatement('''
    INSERT INTO type_damage_relations (
      attacking_type_id,
      defending_type_id,
      damage_factor
    )
    VALUES
      (6, 10, 200),
      (6, 3, 200),
      (12, 10, 50),
      (12, 3, 50),
      (5, 10, 200),
      (5, 3, 0),
      (13, 10, 100),
      (13, 3, 200)
  ''');
}

/// Calcula el multiplicador utilizando relaciones persistidas.
///
/// Este helper pertenece exclusivamente a las pruebas.
/// La implementacion de dominio se incorporara posteriormente.
Future<double> _damageMultiplier(
  AppDatabase db, {
  required int attackingTypeId,
  required List<int> defendingTypes,
}) async {
  final rows =
      await (db.select(db.typeDamageRelations)..where(
            (row) =>
                row.attackingTypeId.equals(attackingTypeId) &
                row.defendingTypeId.isIn(defendingTypes),
          ))
          .get();

  if (rows.length != defendingTypes.toSet().length) {
    throw StateError('No se dispone de todas las relaciones de dano.');
  }

  return rows.fold<double>(1, (total, row) => total * row.damageFactor / 100);
}

void main() {
  group('Datos de combate y movimientos', () {
    test('Filtra movimientos por version y metodo de aprendizaje', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(db.close);

      await _seedCatalog(db);
      await _seedMoves(db);

      final levelUp =
          await (db.select(db.pokemonMoveLinks)
                ..where(
                  (row) =>
                      row.pokemonId.equals(25) &
                      row.versionGroupId.equals(25) &
                      row.learnMethodId.equals(1),
                )
                ..orderBy([(row) => OrderingTerm.asc(row.levelLearned)]))
              .get();

      expect(levelUp.map((row) => row.moveId).toList(), [84, 85]);

      expect(levelUp.map((row) => row.levelLearned).toList(), [1, 36]);

      final machineMoves =
          await (db.select(db.pokemonMoveLinks)..where(
                (row) =>
                    row.pokemonId.equals(25) &
                    row.versionGroupId.equals(25) &
                    row.learnMethodId.equals(4),
              ))
              .get();

      expect(machineMoves.map((row) => row.moveId).toSet(), {85, 86});

      final oldVersion =
          await (db.select(db.pokemonMoveLinks)..where(
                (row) =>
                    row.pokemonId.equals(25) & row.versionGroupId.equals(18),
              ))
              .get();

      expect(oldVersion.length, 1);
      expect(oldVersion.single.moveId, 84);

      final allMoves = await db.select(db.moves).get();

      final statusMove = allMoves.singleWhere((row) => row.id == 86);

      expect(statusMove.power, isNull);
      expect(statusMove.damageClass, 'status');
    });

    test('Las variantes mantienen movimientos independientes', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(db.close);

      await _seedCatalog(db);
      await _seedMoves(db);

      final alolaMoves = await (db.select(
        db.pokemonMoveLinks,
      )..where((row) => row.pokemonId.equals(10100))).get();

      expect(alolaMoves.length, 1);
      expect(alolaMoves.single.moveId, 94);

      final raichuMoves = await (db.select(
        db.pokemonMoveLinks,
      )..where((row) => row.pokemonId.equals(26))).get();

      expect(raichuMoves, isEmpty);

      // No se admite duplicar la misma relacion.
      await expectLater(
        db.customStatement('''
            INSERT INTO pokemon_move_links (
              pokemon_id,
              move_id,
              version_group_id,
              learn_method_id,
              level_learned
            )
            VALUES (10100, 94, 18, 1, 1)
          '''),
        throwsA(isA<Exception>()),
      );

      // No se permite referenciar un Pokemon inexistente.
      await expectLater(
        db.customStatement('''
            INSERT INTO pokemon_move_links (
              pokemon_id,
              move_id,
              version_group_id,
              learn_method_id,
              level_learned
            )
            VALUES (999999, 94, 18, 1, 1)
          '''),
        throwsA(isA<Exception>()),
      );

      final rows = await db.select(db.pokemonMoveLinks).get();

      expect(rows.length, 6);
    });

    test('Combina debilidades resistencias e inmunidades', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(db.close);

      await _seedCatalog(db);
      await _seedDamageRelations(db);

      // Charizard: fuego y volador.
      const defendingTypes = [10, 3];

      // Roca: 2 x 2 = 4.
      expect(
        await _damageMultiplier(
          db,
          attackingTypeId: 6,
          defendingTypes: defendingTypes,
        ),
        4.0,
      );

      // Planta: 0.5 x 0.5 = 0.25.
      expect(
        await _damageMultiplier(
          db,
          attackingTypeId: 12,
          defendingTypes: defendingTypes,
        ),
        0.25,
      );

      // Tierra: 2 x 0 = inmunidad.
      expect(
        await _damageMultiplier(
          db,
          attackingTypeId: 5,
          defendingTypes: defendingTypes,
        ),
        0.0,
      );

      // Electrico: 1 x 2 = 2.
      expect(
        await _damageMultiplier(
          db,
          attackingTypeId: 13,
          defendingTypes: defendingTypes,
        ),
        2.0,
      );

      // No asumir dano neutral cuando faltan datos.
      await expectLater(
        _damageMultiplier(
          db,
          attackingTypeId: 1,
          defendingTypes: defendingTypes,
        ),
        throwsStateError,
      );

      // Un factor individual de 400 no es valido.
      await expectLater(
        db.customStatement('''
            INSERT INTO type_damage_relations (
              attacking_type_id,
              defending_type_id,
              damage_factor
            )
            VALUES (1, 10, 400)
          '''),
        throwsA(isA<Exception>()),
      );

      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test('Migra desde v3 y conserva los datos anteriores', () async {
      final directory = await Directory.systemTemp.createTemp(
        'pokedex_migration_v3_',
      );

      final file = File(
        '${directory.path}'
        '${Platform.pathSeparator}'
        'catalog.sqlite',
      );

      addTearDown(() async {
        await directory.delete(recursive: true);
      });

      final previous = AppDatabase.forTesting(NativeDatabase(file));

      try {
        await _seedCatalog(previous);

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
              updated_at
            )
            VALUES (
              25, 4, 60, 35, 55, 40, 50, 50, 90, ?
            )
            ''',
          [_timestamp],
        );

        await previous.customStatement(
          '''
            INSERT INTO pokemon_species (
              id,
              name,
              is_legendary,
              is_mythical,
              is_baby,
              updated_at
            )
            VALUES (26, 'raichu', 0, 0, 0, ?)
            ''',
          [_timestamp],
        );

        await previous.customStatement('''
            INSERT INTO pokemon_varieties (
              pokemon_id,
              species_id,
              name,
              is_default
            )
            VALUES
              (26, 26, 'raichu', 1),
              (10100, 26, 'raichu-alola', 0)
          ''');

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

        // Reconstruye un esquema v3 en un archivo temporal.
        // No modifica la base de datos del emulador.
        for (final table in [
          'trivia_games',
          'pokemon_move_links',
          'type_damage_relations',
          'move_learn_methods',
          'moves',
          'version_groups',
        ]) {
          await previous.customStatement('DROP TABLE $table');
        }

        await previous.customStatement('PRAGMA user_version = 3');
      } finally {
        await previous.close();
      }

      final migrated = AppDatabase.forTesting(NativeDatabase(file));

      try {
        final version = await migrated
            .customSelect('PRAGMA user_version')
            .getSingle();

        expect(version.read<int>('user_version'), 6);

        final pokemons = await migrated.select(migrated.pokemons).get();

        expect(pokemons.length, 4);

        final favorite = await migrated.select(migrated.favorites).getSingle();

        expect(favorite.pokemonId, 25);

        expect(favorite.createdAt.toUtc(), DateTime.utc(2026, 12, 4));

        final details = await migrated
            .select(migrated.pokemonDetails)
            .getSingle();

        expect(details.hp, 35);
        expect(details.speed, 90);

        final species = await migrated
            .select(migrated.pokemonSpecies)
            .getSingle();

        expect(species.name, 'raichu');

        final varieties = await migrated
            .select(migrated.pokemonVarieties)
            .get();

        expect(varieties.length, 2);

        final progress = await migrated
            .select(migrated.syncRecords)
            .getSingle();

        expect(progress.paginationMarker, '20');

        // Las nuevas tablas se encuentran disponibles.
        expect(await migrated.select(migrated.moves).get(), isEmpty);

        await _seedMoves(migrated);
        await _seedDamageRelations(migrated);

        expect(
          await migrated.select(migrated.pokemonMoveLinks).get(),
          hasLength(6),
        );

        expect(
          await migrated.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      } finally {
        await migrated.close();
      }
    });
  });
}
