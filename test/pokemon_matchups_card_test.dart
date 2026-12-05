import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/type_matchup.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_matchups_card.dart';

PokemonDetail _detail({
  List<TypeMatchup> matchups = const [],
  List<PokemonEggGroup> eggGroups = const [],
}) {
  final date = DateTime.utc(2026, 12, 4);

  return PokemonDetail(
    pokemon: Pokemon(
      id: 6,
      nationalDexNumber: 6,
      name: 'charizard',
      types: const [],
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
      eggGroups: eggGroups,
    ),
    updatedAt: date,
    abilities: const [],
    evolutions: const [],
    variants: const [],
    moves: const [],
    matchups: matchups,
  );
}

Widget _screen(Widget child) {
  return MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('Presenta todos los multiplicadores no neutrales', (
    tester,
  ) async {
    final detail = _detail(
      matchups: const [
        TypeMatchup(
          attackingType: TypeReference(id: 6, name: 'rock'),
          multiplier: 4,
        ),
        TypeMatchup(
          attackingType: TypeReference(id: 11, name: 'water'),
          multiplier: 2,
        ),
        TypeMatchup(
          attackingType: TypeReference(id: 10, name: 'fire'),
          multiplier: 0.5,
        ),
        TypeMatchup(
          attackingType: TypeReference(id: 12, name: 'grass'),
          multiplier: 0.25,
        ),
        TypeMatchup(
          attackingType: TypeReference(id: 5, name: 'ground'),
          multiplier: 0,
        ),
        TypeMatchup(
          attackingType: TypeReference(id: 1, name: 'normal'),
          multiplier: 1,
        ),
      ],
    );

    await tester.pumpWidget(_screen(PokemonMatchupsCard(detail: detail)));

    expect(find.text('Debilidades'), findsOneWidget);
    expect(find.text('Resistencias'), findsOneWidget);
    expect(find.text('Inmunidades'), findsOneWidget);

    expect(find.text('Roca \u00d74'), findsOneWidget);
    expect(find.text('Agua \u00d72'), findsOneWidget);
    expect(find.text('Fuego \u00d70.5'), findsOneWidget);
    expect(find.text('Planta \u00d70.25'), findsOneWidget);
    expect(find.text('Tierra \u00d70'), findsOneWidget);

    expect(find.text('Normal \u00d71'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Presenta altura peso y grupos huevo', (tester) async {
    final detail = _detail(
      eggGroups: const [
        PokemonEggGroup(id: 1, name: 'monster'),
        PokemonEggGroup(id: 14, name: 'dragon'),
      ],
    );

    await tester.pumpWidget(_screen(PokemonMetadataCard(detail: detail)));

    expect(find.text('1.7 m'), findsOneWidget);
    expect(find.text('90.5 kg'), findsOneWidget);
    expect(find.text('Monstruo'), findsOneWidget);
    expect(find.text('Dragon'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Distingue informacion ausente de inmunidades reales', (
    tester,
  ) async {
    final detail = _detail();

    await tester.pumpWidget(_screen(PokemonMatchupsCard(detail: detail)));

    expect(
      find.text('No hay datos de efectividad disponibles.'),
      findsOneWidget,
    );

    expect(find.text('Ninguna'), findsNothing);

    await tester.pumpWidget(_screen(PokemonMetadataCard(detail: detail)));

    expect(find.text('No hay grupos huevo disponibles.'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
