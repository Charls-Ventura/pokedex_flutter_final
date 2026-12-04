import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';
import 'package:pokedex_flutter/features/pokemon/data/remote/pokemon_detail_remote_data_source.dart';

final _date = DateTime.utc(2026, 12, 4);

Map<String, dynamic> _fixture({
  int id = 25,
  bool missingStat = false,
  bool duplicateStat = false,
  bool invalidAbility = false,
  bool serializedSprites = false,
  bool noSprites = false,
}) {
  final sprites = {
    'front_default': 'https://example.com/pikachu.png',
    'front_shiny': 'https://example.com/pikachu-shiny.png',
    'other': {
      'official-artwork': {
        'front_default': 'https://example.com/artwork/25.png',
        'front_shiny': 'https://example.com/artwork/shiny/25.png',
      },
    },
  };

  return {
    'pokemon': [
      {
        'id': id,
        'name': 'pikachu',
        'height': 4,
        'weight': 60,
        'pokemonspecy': {'id': 25},
        'pokemontypes': [
          {
            'slot': 1,
            'type': {'id': 13, 'name': 'electric'},
          },
        ],
        'pokemonstats': [
          {
            'base_stat': 35,
            'stat': {'name': 'hp'},
          },
          {
            'base_stat': 55,
            'stat': {'name': 'attack'},
          },
          {
            'base_stat': 40,
            'stat': {'name': 'defense'},
          },
          {
            'base_stat': 50,
            'stat': {'name': 'special-attack'},
          },
          {
            'base_stat': 50,
            'stat': {'name': 'special-defense'},
          },
          if (!missingStat)
            {
              'base_stat': 90,
              'stat': {'name': 'speed'},
            },
          if (duplicateStat)
            {
              'base_stat': 35,
              'stat': {'name': 'hp'},
            },
        ],
        'pokemonabilities': [
          {
            'slot': 3,
            'is_hidden': invalidAbility ? 'true' : true,
            'ability': {
              'id': 31,
              'name': 'lightning-rod',
              'summaryEs': [],
              'summaryEn': [
                {'short_effect': 'Draws Electric-type moves.'},
              ],
            },
          },
          {
            'slot': 1,
            'is_hidden': false,
            'ability': {
              'id': 9,
              'name': 'static',
              'summaryEs': [
                {'short_effect': 'Puede paralizar por contacto.'},
              ],
              'summaryEn': [
                {'short_effect': 'May cause paralysis.'},
              ],
            },
          },
        ],
        'pokemonsprites': [
          if (!noSprites)
            {'sprites': serializedSprites ? jsonEncode(sprites) : sprites},
        ],
      },
    ],
  };
}

PokemonDetailRemoteDataSource _source(Map<String, dynamic> data) {
  final httpClient = MockClient((request) async {
    expect(request.method, 'POST');

    final body = jsonDecode(request.body) as Map<String, dynamic>;

    expect(body['variables'], {'id': 25});

    expect(body['query'], contains('PokemonBasicDetail'));

    return http.Response(
      jsonEncode({'data': data}),
      200,
      headers: {'content-type': 'application/json'},
    );
  });

  final client = GraphqlClient(client: httpClient);

  addTearDown(client.dispose);

  return PokemonDetailRemoteDataSource(client, now: () => _date);
}

void main() {
  group('GraphQL de detalle basico', () {
    test('Transforma Pokemon, estadisticas, habilidades y sprites', () async {
      final remote = _source(_fixture());

      final detail = await remote.fetchBasic(25);

      expect(detail.pokemon.id, 25);

      expect(detail.pokemon.nationalDexNumber, 25);

      expect(detail.pokemon.name, 'pikachu');

      expect(detail.pokemon.types.single.name, 'electric');

      expect(detail.height, 4);
      expect(detail.weight, 60);

      expect(detail.stats.hp, 35);
      expect(detail.stats.speed, 90);
      expect(detail.stats.total, 320);

      expect(detail.abilities.map((ability) => ability.id).toList(), [9, 31]);

      expect(
        detail.abilities.first.effectSummary,
        'Puede paralizar por contacto.',
      );

      expect(detail.abilities.last.effectSummary, 'Draws Electric-type moves.');

      expect(detail.abilities.last.isHidden, isTrue);

      expect(detail.pokemon.artworkUrl, 'https://example.com/artwork/25.png');

      expect(detail.pokemon.spriteUrl, 'https://example.com/pikachu.png');

      expect(
        detail.shinyArtworkUrl,
        'https://example.com/artwork/shiny/25.png',
      );

      expect(detail.shinySpriteUrl, 'https://example.com/pikachu-shiny.png');

      expect(detail.updatedAt, _date);

      expect(() => detail.abilities.clear(), throwsA(isA<UnsupportedError>()));
    });

    test('Admite sprites como JSON serializado', () async {
      final remote = _source(_fixture(serializedSprites: true));

      final detail = await remote.fetchBasic(25);

      expect(detail.shinySpriteUrl, 'https://example.com/pikachu-shiny.png');

      expect(detail.pokemon.artworkUrl, 'https://example.com/artwork/25.png');
    });

    test('Admite ausencia de recursos graficos', () async {
      final remote = _source(_fixture(noSprites: true));

      final detail = await remote.fetchBasic(25);

      expect(detail.pokemon.spriteUrl, isNull);
      expect(detail.pokemon.artworkUrl, isNull);
      expect(detail.shinySpriteUrl, isNull);
      expect(detail.shinyArtworkUrl, isNull);
      expect(detail.stats.total, 320);
    });

    test('Rechaza una respuesta con estadisticas incompletas', () async {
      final remote = _source(_fixture(missingStat: true));

      await expectLater(
        remote.fetchBasic(25),
        throwsA(isA<InvalidResponseFailure>()),
      );
    });

    test('Rechaza estadisticas duplicadas', () async {
      final remote = _source(_fixture(duplicateStat: true));

      await expectLater(
        remote.fetchBasic(25),
        throwsA(isA<InvalidResponseFailure>()),
      );
    });

    test('Rechaza habilidades con datos invalidos', () async {
      final remote = _source(_fixture(invalidAbility: true));

      await expectLater(
        remote.fetchBasic(25),
        throwsA(isA<InvalidResponseFailure>()),
      );
    });

    test('Rechaza un Pokemon diferente al solicitado', () async {
      final remote = _source(_fixture(id: 26));

      await expectLater(
        remote.fetchBasic(25),
        throwsA(isA<InvalidResponseFailure>()),
      );
    });

    test('Rechaza resultados vacios e identificadores invalidos', () async {
      final remote = _source({'pokemon': []});

      await expectLater(
        remote.fetchBasic(25),
        throwsA(isA<InvalidResponseFailure>()),
      );

      await expectLater(remote.fetchBasic(0), throwsArgumentError);
    });
  });
}
