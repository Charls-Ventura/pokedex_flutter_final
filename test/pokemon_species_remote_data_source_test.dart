import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';
import 'package:pokedex_flutter/features/pokemon/data/remote/pokemon_species_remote_data_source.dart';

final _date = DateTime.utc(2026, 12, 4);

Map<String, dynamic> _member(
  int id,
  String name, {
  int? parentId,
  int? evolutionId,
  String? item,
}) {
  return {
    'id': id,
    'name': name,
    'generation_id': 1,
    'evolution_chain_id': 67,
    'evolves_from_species_id': parentId,
    'is_legendary': false,
    'is_mythical': false,
    'is_baby': false,
    'namesEs': [
      {'genus': 'Pokemon Evolucion'},
    ],
    'namesEn': [],
    'descriptionsEs': [],
    'descriptionsEn': [
      {'flavor_text': 'Example description.\nSecond line.'},
    ],
    'eggGroups': [
      {
        'egggroup': {'id': 5, 'name': 'ground'},
      },
    ],
    'evolutions': [
      if (evolutionId != null)
        {
          'id': evolutionId,
          'evolved_species_id': id,
          'trigger': {'name': 'use-item'},
          'item': {'name': item},
          'needs_overworld_rain': false,
          'turn_upside_down': false,
        },
    ],
  };
}

Map<String, dynamic> _variant(int id, String name, {required bool isDefault}) {
  return {
    'id': id,
    'name': name,
    'is_default': isDefault,
    'sprites': [
      {
        'sprites': {
          'front_default': 'https://example.com/$id.png',
          'front_shiny': 'https://example.com/shiny/$id.png',
          'other': {
            'official-artwork': {
              'front_default': 'https://example.com/artwork/$id.png',
            },
          },
        },
      },
    ],
    'forms': [
      {
        'id': id,
        'pokemon_id': id,
        'name': name,
        'form_name': isDefault ? '' : 'alternate-test',
        'is_default': true,
        'is_mega': false,
        'is_battle_only': false,
        'sprites': [
          {
            'sprites': jsonEncode({
              'front_default': 'https://example.com/form/$id.png',
              'front_shiny': 'https://example.com/form/shiny/$id.png',
            }),
          },
        ],
        'types': [
          {
            'slot': 1,
            'type': {'id': 1, 'name': 'normal'},
          },
        ],
      },
    ],
  };
}

Map<String, dynamic> _fixture() {
  final eevee = _member(133, 'eevee');

  final members = [
    eevee,
    _member(
      134,
      'vaporeon',
      parentId: 133,
      evolutionId: 1,
      item: 'water-stone',
    ),
    _member(
      135,
      'jolteon',
      parentId: 133,
      evolutionId: 2,
      item: 'thunder-stone',
    ),
    _member(136, 'flareon', parentId: 133, evolutionId: 3, item: 'fire-stone'),
  ];

  return {
    'species': [
      {
        ...eevee,
        'chain': {'id': 67, 'members': members},
        'variants': [
          // Variedad sintetica para la prueba.
          _variant(99999, 'eevee-alternate-test', isDefault: false),
          _variant(133, 'eevee', isDefault: true),
        ],
      },
    ],
  };
}

Map<String, dynamic> _root(Map<String, dynamic> fixture) {
  final rows = fixture['species'] as List<dynamic>;

  return rows.single as Map<String, dynamic>;
}

List<dynamic> _members(Map<String, dynamic> fixture) {
  final chain = _root(fixture)['chain'] as Map<String, dynamic>;

  return chain['members'] as List<dynamic>;
}

PokemonSpeciesRemoteDataSource _source(Map<String, dynamic> data) {
  final client = GraphqlClient(
    client: MockClient((request) async {
      expect(request.method, 'POST');

      final body = jsonDecode(request.body) as Map<String, dynamic>;

      expect(body['variables'], {'id': 133});

      expect(body['query'], contains('PokemonSpeciesDetail'));

      return http.Response(
        jsonEncode({'data': data}),
        200,
        headers: {'content-type': 'application/json'},
      );
    }),
  );

  addTearDown(client.dispose);

  return PokemonSpeciesRemoteDataSource(client, now: () => _date);
}

