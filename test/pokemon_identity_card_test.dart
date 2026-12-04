import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_identity_card.dart';

const _artwork = 'https://example.com/artwork.png';
const _sprite = 'https://example.com/sprite.png';
const _shinyArtwork = 'https://example.com/shiny-artwork.png';
const _shinySprite = 'https://example.com/shiny-sprite.png';

PokemonDetail _detail({
  String name = 'charizard',
  String? artwork = _artwork,
  String? sprite = _sprite,
  String? shinyArtwork = _shinyArtwork,
  String? shinySprite = _shinySprite,
}) {
  final date = DateTime.utc(2026, 12, 4);

  return PokemonDetail(
    pokemon: Pokemon(
      id: 6,
      nationalDexNumber: 6,
      name: name,
      artworkUrl: artwork,
      spriteUrl: sprite,
      types: const [
        PokemonType(id: 10, name: 'fire', slot: 1),
        PokemonType(id: 3, name: 'flying', slot: 2),
      ],
      updatedAt: date,
    ),
    height: 17,
    weight: 905,
    stats: const PokemonStats(
      hp: 78,
      attack: 84,
      defense: 78,
      specialAttack: 109,
      specialDefense: 85,
      speed: 100,
    ),
    species: PokemonSpeciesInfo(
      id: 6,
      name: 'charizard',
      isLegendary: false,
      isMythical: false,
      isBaby: false,
      updatedAt: date,
      eggGroups: const [],
    ),
    updatedAt: date,
    shinyArtworkUrl: shinyArtwork,
    shinySpriteUrl: shinySprite,
    abilities: const [],
    evolutions: const [],
    variants: const [],
    moves: const [],
    matchups: const [],
  );
}

Widget _imageLoader(BuildContext context, String url, WidgetBuilder onError) {
  return Center(child: Text(url));
}

Widget _screen(PokemonDetail detail, {PokemonImageLoader? loader}) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: PokemonIdentityCard(
          detail: detail,
          imageLoader: loader ?? _imageLoader,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('Muestra identidad y ambos tipos', (tester) async {
    await tester.pumpWidget(_screen(_detail()));

    expect(find.text('Charizard'), findsOneWidget);
    expect(find.text('#0006'), findsOneWidget);
    expect(find.text('Fuego'), findsOneWidget);
    expect(find.text('Volador'), findsOneWidget);

    expect(formatPokemonName('raichu-alola'), 'Raichu Alola');

    expect(pokemonTypeLabel('electric'), 'El\u00e9ctrico');
  });

  testWidgets('Prioriza artwork y usa sprite cuando no existe', (tester) async {
    await tester.pumpWidget(_screen(_detail()));

    expect(find.text(_artwork), findsOneWidget);
    expect(find.text(_sprite), findsNothing);

    await tester.pumpWidget(_screen(_detail(artwork: null)));

    expect(find.text(_artwork), findsNothing);
    expect(find.text(_sprite), findsOneWidget);

    expect(
      pokemonArtworkUrls(
        _detail(artwork: _sprite, sprite: _sprite),
        shiny: false,
      ),
      [_sprite],
    );
  });

  testWidgets('Usa sprite si falla la imagen oficial', (tester) async {
    final attempts = <String>[];

    await tester.pumpWidget(
      _screen(
        _detail(),
        loader: (context, url, onError) {
          attempts.add(url);

          if (url == _artwork) {
            return onError(context);
          }

          return Text(url);
        },
      ),
    );

    expect(attempts, [_artwork, _sprite]);
    expect(find.text(_sprite), findsOneWidget);
    expect(find.text(_artwork), findsNothing);
  });

  testWidgets('Alterna imagen normal y shiny con respaldo propio', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(
        _detail(),
        loader: (context, url, onError) {
          if (url == _shinyArtwork) {
            return onError(context);
          }

          return Text(url);
        },
      ),
    );

    expect(find.text(_artwork), findsOneWidget);
    expect(find.text(_shinySprite), findsNothing);

    await tester.tap(find.text('Shiny'));
    await tester.pumpAndSettle();

    expect(find.text(_artwork), findsNothing);
    expect(find.text(_shinySprite), findsOneWidget);

    await tester.tap(find.text('Normal'));
    await tester.pumpAndSettle();

    expect(find.text(_artwork), findsOneWidget);
    expect(find.text(_shinySprite), findsNothing);
  });

  testWidgets('Muestra respaldo y oculta selector si faltan imagenes', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(
        _detail(
          artwork: null,
          sprite: null,
          shinyArtwork: null,
          shinySprite: null,
        ),
      ),
    );

    expect(find.text('Imagen no disponible'), findsOneWidget);

    expect(find.text('Shiny'), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.text('Charizard'), findsOneWidget);
  });
}
