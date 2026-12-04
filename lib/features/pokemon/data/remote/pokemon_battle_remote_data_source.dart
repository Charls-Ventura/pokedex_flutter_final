import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';

import '../../domain/entities/pokemon_detail.dart';
import '../../domain/entities/type_matchup.dart';

class PokemonBattleBundle {
  final List<PokemonMove> moves;
  final List<TypeReference> attackingTypes;
  final List<TypeDamageRelation> damageRelations;
  final List<TypeMatchup> matchups;

  PokemonBattleBundle({
    required List<PokemonMove> moves,
    required List<TypeReference> attackingTypes,
    required List<TypeDamageRelation> damageRelations,
    required List<TypeMatchup> matchups,
  }) : moves = List.unmodifiable(moves),
       attackingTypes = List.unmodifiable(attackingTypes),
       damageRelations = List.unmodifiable(damageRelations),
       matchups = List.unmodifiable(matchups);
}

class PokemonBattleRemoteDataSource {
  final GraphqlClient client;

  static const int pageSize = 200;

  static const conventionalTypeIds = [
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
  ];

  PokemonBattleRemoteDataSource(this.client);

  static const String movesQuery = r'''
    query PokemonMoves(
      $id: Int!,
      $limit: Int!,
      $offset: Int!
    ) {
      pokemon(where: {id: {_eq: $id}}) {
        id

        total: pokemonmoves_aggregate {
          aggregate {
            count
          }
        }

        moves: pokemonmoves(
          limit: $limit
          offset: $offset
          order_by: {id: asc}
        ) {
          id
          level
          order

          move {
            id
            name
            power
            accuracy
            pp
            priority

            type {
              id
              name
            }

            damageClass: movedamageclass {
              name
            }
          }

          version: versiongroup {
            id
            name
            generation_id
            order
          }

          method: movelearnmethod {
            id
            name
          }
        }
      }
    }
  ''';

  static const String damageQuery = r'''
    query PokemonTypeDamage(
      $attackingIds: [Int!]!,
      $defendingIds: [Int!]!
    ) {
      types: type(
        where: {id: {_in: $attackingIds}}
        order_by: {id: asc}
      ) {
        id
        name
      }

      relations: typeefficacy(
        where: {
          damage_type_id: {_in: $attackingIds}
          target_type_id: {_in: $defendingIds}
        }
      ) {
        damage_type_id
        target_type_id
        damage_factor
      }
    }
  ''';

  Future<PokemonBattleBundle> fetchBattle({
    required int pokemonId,
    required List<int> defendingTypeIds,
  }) async {
    if (pokemonId <= 0) {
      throw ArgumentError.value(pokemonId, 'pokemonId');
    }

    if (defendingTypeIds.isEmpty ||
        defendingTypeIds.length > 2 ||
        defendingTypeIds.toSet().length != defendingTypeIds.length ||
        !conventionalTypeIds.toSet().containsAll(defendingTypeIds)) {
      throw ArgumentError('Tipos defensivos invalidos.');
    }

    final moves = await fetchMoves(pokemonId);

    final data = await client.query(
      damageQuery,
      variables: {
        'attackingIds': conventionalTypeIds,
        'defendingIds': defendingTypeIds,
      },
    );

    final types = <TypeReference>[];
    final seenTypes = <int>{};

    for (final row in _rows(data['types'])) {
      final type = _parseType(row);

      if (!conventionalTypeIds.contains(type.id) || !seenTypes.add(type.id)) {
        _invalid('Tipo atacante invalido o duplicado.');
      }

      types.add(type);
    }

    if (types.length != conventionalTypeIds.length) {
      _invalid('Faltan tipos de combate.');
    }

    final relations = <TypeDamageRelation>[];
    final seenRelations = <(int, int)>{};

    for (final row in _rows(data['relations'])) {
      final attacking = _id(row['damage_type_id']);
      final defending = _id(row['target_type_id']);
      final factor = _integer(row['damage_factor']);

      if (!seenTypes.contains(attacking) ||
          !defendingTypeIds.contains(defending) ||
          !const [0, 50, 100, 200].contains(factor) ||
          !seenRelations.add((attacking, defending))) {
        _invalid('Relacion de dano invalida o duplicada.');
      }

      relations.add(
        TypeDamageRelation(
          attackingTypeId: attacking,
          defendingTypeId: defending,
          damageFactor: factor,
        ),
      );
    }

    final expected = types.length * defendingTypeIds.length;

    if (relations.length != expected) {
      _invalid('Matriz de efectividad incompleta.');
    }

    final matchups = calculateTypeMatchups(
      defendingTypeIds: defendingTypeIds,
      attackingTypes: types,
      relations: relations,
    );

    return PokemonBattleBundle(
      moves: moves,
      attackingTypes: types,
      damageRelations: relations,
      matchups: matchups,
    );
  }

