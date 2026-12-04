import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_detail_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_detail_reader.dart';
import 'package:pokedex_flutter/features/pokemon/data/remote/pokemon_battle_remote_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/remote/pokemon_detail_snapshot_remote_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/repositories/pokemon_detail_repository_impl.dart';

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

Map<String, dynamic> _move(
  int rowId, {
  int? moveId,
  int versionId = 25,
  int methodId = 1,
  int level = 10,
}) {
  final id = moveId ?? rowId;

  return {
    'id': rowId,
    'level': level,
    'order': rowId,
    'move': {
      'id': id,
      'name': 'move-$id',
      'power': 90,
      'accuracy': 100,
      'pp': 15,
      'priority': 0,
      'type': {'id': 10, 'name': 'fire'},
      'damageClass': {'name': 'special'},
    },
    'version': {
      'id': versionId,
      'name': 'version-$versionId',
      'generation_id': 9,
      'order': versionId,
    },
    'method': {'id': methodId, 'name': methodId == 1 ? 'level-up' : 'machine'},
  };
}

Map<String, dynamic> _moveResponse(
  List<Map<String, dynamic>> rows, {
  required int total,
}) {
  return {
    'pokemon': [
      {
        'id': 6,
        'total': {
          'aggregate': {'count': total},
        },
        'moves': rows,
      },
    ],
  };
}

Map<String, dynamic> _damageResponse({bool incomplete = false}) {
  final types = [
    for (var id = 1; id <= 18; id++) {'id': id, 'name': _typeNames[id - 1]},
  ];

  final relations = [
    for (var id = 1; id <= 18; id++)
      for (final defending in [10, 3])
        {
          'damage_type_id': id,
          'target_type_id': defending,
          'damage_factor': switch (id) {
            6 => 200,
            12 => 50,
            5 => defending == 3 ? 0 : 200,
            13 => defending == 3 ? 200 : 100,
            _ => 100,
          },
        },
  ];

  if (incomplete) {
    relations.removeLast();
  }

  return {'types': types, 'relations': relations};
}

PokemonBattleRemoteDataSource _source(
  Map<String, dynamic> Function(String query, Map<String, dynamic> variables)
  handler,
) {
  final client = GraphqlClient(
    client: MockClient((request) async {
      expect(request.method, 'POST');

      final body = jsonDecode(request.body) as Map<String, dynamic>;

      final data = handler(
        body['query'] as String,
        body['variables'] as Map<String, dynamic>,
      );

      return http.Response(
        jsonEncode({'data': data}),
        200,
        headers: {'content-type': 'application/json'},
      );
    }),
  );

  addTearDown(client.dispose);

  return PokemonBattleRemoteDataSource(client);
}

