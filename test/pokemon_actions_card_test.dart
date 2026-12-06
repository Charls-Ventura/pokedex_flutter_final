import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/features/favorites/domain/entities/favorite.dart';
import 'package:pokedex_flutter/features/favorites/domain/repositories/favorite_repository.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_actions_card.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_share_card.dart';

class _FavoriteRepository implements FavoriteRepository {
  final changes = StreamController<List<Favorite>>.broadcast();

  final favorites = <Favorite>[];

  @override
  Stream<List<Favorite>> watchFavorites() {
    return changes.stream;
  }

  void emit() {
    changes.add(List.of(favorites));
  }

  @override
  Future<void> addFavorite(int pokemonId) async {
    favorites.add(
      Favorite(pokemonId: pokemonId, createdAt: DateTime.utc(2026, 12, 4)),
    );

    emit();
  }

  @override
  Future<void> removeFavorite(int pokemonId) async {
    favorites.removeWhere((favorite) => favorite.pokemonId == pokemonId);

    emit();
  }
}

PokemonDetail _detail({bool includeGames = true}) {
  final date = DateTime.utc(2026, 12, 4);

  return PokemonDetail(
    pokemon: Pokemon(
      id: 25,
      nationalDexNumber: 25,
      name: 'pikachu',
      types: const [PokemonType(id: 13, name: 'electric', slot: 1)],
      updatedAt: date,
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
    species: PokemonSpeciesInfo(
      id: 25,
      name: 'pikachu',
      isLegendary: false,
      isMythical: false,
      isBaby: false,
      updatedAt: date,
      eggGroups: const [],
    ),
    updatedAt: date,
    abilities: const [],
    evolutions: const [],
    variants: const [],
    matchups: const [],
    moves: [
      if (includeGames)
        const PokemonMove(
          id: 84,
          name: 'thunder-shock',
          versionGroup: PokemonVersionGroup(
            id: 25,
            name: 'scarlet-violet',
            sortOrder: 25,
          ),
          learnMethodId: 1,
          learnMethod: 'level-up',
          levelLearned: 1,
          power: 40,
          pp: 30,
          accuracy: 100,
        ),
    ],
  );
}

Widget _screen(PokemonActionsCard card) {
  return MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: card)),
  );
}

void main() {
  testWidgets('Agrega y elimina favoritos mediante el repositorio', (
    tester,
  ) async {
    final repository = _FavoriteRepository();

    addTearDown(repository.changes.close);

    await tester.pumpWidget(
      _screen(
        PokemonActionsCard(
          detail: _detail(),
          favoriteRepository: repository,
          onOpenGames: () {},
        ),
      ),
    );

    repository.emit();

    await tester.pumpAndSettle();

    final button = find.byKey(const ValueKey('toggle-pokemon-favorite'));

    expect(find.text('Favorito'), findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(repository.favorites.single.pokemonId, 25);
    expect(find.text('Quitar favorito'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(repository.favorites, isEmpty);
    expect(find.text('Favorito'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Comparte informacion del Pokemon seleccionado', (tester) async {
    String? sharedText;

    await tester.pumpWidget(
      _screen(
        PokemonActionsCard(
          detail: _detail(),
          onOpenGames: () {},
          shareAction: (text) async {
            sharedText = text;
            return true;
          },
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('share-pokemon')));

    await tester.pumpAndSettle();

    expect(sharedText, contains('Pikachu #025'));
    expect(sharedText, contains('Altura: 0.4 m'));
    expect(sharedText, contains('Peso: 6.0 kg'));
    expect(sharedText, contains('320'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Genera una tarjeta PNG sin conexión ni imagen remota', (
    tester,
  ) async {
    final bytes = await tester.runAsync(
      () => renderPokemonShareCard(_detail()),
    );

    expect(bytes, isNotNull);
    expect(bytes!.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
  });

  testWidgets('Permite acceder a los juegos y movimientos', (tester) async {
    var opened = false;

    await tester.pumpWidget(
      _screen(
        PokemonActionsCard(detail: _detail(), onOpenGames: () => opened = true),
      ),
    );

    expect(find.text('Scarlet Violet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('open-pokemon-games')));

    await tester.pumpAndSettle();

    expect(opened, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('No inventa juegos cuando no hay datos disponibles', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(
        PokemonActionsCard(
          detail: _detail(includeGames: false),
          onOpenGames: () {},
        ),
      ),
    );

    expect(
      find.text('No hay versiones de juegos disponibles.'),
      findsOneWidget,
    );

    expect(find.byKey(const ValueKey('open-pokemon-games')), findsNothing);

    expect(tester.takeException(), isNull);
  });
}