  Future<List<PokemonMove>> fetchMoves(int pokemonId) async {
    if (pokemonId <= 0) {
      throw ArgumentError.value(pokemonId, 'pokemonId');
    }

    final result = <(int, int, int, int), PokemonMove>{};

    var offset = 0;
    int? total;
    var previousRowId = 0;

    do {
      final data = await client.query(
        movesQuery,
        variables: {'id': pokemonId, 'limit': pageSize, 'offset': offset},
      );

      final pokemonRows = _rows(data['pokemon']);

      if (pokemonRows.length != 1) {
        _invalid('Pokemon no encontrado.');
      }

      final pokemon = pokemonRows.single;

      if (_id(pokemon['id']) != pokemonId) {
        _invalid('Pokemon diferente al solicitado.');
      }

      final aggregate = _object(_object(pokemon['total'])['aggregate']);

      final count = _integer(aggregate['count']);

      if (count < 0 || (total != null && total != count)) {
        _invalid('El total de movimientos cambio.');
      }

      total = count;

      final rows = _rows(pokemon['moves']);

      if (rows.length > pageSize ||
          offset + rows.length > total ||
          (rows.isEmpty && offset < total)) {
        _invalid('Pagina de movimientos incompleta.');
      }

      for (final row in rows) {
        final rowId = _id(row['id']);

        if (rowId <= previousRowId) {
          _invalid('Pagina desordenada o duplicada.');
        }

        previousRowId = rowId;

        final move = _parseMove(row);

        final key = (
          move.id,
          move.versionGroup.id,
          move.learnMethodId,
          move.levelLearned,
        );

        // Una misma combinacion puede aparecer repetida
        // en el origen. Se conserva un solo enlace local.
        result.putIfAbsent(key, () => move);
      }

      offset += rows.length;
    } while (offset < total);

    return List.unmodifiable(result.values);
  }

  PokemonMove _parseMove(Map<String, dynamic> row) {
    final move = _object(row['move']);
    final version = _object(row['version']);
    final method = _object(row['method']);

    final level = _integer(row['level']);

    if (level < 0) {
      _invalid('Nivel de aprendizaje negativo.');
    }

    final damageClass = move['damageClass'];

    return PokemonMove(
      id: _id(move['id']),
      name: _text(move['name']),
      type: move['type'] == null ? null : _parseType(_object(move['type'])),
      damageClass: damageClass == null
          ? null
          : _text(_object(damageClass)['name']),
      power: _optionalInt(move['power']),
      accuracy: _optionalInt(move['accuracy']),
      pp: _optionalInt(move['pp']),
      priority: _optionalInt(move['priority']),
      versionGroup: PokemonVersionGroup(
        id: _id(version['id']),
        name: _text(version['name']),
        generationId: _optionalInt(version['generation_id']),
        sortOrder: _optionalInt(version['order']),
      ),
      learnMethodId: _id(method['id']),
      learnMethod: _text(method['name']),
      levelLearned: level,
      sortOrder: _optionalInt(row['order']),
    );
  }

  TypeReference _parseType(Map<String, dynamic> row) {
    return TypeReference(id: _id(row['id']), name: _text(row['name']));
  }

  Map<String, dynamic> _object(Object? value) {
    if (value is! Map<String, dynamic>) {
      _invalid('Objeto GraphQL invalido.');
    }

    return value;
  }

  List<Map<String, dynamic>> _rows(Object? value) {
    if (value is! List) {
      _invalid('Lista GraphQL invalida.');
    }

    return value.map(_object).toList();
  }

  String _text(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      _invalid('Texto obligatorio ausente.');
    }

    return value.trim();
  }

  int _integer(Object? value) {
    if (value is! int) {
      _invalid('Numero GraphQL invalido.');
    }

    return value;
  }

  int _id(Object? value) {
    final id = _integer(value);

    if (id <= 0) {
      _invalid('Identificador invalido.');
    }

    return id;
  }

  int? _optionalInt(Object? value) {
    return value == null ? null : _integer(value);
  }

  Never _invalid(String message) {
    throw InvalidResponseFailure(message);
  }
}