void main() {
  group('GraphQL de especies y evoluciones', () {
    test('Transforma la especie y sus ramas evolutivas', () async {
      final remote = _source(_fixture());

      final result = await remote.fetchSpecies(133, pokemonId: 133);

      expect(result.species.id, 133);
      expect(result.species.name, 'eevee');
      expect(result.species.evolutionChainId, 67);
      expect(result.species.updatedAt, _date);
      expect(result.species.genus, 'Pokemon Evolucion');

      expect(result.species.description, 'Example description. Second line.');

      expect(result.species.eggGroups.single.name, 'ground');

      expect(result.relatedSpecies.map((row) => row.id).toSet(), {
        134,
        135,
        136,
      });

      expect(result.evolutions.length, 3);

      expect(result.evolutions.map((row) => row.from.id).toSet(), {133});

      expect(result.evolutions.map((row) => row.to.id).toSet(), {
        134,
        135,
        136,
      });

      expect(result.evolutions.map((row) => row.item).toSet(), {
        'water-stone',
        'thunder-stone',
        'fire-stone',
      });
    });

    test('Distingue variedades formas tipos e imagenes shiny', () async {
      final remote = _source(_fixture());

      final result = await remote.fetchSpecies(133, pokemonId: 99999);

      expect(result.variants.length, 2);
      expect(result.variants.first.pokemonId, 133);

      final alternate = result.variants.last;

      expect(alternate.pokemonId, 99999);
      expect(alternate.speciesId, 133);
      expect(alternate.isDefault, isFalse);
      expect(alternate.hasShiny, isTrue);

      final form = alternate.forms.single;

      expect(form.pokemonId, 99999);
      expect(form.formName, 'alternate-test');
      expect(form.types.single.name, 'normal');
      expect(form.hasShiny, isTrue);

      expect(form.shinySpriteUrl, 'https://example.com/form/shiny/99999.png');

      expect(() => result.variants.clear(), throwsUnsupportedError);
    });

    test('Rechaza una cadena con especies de origen ausentes', () async {
      final data = _fixture();

      final member = _members(data)[1] as Map<String, dynamic>;

      member['evolves_from_species_id'] = 999;

      final remote = _source(data);

      await expectLater(
        remote.fetchSpecies(133, pokemonId: 133),
        throwsA(isA<InvalidResponseFailure>()),
      );
    });

    test('Rechaza ciclos en la cadena evolutiva', () async {
      final data = _fixture();

      final members = _members(data);

      final first = members[1] as Map<String, dynamic>;

      final second = members[2] as Map<String, dynamic>;

      first['evolves_from_species_id'] = 135;
      second['evolves_from_species_id'] = 134;

      final remote = _source(data);

      await expectLater(
        remote.fetchSpecies(133, pokemonId: 133),
        throwsA(isA<InvalidResponseFailure>()),
      );
    });

    test('Rechaza condiciones evolutivas faltantes', () async {
      final data = _fixture();

      final member = _members(data)[1] as Map<String, dynamic>;

      member['evolutions'] = [];

      final remote = _source(data);

      await expectLater(
        remote.fetchSpecies(133, pokemonId: 133),
        throwsA(isA<InvalidResponseFailure>()),
      );
    });

    test('Rechaza variedades ajenas e identificadores invalidos', () async {
      final remote = _source(_fixture());

      await expectLater(
        remote.fetchSpecies(133, pokemonId: 25),
        throwsA(isA<InvalidResponseFailure>()),
      );

      await expectLater(
        remote.fetchSpecies(0, pokemonId: 133),
        throwsArgumentError,
      );
    });
  });

  // Las pruebas reales se ejecutan exclusivamente
  // cuando se habilitan mediante una variable de entorno.
  if (Platform.environment['POKEDEX_LIVE_TEST'] == '1') {
    group('PokeAPI real', () {
      test('Eevee conserva sus ramas evolutivas', () async {
        final client = GraphqlClient(timeout: const Duration(seconds: 45));

        addTearDown(client.dispose);

        final remote = PokemonSpeciesRemoteDataSource(client);

        final result = await remote.fetchSpecies(133, pokemonId: 133);

        expect(result.species.name, 'eevee');

        final targets = result.evolutions
            .where((row) => row.from.id == 133)
            .map((row) => row.to.name)
            .toSet();

        expect(
          targets,
          containsAll([
            'vaporeon',
            'jolteon',
            'flareon',
            'espeon',
            'umbreon',
            'leafeon',
            'glaceon',
            'sylveon',
          ]),
        );

        debugPrint('Especie: ${result.species.name}');
        debugPrint('Evoluciones: $targets');
        debugPrint('Grupos huevo: ${result.species.eggGroups.length}');
      });

      test('Raichu contiene la variedad de Alola', () async {
        final client = GraphqlClient(timeout: const Duration(seconds: 45));

        addTearDown(client.dispose);

        final remote = PokemonSpeciesRemoteDataSource(client);

        final result = await remote.fetchSpecies(26, pokemonId: 10100);

        expect(result.species.name, 'raichu');

        final alola = result.variants.singleWhere(
          (row) => row.pokemonId == 10100,
        );

        expect(alola.name, 'raichu-alola');
        expect(alola.isDefault, isFalse);
        expect(alola.forms, isNotEmpty);

        debugPrint('Especie: ${result.species.name}');
        debugPrint('Variedades: ${result.variants.map((row) => row.name)}');
        debugPrint('Formas Alola: ${alola.forms.length}');
      });
    });
  }
}
