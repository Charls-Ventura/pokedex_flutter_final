import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_flutter/features/trivia/presentation/pages/trivia_page.dart';

class _Catalog implements PokemonRepository {
  final pokemons = List.generate(
    4,
    (index) => Pokemon(
      id: index + 1,
      nationalDexNumber: index + 1,
      name: 'pokemon-${index + 1}',
      artworkUrl: 'https://example.org/$index.png',
      types: const [],
      updatedAt: DateTime.utc(2026),
    ),
  );

  @override
  Stream<List<Pokemon>> watchCatalog({
    required int limit,
    required int offset,
  }) => Stream.value(pokemons);

  @override
  Stream<Pokemon?> watchById(int id) => Stream.value(null);
}

void main() {
  testWidgets('Trivia bilingüe explica el umbral con texto al 200 %', (
    tester,
  ) async {
    final repository = _Catalog();
    tester.view
      ..physicalSize = const Size(390, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: TriviaPage(
            pokemonRepository: repository,
            language: TriviaLanguage.english,
            loadImages: (_, _) async => {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('POKÉMON TRIVIA'), findsOneWidget);
    final start = find.byKey(const ValueKey('trivia-start'));
    await tester.drag(find.byType(ListView), const Offset(0, -520));
    await tester.pumpAndSettle();
    expect(start.hitTestable(), findsOneWidget);
    await tester.tap(start);
    await tester.pumpAndSettle();

    expect(find.textContaining('0 silhouettes are available'), findsOneWidget);
    expect(find.byKey(const ValueKey('trivia-game')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
