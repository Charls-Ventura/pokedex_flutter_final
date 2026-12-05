import 'dart:async';
import 'dart:io';

import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_detail_reader.dart';
import 'package:pokedex_flutter/features/pokemon/data/repositories/pokemon_detail_repository_impl.dart';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/features/favorites/data/local/favorite_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_detail_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/models/pokemon_detail_snapshot.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/type_matchup.dart';

final _date = DateTime.utc(2026, 12, 4);

const _electric = PokemonType(id: 13, name: 'electric', slot: 1);

const _version = PokemonVersionGroup(
  id: 25,
  name: 'scarlet-violet',
  generationId: 9,
  sortOrder: 25,
);

const _static = PokemonAbility(id: 9, name: 'static', slot: 1, isHidden: false);

const _lightningRod = PokemonAbility(
  id: 31,
  name: 'lightning-rod',
  slot: 3,
  isHidden: true,
);

const _thunderbolt = PokemonMove(
  id: 85,
  name: 'thunderbolt',
  type: TypeReference(id: 13, name: 'electric'),
  damageClass: 'special',
  power: 90,
  accuracy: 100,
  pp: 15,
  versionGroup: _version,
  learnMethodId: 1,
  learnMethod: 'level-up',
  levelLearned: 36,
);

const _thunderWave = PokemonMove(
  id: 86,
  name: 'thunder-wave',
  damageClass: 'status',
  versionGroup: _version,
  learnMethodId: 4,
  learnMethod: 'machine',
  levelLearned: 0,
);

const _typeNames = [
  'normal',
  'fighting',
  'flying',
  'poison',
  'ground',
  'rock',
  'bug',
  'ghost',
  'steel',
  'fire',
  'water',
  'grass',
  'electric',
  'psychic',
  'ice',
  'dragon',
  'dark',
  'fairy',
];

PokemonSpeciesInfo _species(int id, String name) {
  return PokemonSpeciesInfo(
    id: id,
    name: name,
    generationId: 1,
    evolutionChainId: 10,
    isLegendary: false,
    isMythical: false,
    isBaby: false,
    updatedAt: _date,
    eggGroups: const [
      PokemonEggGroup(id: 5, name: 'ground'),
      PokemonEggGroup(id: 6, name: 'fairy'),
    ],
  );
}

PokemonDetailSnapshot _snapshot({
  String name = 'pikachu',
  List<PokemonAbility> abilities = const [_static, _lightningRod],
  List<PokemonMove> moves = const [_thunderbolt, _thunderWave],
  bool includeAlternateForm = true,
  bool incompleteDamage = false,
}) {
  final attackingTypes = [
    for (var index = 0; index < _typeNames.length; index++)
      TypeReference(id: index + 1, name: _typeNames[index]),
  ];

  final relations = [
    for (final type in attackingTypes)
      TypeDamageRelation(
        attackingTypeId: type.id,
        defendingTypeId: 13,
        damageFactor: switch (type.id) {
          5 => 200,
          3 || 9 || 13 => 50,
          _ => 100,
        },
      ),
  ];

  final matchups = calculateTypeMatchups(
    defendingTypeIds: [13],
    attackingTypes: attackingTypes,
    relations: relations,
  );

  final detail = PokemonDetail(
    pokemon: Pokemon(
      id: 25,
      nationalDexNumber: 25,
      name: name,
      types: [_electric],
      updatedAt: _date,
    ),
    height: 4,
    weight: 60,
    stats: const PokemonStats(
      hp: 35,
      attack: 55,
      defense: 40,
      specialAttack: 50,
      specialDefense: 50,
      speed: 90,
    ),
    species: _species(25, 'pikachu'),
    updatedAt: _date,
    shinySpriteUrl: 'https://example.com/shiny/25.png',
    abilities: abilities,
    evolutions: const [
      PokemonEvolution(
        id: 1,
        from: SpeciesReference(id: 25, name: 'pikachu'),
        to: SpeciesReference(id: 26, name: 'raichu'),
        trigger: 'use-item',
        item: 'thunder-stone',
      ),
    ],
    variants: [
      PokemonVariant(
        pokemonId: 25,
        speciesId: 25,
        name: 'pikachu',
        isDefault: true,
        forms: [
          PokemonFormInfo(
            id: 25,
            pokemonId: 25,
            name: 'pikachu',
            isDefault: true,
            isMega: false,
            isBattleOnly: false,
            types: [_electric],
          ),
          if (includeAlternateForm)
            PokemonFormInfo(
              id: 999,
              pokemonId: 25,
              name: 'pikachu-alternate-test',
              formName: 'alternate-test',
              isDefault: false,
              isMega: false,
              isBattleOnly: false,
              types: [_electric],
            ),
        ],
      ),
    ],
    moves: moves,
    matchups: matchups,
  );

  return PokemonDetailSnapshot(
    detail: detail,
    relatedSpecies: [_species(26, 'raichu')],
    attackingTypes: attackingTypes,
    damageRelations: incompleteDamage ? relations.take(17).toList() : relations,
  );
}

