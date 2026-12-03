import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';

class PokemonRemoteDataSource {
  final GraphqlClient client;

  PokemonRemoteDataSource(this.client);

  static const String _catalogQuery = r'''
    query ObtenerPokemons($limit: Int!, $offset: Int!) {
      pokemon(
        limit: $limit
        offset: $offset
        order_by: {id: asc}
      ) {
        id
        pokemonspecy {
          id
        }
        name
        pokemontypes(order_by: {slot: asc}) {
          slot
          type {
            id
            name
          }
        }
      }
    }
  ''';

  static const String _catalogByIdsQuery = r'''
    query ActualizarPokemons($ids: [Int!]!) {
      pokemon(
        where: {id: {_in: $ids}}
        order_by: {id: asc}
      ) {
        id
        pokemonspecy {
          id
        }
        name
        pokemontypes(order_by: {slot: asc}) {
          slot
          type {
            id
            name
          }
        }
      }
    }
  ''';

  /// Descarga una pagina nueva del catalogo.
  Future<List<Pokemon>> fetchPage({
    required int limit,
    required int offset,
  }) async {
    if (limit <= 0 || offset < 0) {
      throw ArgumentError('limit debe ser mayor que 0 y offset no negativo');
    }

    final data = await client.query(
      _catalogQuery,
      variables: {'limit': limit, 'offset': offset},
    );

    final pokemons = _parsePokemons(data);

    if (pokemons.length > limit) {
      throw const InvalidResponseFailure(
        'La respuesta supera el limite de paginacion.',
      );
    }

    return pokemons;
  }

  /// Consulta Pokemon existentes mediante identificadores estables.
  Future<List<Pokemon>> fetchByIds(List<int> ids) async {
    if (ids.isEmpty) {
      return [];
    }

    if (ids.any((id) => id <= 0)) {
      throw ArgumentError('Los identificadores deben ser positivos.');
    }

    final expectedIds = ids.toSet();

    final data = await client.query(
      _catalogByIdsQuery,
      variables: {'ids': expectedIds.toList()},
    );

    final pokemons = _parsePokemons(data);

    final receivedIds = pokemons.map((pokemon) => pokemon.id).toSet();

    if (receivedIds.length != expectedIds.length ||
        !receivedIds.containsAll(expectedIds)) {
      throw const InvalidResponseFailure(
        'La actualizacion no contiene todos los Pokemon solicitados.',
      );
    }

    return pokemons;
  }

  /// Valida y transforma los datos remotos en entidades del dominio.
  List<Pokemon> _parsePokemons(Map<String, dynamic> data) {
    final results = data['pokemon'];

    if (results is! List) {
      throw const InvalidResponseFailure('El catalogo recibido no es valido.');
    }

    final pokemons = <Pokemon>[];
    final seenIds = <int>{};

    final updatedAt = DateTime.now().toUtc();

    for (final item in results) {
      if (item is! Map<String, dynamic>) {
        throw const InvalidResponseFailure('Se recibio un Pokemon invalido.');
      }

      final id = item['id'];
      final species = item['pokemonspecy'];
      final name = item['name'];

      if (id is! int ||
          id <= 0 ||
          species is! Map<String, dynamic> ||
          name is! String ||
          name.trim().isEmpty) {
        throw const InvalidResponseFailure(
          'La identidad del Pokemon no es valida.',
        );
      }

      final speciesId = species['id'];

      if (speciesId is! int || speciesId <= 0) {
        throw const InvalidResponseFailure(
          'El numero nacional del Pokemon no es valido.',
        );
      }

      if (!seenIds.add(id)) {
        throw const InvalidResponseFailure(
          'La respuesta contiene Pokemon duplicados.',
        );
      }

      final rawTypes = item['pokemontypes'];

      if (rawTypes is! List || rawTypes.isEmpty || rawTypes.length > 2) {
        throw const InvalidResponseFailure(
          'Los tipos del Pokemon no son validos.',
        );
      }

      final types = <PokemonType>[];
      final seenTypeIds = <int>{};
      final seenSlots = <int>{};

      for (final entry in rawTypes) {
        if (entry is! Map<String, dynamic>) {
          throw const InvalidResponseFailure(
            'Se recibio una relacion de tipo invalida.',
          );
        }

        final slot = entry['slot'];
        final type = entry['type'];

        if (slot is! int ||
            slot < 1 ||
            slot > 2 ||
            type is! Map<String, dynamic>) {
          throw const InvalidResponseFailure(
            'La estructura del tipo no es valida.',
          );
        }

        final typeId = type['id'];
        final typeName = type['name'];

        if (typeId is! int ||
            typeId <= 0 ||
            typeName is! String ||
            typeName.trim().isEmpty) {
          throw const InvalidResponseFailure(
            'El tipo del Pokemon no es valido.',
          );
        }

        if (!seenTypeIds.add(typeId) || !seenSlots.add(slot)) {
          throw const InvalidResponseFailure(
            'El Pokemon contiene tipos duplicados.',
          );
        }

        types.add(PokemonType(id: typeId, name: typeName, slot: slot));
      }

      types.sort((a, b) => a.slot.compareTo(b.slot));

      pokemons.add(
        Pokemon(
          id: id,
          nationalDexNumber: speciesId,
          name: name,
          artworkUrl:
              'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png',
          spriteUrl:
              'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png',
          updatedAt: updatedAt,
          types: types,
        ),
      );
    }

    return pokemons;
  }
}
