import 'dart:convert';

import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';

import '../../domain/entities/pokemon.dart';
import '../../domain/entities/pokemon_detail.dart';
import '../../domain/entities/pokemon_type.dart';

/// Primera seccion del detalle remoto.
/// No se persiste hasta completar todas las secciones.
class PokemonBasicDetail {
  final Pokemon pokemon;
  final int height;
  final int weight;
  final PokemonStats stats;
  final List<PokemonAbility> abilities;
  final String? shinySpriteUrl;
  final String? shinyArtworkUrl;
  final DateTime updatedAt;

  PokemonBasicDetail({
    required this.pokemon,
    required this.height,
    required this.weight,
    required this.stats,
    required List<PokemonAbility> abilities,
    required this.updatedAt,
    this.shinySpriteUrl,
    this.shinyArtworkUrl,
  }) : abilities = List.unmodifiable(abilities);
}

class PokemonDetailRemoteDataSource {
  final GraphqlClient client;
  final DateTime Function() _now;

  PokemonDetailRemoteDataSource(this.client, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const String basicQuery = r'''
    query PokemonBasicDetail($id: Int!) {
      pokemon(where: {id: {_eq: $id}}) {
        id
        name
        height
        weight

        pokemonspecy {
          id
        }

        pokemontypes(order_by: {slot: asc}) {
          slot
          type {
            id
            name
          }
        }

        pokemonstats {
          base_stat
          stat {
            name
          }
        }

        pokemonabilities(order_by: {slot: asc}) {
          slot
          is_hidden

          ability {
            id
            name

            summaryEs: abilityeffecttexts(
              where: {language_id: {_eq: 7}}
              limit: 1
            ) {
              short_effect
            }

            summaryEn: abilityeffecttexts(
              where: {language_id: {_eq: 9}}
              limit: 1
            ) {
              short_effect
            }
          }
        }

        pokemonsprites {
          sprites
        }
      }
    }
  ''';

  Future<PokemonBasicDetail> fetchBasic(int pokemonId) async {
    if (pokemonId <= 0) {
      throw ArgumentError.value(pokemonId, 'pokemonId');
    }

    final data = await client.query(basicQuery, variables: {'id': pokemonId});

    final rows = _list(data['pokemon'], 'pokemon');

    if (rows.length != 1) {
      throw const InvalidResponseFailure('No se encontro un unico Pokemon.');
    }

    final row = _object(rows.single, 'pokemon');

    final id = _integer(row['id'], 'pokemon.id', minimum: 1);

    if (id != pokemonId) {
      throw const InvalidResponseFailure(
        'El Pokemon recibido no coincide con el solicitado.',
      );
    }

    final species = _object(row['pokemonspecy'], 'pokemonspecy');

    final speciesId = _integer(species['id'], 'pokemonspecy.id', minimum: 1);

    final updatedAt = _now().toUtc();

    final types = _parseTypes(row['pokemontypes']);

    final stats = _parseStats(row['pokemonstats']);

    final abilities = _parseAbilities(row['pokemonabilities']);

    final sprites = _parseSprites(row['pokemonsprites']);

    final other = sprites['other'];

    final artwork = other is Map<String, dynamic>
        ? other['official-artwork']
        : null;

    final artworkMap = artwork is Map<String, dynamic>
        ? artwork
        : <String, dynamic>{};

    return PokemonBasicDetail(
      pokemon: Pokemon(
        id: id,
        nationalDexNumber: speciesId,
        name: _text(row['name'], 'pokemon.name'),
        artworkUrl: _optionalUrl(artworkMap['front_default']),
        spriteUrl: _optionalUrl(sprites['front_default']),
        updatedAt: updatedAt,
        types: types,
      ),
      height: _integer(row['height'], 'pokemon.height'),
      weight: _integer(row['weight'], 'pokemon.weight'),
      stats: stats,
      abilities: abilities,
      shinySpriteUrl: _optionalUrl(sprites['front_shiny']),
      shinyArtworkUrl: _optionalUrl(artworkMap['front_shiny']),
      updatedAt: updatedAt,
    );
  }

  List<PokemonType> _parseTypes(Object? value) {
    final rows = _list(value, 'pokemontypes');

    if (rows.isEmpty || rows.length > 2) {
      throw const InvalidResponseFailure('Cantidad de tipos invalida.');
    }

    final slots = <int>{};
    final ids = <int>{};

    final result = <PokemonType>[];

    for (final value in rows) {
      final row = _object(value, 'pokemon type');

      final type = _object(row['type'], 'type');

      final id = _integer(type['id'], 'type.id', minimum: 1);

      final slot = _integer(row['slot'], 'type.slot', minimum: 1);

      if (slot > 2 || !slots.add(slot) || !ids.add(id)) {
        throw const InvalidResponseFailure('Tipos o posiciones duplicados.');
      }

      result.add(
        PokemonType(id: id, name: _text(type['name'], 'type.name'), slot: slot),
      );
    }

    result.sort((a, b) => a.slot.compareTo(b.slot));

    return List.unmodifiable(result);
  }

  PokemonStats _parseStats(Object? value) {
    final rows = _list(value, 'pokemonstats');

    const requiredStats = {
      'hp',
      'attack',
      'defense',
      'special-attack',
      'special-defense',
      'speed',
    };

    final stats = <String, int>{};

    for (final value in rows) {
      final row = _object(value, 'pokemon stat');

      final stat = _object(row['stat'], 'stat');

      final name = _text(stat['name'], 'stat.name');

      if (!requiredStats.contains(name) || stats.containsKey(name)) {
        throw const InvalidResponseFailure(
          'Estadistica desconocida o duplicada.',
        );
      }

      stats[name] = _integer(row['base_stat'], 'base_stat');
    }

    if (stats.length != requiredStats.length) {
      throw const InvalidResponseFailure(
        'Las seis estadisticas base son obligatorias.',
      );
    }

    return PokemonStats(
      hp: stats['hp']!,
      attack: stats['attack']!,
      defense: stats['defense']!,
      specialAttack: stats['special-attack']!,
      specialDefense: stats['special-defense']!,
      speed: stats['speed']!,
    );
  }

  List<PokemonAbility> _parseAbilities(Object? value) {
    final rows = _list(value, 'pokemonabilities');

    final slots = <int>{};
    final ids = <int>{};
    final result = <PokemonAbility>[];

    for (final value in rows) {
      final row = _object(value, 'pokemon ability');

      final ability = _object(row['ability'], 'ability');

      final id = _integer(ability['id'], 'ability.id', minimum: 1);

      final slot = _integer(row['slot'], 'ability.slot', minimum: 1);

      final hidden = row['is_hidden'];

      if (!slots.add(slot) || !ids.add(id) || hidden is! bool) {
        throw const InvalidResponseFailure('Habilidad invalida o duplicada.');
      }

      final effectSummary =
          _parseSummary(ability['summaryEs']) ??
          _parseSummary(ability['summaryEn']);

      result.add(
        PokemonAbility(
          id: id,
          name: _text(ability['name'], 'ability.name'),
          slot: slot,
          isHidden: hidden,
          effectSummary: effectSummary,
        ),
      );
    }

    result.sort((a, b) => a.slot.compareTo(b.slot));

    return List.unmodifiable(result);
  }

  String? _parseSummary(Object? value) {
    final rows = _list(value, 'ability summaries');

    if (rows.isEmpty) {
      return null;
    }

    final row = _object(rows.first, 'ability summary');

    final text = row['short_effect'];

    if (text == null) {
      return null;
    }

    if (text is! String) {
      throw const InvalidResponseFailure('Descripcion de habilidad invalida.');
    }

    return text.trim().isEmpty ? null : text.trim();
  }

  Map<String, dynamic> _parseSprites(Object? value) {
    final rows = _list(value, 'pokemonsprites');

    if (rows.isEmpty) {
      return {};
    }

    if (rows.length != 1) {
      throw const InvalidResponseFailure(
        'Cantidad de registros de sprites invalida.',
      );
    }

    final row = _object(rows.single, 'pokemon sprites');

    var sprites = row['sprites'];

    if (sprites == null) {
      return {};
    }

    // Admite tanto JSON estructurado como JSON serializado.
    if (sprites is String) {
      try {
        sprites = jsonDecode(sprites);
      } on FormatException {
        throw const InvalidResponseFailure('JSON de sprites invalido.');
      }
    }

    return _object(sprites, 'sprites');
  }

  Map<String, dynamic> _object(Object? value, String field) {
    if (value is! Map<String, dynamic>) {
      throw InvalidResponseFailure('Objeto invalido: $field.');
    }

    return value;
  }

  List<dynamic> _list(Object? value, String field) {
    if (value is! List<dynamic>) {
      throw InvalidResponseFailure('Lista invalida: $field.');
    }

    return value;
  }

  int _integer(Object? value, String field, {int minimum = 0}) {
    if (value is! int || value < minimum) {
      throw InvalidResponseFailure('Numero invalido: $field.');
    }

    return value;
  }

  String _text(Object? value, String field) {
    if (value is! String || value.trim().isEmpty) {
      throw InvalidResponseFailure('Texto invalido: $field.');
    }

    return value.trim();
  }

  String? _optionalUrl(Object? value) {
    if (value == null) {
      return null;
    }

    if (value is! String) {
      throw const InvalidResponseFailure('URL de imagen invalida.');
    }

    if (value.trim().isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(value);

    if (uri == null ||
        !const ['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      throw const InvalidResponseFailure('URL de imagen invalida.');
    }

    return value;
  }
}