void main() {
  group('Persistencia completa del detalle', () {
    late AppDatabase db;
    late PokemonDetailLocalDataSource local;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());

      local = PokemonDetailLocalDataSource(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('Persiste todas las secciones del detalle', () async {
      await local.saveSnapshot(_snapshot());

      final pokemon = await db.select(db.pokemons).getSingle();

      expect(pokemon.id, 25);
      expect(pokemon.name, 'pikachu');

      final detail = await db.select(db.pokemonDetails).getSingle();

      expect(detail.hp, 35);
      expect(detail.speed, 90);
      expect(detail.height, 4);
      expect(detail.weight, 60);

      expect(detail.shinySpriteUrl, 'https://example.com/shiny/25.png');

      expect(await db.select(db.abilities).get(), hasLength(2));

      final abilities = await db.select(db.pokemonAbilityLinks).get();

      expect(abilities.length, 2);

      expect(abilities.where((row) => row.isHidden).single.abilityId, 31);

      expect(await db.select(db.pokemonSpecies).get(), hasLength(2));

      expect(await db.select(db.eggGroups).get(), hasLength(2));

      expect(await db.select(db.speciesEggGroupLinks).get(), hasLength(4));

      final evolution = await db.select(db.pokemonEvolutions).getSingle();

      expect(evolution.fromSpeciesId, 25);
      expect(evolution.toSpeciesId, 26);
      expect(evolution.item, 'thunder-stone');

      expect(await db.select(db.pokemonVarieties).get(), hasLength(1));

      expect(await db.select(db.pokemonForms).get(), hasLength(2));

      expect(await db.select(db.pokemonFormTypeLinks).get(), hasLength(2));

      expect(await db.select(db.moves).get(), hasLength(2));

      expect(await db.select(db.pokemonMoveLinks).get(), hasLength(2));

      expect(await db.select(db.versionGroups).get(), hasLength(1));

      expect(await db.select(db.moveLearnMethods).get(), hasLength(2));

      expect(await db.select(db.typeDamageRelations).get(), hasLength(18));

      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test('Actualiza relaciones sin duplicados ni perder favoritos', () async {
      await local.saveSnapshot(_snapshot());

      final favorites = FavoriteLocalDataSource(db);

      await favorites.addFavorite(25);

      final original = (await favorites.watchFavorites().first).single;

      final updated = _snapshot(
        name: 'pikachu-updated',
        abilities: const [_static],
        moves: const [_thunderbolt],
        includeAlternateForm: false,
      );

      // Dos actualizaciones consecutivas deben ser idempotentes.
      await local.saveSnapshot(updated);
      await local.saveSnapshot(updated);

      final pokemon = await db.select(db.pokemons).getSingle();

      expect(pokemon.name, 'pikachu-updated');

      expect(await db.select(db.pokemonDetails).get(), hasLength(1));

      final ability = await db.select(db.pokemonAbilityLinks).getSingle();

      expect(ability.abilityId, 9);

      final move = await db.select(db.pokemonMoveLinks).getSingle();

      expect(move.moveId, 85);

      expect(await db.select(db.pokemonForms).get(), hasLength(1));

      expect(await db.select(db.pokemonFormTypeLinks).get(), hasLength(1));

      expect(await db.select(db.typeDamageRelations).get(), hasLength(18));

      final favorite = (await favorites.watchFavorites().first).single;

      expect(favorite.pokemonId, 25);
      expect(favorite.createdAt, original.createdAt);

      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test('Una escritura invalida revierte toda la transaccion', () async {
      await local.saveSnapshot(_snapshot());

      final favorites = FavoriteLocalDataSource(db);

      await favorites.addFavorite(25);

      final invalid = _snapshot(
        name: 'no-debe-guardarse',
        abilities: const [
          _static,
          PokemonAbility(
            id: 31,
            name: 'lightning-rod',
            slot: 1,
            isHidden: true,
          ),
        ],
      );

      // Dos habilidades en el mismo slot violan UNIQUE.
      await expectLater(local.saveSnapshot(invalid), throwsA(isA<Exception>()));

      final pokemon = await db.select(db.pokemons).getSingle();

      expect(pokemon.name, 'pikachu');

      expect(await db.select(db.pokemonAbilityLinks).get(), hasLength(2));

      expect(await db.select(db.pokemonMoveLinks).get(), hasLength(2));

      expect(await db.select(db.favorites).get(), hasLength(1));
    });

    test('Rechaza una matriz de dano incompleta', () async {
      await local.saveSnapshot(_snapshot());

      await expectLater(
        local.saveSnapshot(
          _snapshot(name: 'no-debe-guardarse', incompleteDamage: true),
        ),
        throwsArgumentError,
      );

      final pokemon = await db.select(db.pokemons).getSingle();

      expect(pokemon.name, 'pikachu');

      expect(await db.select(db.typeDamageRelations).get(), hasLength(18));
    });
  });

  group('Lectura reactiva y repositorio', () {
    late AppDatabase db;
    late PokemonDetailLocalDataSource local;
    late PokemonDetailReader reader;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());

      local = PokemonDetailLocalDataSource(db);
      reader = PokemonDetailReader(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('Reconstruye todas las secciones desde SQLite', () async {
      await local.saveSnapshot(_snapshot());

      final detail = await reader.readById(25);

      expect(detail, isNotNull);

      expect(detail!.id, 25);
      expect(detail.pokemon.name, 'pikachu');
      expect(detail.pokemon.types.single.name, 'electric');

      expect(detail.stats.total, 320);
      expect(detail.heightMeters, 0.4);
      expect(detail.weightKilograms, 6.0);

      expect(detail.hasShiny, isTrue);

      expect(detail.abilities.length, 2);

      expect(
        detail.abilities.where((ability) => ability.isHidden).single.id,
        31,
      );

      expect(detail.species.id, 25);
      expect(detail.species.eggGroups.length, 2);

      expect(detail.evolutions.length, 1);

      expect(detail.evolutions.single.to.name, 'raichu');

      expect(detail.evolutions.single.item, 'thunder-stone');

      expect(detail.variants.length, 1);
      expect(detail.variants.single.forms.length, 2);

      expect(detail.variants.single.forms.first.types.single.id, 13);

      expect(detail.moves.length, 2);

      final levelUp = detail.filterMoves(versionGroupId: 25);

      expect(levelUp.single.id, 85);
      expect(levelUp.single.levelLearned, 36);
      expect(levelUp.single.type?.name, 'electric');

      final machine = detail.filterMoves(versionGroupId: 25, method: 'machine');

      expect(machine.single.id, 86);
      expect(machine.single.power, isNull);

      expect(detail.matchups.length, 18);

      expect(detail.weaknesses.single.attackingType.name, 'ground');

      expect(detail.weaknesses.single.multiplier, 2.0);

      expect(detail.resistances.length, 3);
      expect(detail.immunities, isEmpty);
    });

    test('Emite cambios reactivos sin realizar solicitudes remotas', () async {
      final iterator = StreamIterator(reader.watchById(25));

      addTearDown(iterator.cancel);

      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current, isNull);

      await local.saveSnapshot(_snapshot());

      expect(await iterator.moveNext(), isTrue);

      expect(iterator.current?.pokemon.name, 'pikachu');

      expect(iterator.current?.abilities.length, 2);

      await local.saveSnapshot(
        _snapshot(
          name: 'pikachu-updated',
          abilities: const [_static],
          moves: const [_thunderbolt],
          includeAlternateForm: false,
        ),
      );

      expect(await iterator.moveNext(), isTrue);

      final updated = iterator.current!;

      expect(updated.pokemon.name, 'pikachu-updated');

      expect(updated.abilities.length, 1);
      expect(updated.moves.length, 1);

      expect(updated.variants.single.forms.length, 1);

      await iterator.cancel();
    });

    test('No presenta como completo un detalle sin matriz de dano', () async {
      expect(await reader.readById(25), isNull);

      await local.saveSnapshot(_snapshot());

      expect(await reader.readById(25), isNotNull);

      // Simula datos locales incompletos.
      await db.customStatement('''
          DELETE FROM type_damage_relations
          WHERE attacking_type_id = 5
            AND defending_type_id = 13
        ''');

      expect(await reader.readById(25), isNull);

      // La lectura no elimina los datos existentes.
      expect(await db.select(db.pokemonDetails).get(), hasLength(1));

      // Una nueva sincronizacion restaura el detalle.
      await local.saveSnapshot(_snapshot());

      final restored = await reader.readById(25);

      expect(restored?.matchups.length, 18);
    });

    test('Deduplica solicitudes simultaneas del mismo Pokemon', () async {
      var requests = 0;

      final pending = Completer<PokemonDetailSnapshot>();

      final repository = PokemonDetailRepositoryImpl(
        reader: reader,
        local: local,
        fetchSnapshot: (id) {
          requests++;
          expect(id, 25);

          return pending.future;
        },
      );

      final first = repository.refreshById(25);
      final second = repository.refreshById(25);

      expect(identical(first, second), isTrue);
      expect(requests, 1);

      pending.complete(_snapshot());

      await Future.wait([first, second]);

      final detail = await repository.watchById(25).first;

      expect(detail?.id, 25);
      expect(detail?.stats.total, 320);

      // Una lectura local no descarga nuevamente.
      expect(requests, 1);
    });

    test(
      'Conserva el detalle cuando falla la red y permite reintentar',
      () async {
        await local.saveSnapshot(_snapshot());

        final favorites = FavoriteLocalDataSource(db);

        await favorites.addFavorite(25);

        var requests = 0;

        final repository = PokemonDetailRepositoryImpl(
          reader: reader,
          local: local,
          fetchSnapshot: (id) async {
            requests++;

            if (requests == 1) {
              throw const NetworkFailure();
            }

            return _snapshot(name: 'pikachu-updated');
          },
        );

        await expectLater(
          repository.refreshById(25),
          throwsA(isA<NetworkFailure>()),
        );

        final cached = await repository.watchById(25).first;

        expect(cached?.pokemon.name, 'pikachu');
        expect(cached?.abilities.length, 2);

        // Despues del fallo puede realizarse otra solicitud.
        await repository.refreshById(25);

        final updated = await repository.watchById(25).first;

        expect(updated?.pokemon.name, 'pikachu-updated');
        expect(requests, 2);

        final saved = await favorites.watchFavorites().first;

        expect(saved.single.pokemonId, 25);
      },
    );

    test('Rechaza detalles que no corresponden al ID solicitado', () async {
      final repository = PokemonDetailRepositoryImpl(
        reader: reader,
        local: local,
        fetchSnapshot: (_) async => _snapshot(),
      );

      // El snapshot contiene a Pikachu, ID 25.
      // La solicitud corresponde a Raichu, ID 26.
      await expectLater(
        repository.refreshById(26),
        throwsA(isA<InvalidResponseFailure>()),
      );

      expect(await db.select(db.pokemonDetails).get(), isEmpty);

      expect(await db.select(db.pokemons).get(), isEmpty);

      await expectLater(repository.refreshById(0), throwsArgumentError);
    });
  });

  group('Integracion Offline First del detalle', () {
    test('Conserva detalle y favoritos despues de reiniciar SQLite', () async {
      final directory = await Directory.systemTemp.createTemp(
        'pokedex-detail-test-',
      );

      addTearDown(() async {
        await directory.delete(recursive: true);
      });

      final file = File('${directory.path}/pokedex_test.sqlite');

      final firstDb = AppDatabase.forTesting(NativeDatabase(file));

      late DateTime favoriteDate;

      try {
        final local = PokemonDetailLocalDataSource(firstDb);

        await local.saveSnapshot(_snapshot());

        final favorites = FavoriteLocalDataSource(firstDb);

        await favorites.addFavorite(25);

        favoriteDate =
            (await favorites.watchFavorites().first).single.createdAt;
      } finally {
        await firstDb.close();
      }

      // Simula el cierre y reapertura de la aplicacion.
      final reopenedDb = AppDatabase.forTesting(NativeDatabase(file));

      try {
        var requests = 0;

        final repository = PokemonDetailRepositoryImpl(
          reader: PokemonDetailReader(reopenedDb),
          local: PokemonDetailLocalDataSource(reopenedDb),
          fetchSnapshot: (_) async {
            requests++;
            throw const NetworkFailure();
          },
        );

        final cached = await repository.watchById(25).first;

        expect(cached, isNotNull);
        expect(cached!.pokemon.name, 'pikachu');
        expect(cached.stats.total, 320);
        expect(cached.abilities.length, 2);
        expect(cached.moves.length, 2);
        expect(cached.evolutions.length, 1);
        expect(cached.matchups.length, 18);
        expect(cached.hasShiny, isTrue);

        // La lectura local no utiliza la red.
        expect(requests, 0);

        await expectLater(
          repository.refreshById(25),
          throwsA(isA<NetworkFailure>()),
        );

        expect(requests, 1);

        final afterFailure = await repository.watchById(25).first;

        expect(afterFailure?.stats.total, 320);

        final favorites = FavoriteLocalDataSource(reopenedDb);

        final favorite = (await favorites.watchFavorites().first).single;

        expect(favorite.pokemonId, 25);
        expect(favorite.createdAt, favoriteDate);

        expect(
          await reopenedDb
              .customSelect('PRAGMA integrity_check')
              .getSingle()
              .then((row) => row.data.values.single),
          'ok',
        );

        expect(
          await reopenedDb.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      } finally {
        await reopenedDb.close();
      }
    });

    test(
      'La sincronizacion del detalle no altera el progreso del catalogo',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());

        addTearDown(db.close);

        await db.customStatement(
          "INSERT INTO sync_records "
          "(resource_key, status, pagination_marker) "
          "VALUES ('catalog', 'completed', '40')",
        );

        final local = PokemonDetailLocalDataSource(db);
        final reader = PokemonDetailReader(db);

        await local.saveSnapshot(_snapshot());

        await local.saveSnapshot(_snapshot(name: 'pikachu-updated'));

        final record = await db.select(db.syncRecords).getSingle();

        expect(record.resourceKey, 'catalog');
        expect(record.status, 'completed');
        expect(record.paginationMarker, '40');

        final detail = await reader.readById(25);

        expect(detail?.pokemon.name, 'pikachu-updated');
      },
    );

    test('Un fallo tardio revierte el detalle y sus relaciones', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(db.close);

      final local = PokemonDetailLocalDataSource(db);
      final reader = PokemonDetailReader(db);

      await local.saveSnapshot(_snapshot());

      final favorites = FavoriteLocalDataSource(db);

      await favorites.addFavorite(25);

      // La duplicacion de movimientos viola la clave
      // primaria compuesta al final de la transaccion.
      final invalid = _snapshot(
        name: 'no-debe-guardarse',
        abilities: const [_static],
        moves: const [_thunderbolt, _thunderbolt],
        includeAlternateForm: false,
      );

      await expectLater(local.saveSnapshot(invalid), throwsA(isA<Exception>()));

      final cached = (await reader.readById(25))!;

      expect(cached.pokemon.name, 'pikachu');
      expect(cached.abilities.length, 2);
      expect(cached.moves.length, 2);
      expect(cached.variants.single.forms.length, 2);
      expect(cached.evolutions.length, 1);
      expect(cached.matchups.length, 18);

      expect(await db.select(db.favorites).get(), hasLength(1));

      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test(
      'Las variedades mantienen movimientos y estadisticas independientes',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());

        addTearDown(db.close);

        final local = PokemonDetailLocalDataSource(db);
        final reader = PokemonDetailReader(db);

        final original = _snapshot();
        final base = original.detail;

        // Identificador sintetico para probar el aislamiento
        // de dos variedades de una misma especie.
        const alternateId = 99999;

        final variants = [
          ...base.variants,
          PokemonVariant(
            pokemonId: alternateId,
            speciesId: 25,
            name: 'pikachu-alternate-test',
            isDefault: false,
            forms: [
              PokemonFormInfo(
                id: alternateId,
                pokemonId: alternateId,
                name: 'pikachu-alternate-test',
                formName: 'alternate-test',
                isDefault: true,
                isMega: false,
                isBattleOnly: false,
                types: [_electric],
              ),
            ],
          ),
        ];

        PokemonDetailSnapshot buildSnapshot({
          required int id,
          required String name,
          required PokemonStats stats,
          required List<PokemonMove> moves,
        }) {
          return PokemonDetailSnapshot(
            detail: PokemonDetail(
              pokemon: Pokemon(
                id: id,
                nationalDexNumber: 25,
                name: name,
                types: [_electric],
                updatedAt: _date,
              ),
              height: base.height,
              weight: base.weight,
              stats: stats,
              species: base.species,
              updatedAt: _date,
              abilities: base.abilities,
              evolutions: base.evolutions,
              variants: variants,
              moves: moves,
              matchups: base.matchups,
            ),
            relatedSpecies: original.relatedSpecies,
            attackingTypes: original.attackingTypes,
            damageRelations: original.damageRelations,
          );
        }

        final standard = buildSnapshot(
          id: 25,
          name: 'pikachu',
          stats: base.stats,
          moves: const [_thunderbolt],
        );

        final alternate = buildSnapshot(
          id: alternateId,
          name: 'pikachu-alternate-test',
          stats: const PokemonStats(
            hp: 50,
            attack: 70,
            defense: 60,
            specialAttack: 75,
            specialDefense: 65,
            speed: 100,
          ),
          moves: const [_thunderWave],
        );

        await local.saveSnapshot(standard);

        final favorites = FavoriteLocalDataSource(db);

        await favorites.addFavorite(25);

        await local.saveSnapshot(alternate);

        final first = (await reader.readById(25))!;
        final second = (await reader.readById(alternateId))!;

        expect(first.id, 25);
        expect(second.id, alternateId);

        expect(first.species.id, 25);
        expect(second.species.id, 25);

        expect(first.stats.total, 320);
        expect(second.stats.total, 420);

        expect(first.moves.single.id, 85);
        expect(second.moves.single.id, 86);

        expect(first.variants.length, 2);
        expect(second.variants.length, 2);

        expect(await db.select(db.pokemonDetails).get(), hasLength(2));

        expect(await db.select(db.pokemonMoveLinks).get(), hasLength(2));

        // Actualizar la variedad principal no debe
        // reemplazar los movimientos de la alternativa.
        await local.saveSnapshot(standard);

        final preserved = (await reader.readById(alternateId))!;

        expect(preserved.moves.single.id, 86);
        expect(preserved.stats.total, 420);

        final favorite = (await favorites.watchFavorites().first).single;

        expect(favorite.pokemonId, 25);

        expect(
          await db.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      },
    );
  });

  test(
    'Actividad de sincronizacion del detalle con solicitudes simultaneas',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(db.close);

      final first = Completer<PokemonDetailSnapshot>();
      final second = Completer<PokemonDetailSnapshot>();

      final activity = <bool>[];

      final repository = PokemonDetailRepositoryImpl(
        reader: PokemonDetailReader(db),
        local: PokemonDetailLocalDataSource(db),
        fetchSnapshot: (id) {
          return id == 25 ? first.future : second.future;
        },
        onBusyChanged: activity.add,
      );

      expect(repository.isBusy, isFalse);

      final firstOperation = repository.refreshById(25);

      final duplicate = repository.refreshById(25);

      expect(identical(firstOperation, duplicate), isTrue);

      final secondOperation = repository.refreshById(26);

      final expectedFailure = expectLater(
        secondOperation,
        throwsA(isA<NetworkFailure>()),
      );

      expect(repository.isBusy, isTrue);
      expect(activity, [true]);

      second.completeError(const NetworkFailure());

      await expectedFailure;

      expect(repository.isBusy, isTrue);
      expect(activity, [true]);

      final idle = repository.waitForIdle();

      first.complete(_snapshot());

      await firstOperation;
      await idle;

      expect(repository.isBusy, isFalse);
      expect(activity, [true, false]);

      final detail = await repository.watchById(25).first;

      expect(detail?.id, 25);
    },
  );
}