void main() {
  group('GraphQL de movimientos y combate', () {
    test('Descarga todas las paginas de movimientos', () async {
      final offsets = <int>[];

      final remote = _source((query, variables) {
        expect(query, contains('PokemonMoves'));
        expect(variables['id'], 6);
        expect(variables['limit'], 200);

        final offset = variables['offset'] as int;

        offsets.add(offset);

        final end = offset == 0 ? 200 : 201;

        return _moveResponse([
          for (var index = offset; index < end; index++) _move(index + 1),
        ], total: 201);
      });

      final moves = await remote.fetchMoves(6);

      expect(offsets, [0, 200]);
      expect(moves.length, 201);
      expect(moves.first.id, 1);
      expect(moves.last.id, 201);
      expect(moves.first.power, 90);
      expect(moves.first.damageClass, 'special');
    });

    test('Conserva versiones y metodos independientes', () async {
      final remote = _source((query, variables) {
        return _moveResponse([
          _move(1, moveId: 53),
          _move(2, moveId: 53),
          _move(3, moveId: 53, versionId: 18),
          _move(4, moveId: 53, methodId: 4, level: 0),
        ], total: 4);
      });

      final moves = await remote.fetchMoves(6);

      // Elimina un enlace duplicado, pero conserva las
      // versiones y metodos de aprendizaje diferentes.
      expect(moves.length, 3);

      expect(moves.map((move) => move.versionGroup.id).toSet(), {18, 25});

      expect(moves.map((move) => move.learnMethod).toSet(), {
        'level-up',
        'machine',
      });
    });

    test('Rechaza paginas incompletas', () async {
      final remote = _source((query, variables) {
        return _moveResponse([], total: 1);
      });

      await expectLater(
        remote.fetchMoves(6),
        throwsA(isA<InvalidResponseFailure>()),
      );
    });

    test('Calcula correctamente el dano de tipo doble', () async {
      final remote = _source((query, variables) {
        if (query.contains('PokemonMoves')) {
          return _moveResponse([_move(1)], total: 1);
        }

        expect(query, contains('PokemonTypeDamage'));

        expect(variables['defendingIds'], [10, 3]);

        return _damageResponse();
      });

      final battle = await remote.fetchBattle(
        pokemonId: 6,
        defendingTypeIds: [10, 3],
      );

      expect(battle.attackingTypes.length, 18);
      expect(battle.damageRelations.length, 36);
      expect(battle.matchups.length, 18);

      final factors = {
        for (final item in battle.matchups)
          item.attackingType.name: item.multiplier,
      };

      expect(factors['rock'], 4.0);
      expect(factors['grass'], 0.25);
      expect(factors['ground'], 0.0);
      expect(factors['electric'], 2.0);
    });

    test('Rechaza matrices de efectividad incompletas', () async {
      final remote = _source((query, variables) {
        if (query.contains('PokemonMoves')) {
          return _moveResponse([], total: 0);
        }

        return _damageResponse(incomplete: true);
      });

      await expectLater(
        remote.fetchBattle(pokemonId: 6, defendingTypeIds: [10, 3]),
        throwsA(isA<InvalidResponseFailure>()),
      );
    });

    test('Rechaza identificadores y tipos invalidos', () async {
      final remote = _source((query, variables) {
        fail('No debe realizar peticiones HTTP.');
      });

      await expectLater(remote.fetchMoves(0), throwsArgumentError);

      await expectLater(
        remote.fetchBattle(pokemonId: 6, defendingTypeIds: [10, 10]),
        throwsArgumentError,
      );

      await expectLater(
        remote.fetchBattle(pokemonId: 6, defendingTypeIds: []),
        throwsArgumentError,
      );
    });
  });

  if (Platform.environment['POKEDEX_LIVE_TEST'] == '1') {
    group('PokeAPI real snapshot completo', () {
      late AppDatabase db;
      late GraphqlClient client;
      late PokemonDetailRepositoryImpl repository;

      setUp(() {
        db = AppDatabase.forTesting(NativeDatabase.memory());

        client = GraphqlClient(timeout: const Duration(seconds: 45));

        final remote = PokemonDetailSnapshotRemoteDataSource(client);

        repository = PokemonDetailRepositoryImpl(
          reader: PokemonDetailReader(db),
          local: PokemonDetailLocalDataSource(db),
          fetchSnapshot: remote.fetchSnapshot,
        );
      });

      tearDown(() async {
        client.dispose();
        await db.close();
      });

      test('Descarga y persiste el detalle completo de Charizard', () async {
        await repository.refreshById(6);

        final detail = (await repository.watchById(6).first)!;

        expect(detail.id, 6);
        expect(detail.pokemon.name, 'charizard');

        expect(detail.pokemon.types.map((type) => type.name).toSet(), {
          'fire',
          'flying',
        });

        expect(detail.stats.total, 534);
        expect(detail.abilities, isNotEmpty);
        expect(detail.evolutions, isNotEmpty);
        expect(detail.variants, isNotEmpty);
        expect(detail.moves.length, greaterThan(20));
        expect(detail.matchups.length, 18);

        final factors = {
          for (final item in detail.matchups)
            item.attackingType.name: item.multiplier,
        };

        expect(factors['rock'], 4.0);
        expect(factors['grass'], 0.25);
        expect(factors['ground'], 0.0);
        expect(factors['electric'], 2.0);

        expect(
          await db.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      }, timeout: const Timeout(Duration(minutes: 3)));

      test('Descarga la variedad Alola con sus propios movimientos', () async {
        await repository.refreshById(10100);

        final detail = (await repository.watchById(10100).first)!;

        expect(detail.id, 10100);
        expect(detail.pokemon.name, 'raichu-alola');
        expect(detail.species.id, 26);

        expect(detail.pokemon.types.map((type) => type.name).toSet(), {
          'electric',
          'psychic',
        });

        expect(
          detail.variants.any((variant) => variant.pokemonId == 26),
          isTrue,
        );

        expect(detail.moves, isNotEmpty);
        expect(detail.matchups.length, 18);

        expect(await db.select(db.pokemonMoveLinks).get(), isNotEmpty);

        expect(
          await db.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      }, timeout: const Timeout(Duration(minutes: 3)));
    });
  }
}
