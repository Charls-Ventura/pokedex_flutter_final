import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_variants_card.dart';

PokemonDetail _detail({List<PokemonVariant> variants = const [], int id = 26}) {
  final date = DateTime.utc(2026, 12, 4);

  return PokemonDetail(
    pokemon: Pokemon(
      id: id,
      nationalDexNumber: 26,
      name: id == 26 ? 'raichu' : 'raichu-alola',
      types: const [],
      updatedAt: date,
    ),
    height: 8,
    weight: 300,
    stats: const PokemonStats(
      hp: 60,
      attack: 90,
      defense: 55,
      specialAttack: 90,
      specialDefense: 80,
      speed: 110,
    ),
    species: PokemonSpeciesInfo(
      id: 26,
      name: 'raichu',
      isLegendary: false,
      isMythical: false,
      isBaby: false,
      updatedAt: date,
      eggGroups: const [],
    ),
    updatedAt: date,
    abilities: const [],
    evolutions: const [],
    variants: variants,
    moves: const [],
    matchups: const [],
  );
}

List<PokemonVariant> _variants() {
  return [
    PokemonVariant(
      pokemonId: 26,
      speciesId: 26,
      name: 'raichu',
      isDefault: true,
      forms: [
        PokemonFormInfo(
          id: 26,
          pokemonId: 26,
          name: 'raichu',
          formName: 'standard',
          isDefault: true,
          isMega: false,
          isBattleOnly: false,
          types: const [PokemonType(id: 13, name: 'electric', slot: 1)],
        ),
        PokemonFormInfo(
          id: 50001,
          pokemonId: 26,
          name: 'raichu-test-form',
          formName: 'test-form',
          isDefault: false,
          isMega: false,
          isBattleOnly: true,
          types: const [PokemonType(id: 14, name: 'psychic', slot: 1)],
        ),
      ],
    ),
    PokemonVariant(
      pokemonId: 10100,
      speciesId: 26,
      name: 'raichu-alola',
      isDefault: false,
      forms: const [],
    ),
  ];
}

Widget _screen(PokemonDetail detail, ValueChanged<PokemonVariant> callback) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: PokemonVariantsCard(detail: detail, onVariantSelected: callback),
      ),
    ),
  );
}

void main() {
  testWidgets('Selecciona una variante por su ID Pokemon', (tester) async {
    PokemonVariant? selected;

    await tester.pumpWidget(
      _screen(_detail(variants: _variants()), (variant) => selected = variant),
    );

    expect(find.text('Raichu'), findsOneWidget);
    expect(find.text('Raichu Alola'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('variant-10100')));

    await tester.pump();

    expect(selected?.pokemonId, 10100);
    expect(selected?.speciesId, 26);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Identifica la variante actualmente seleccionada', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(_detail(id: 10100, variants: _variants()), (_) {}),
    );

    final chip = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('variant-10100')),
    );

    expect(chip.selected, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Permite cambiar la forma visual local', (tester) async {
    await tester.pumpWidget(_screen(_detail(variants: _variants()), (_) {}));

    final selector = find.byKey(const ValueKey('pokemon-form-selector'));

    expect(selector, findsOneWidget);

    await tester.ensureVisible(selector);
    await tester.tap(selector);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Test Form').last);
    await tester.pumpAndSettle();

    expect(find.text('Solo combate'), findsOneWidget);
    expect(find.text('Ps\u00edquico'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Presenta un estado seguro sin variantes', (tester) async {
    await tester.pumpWidget(_screen(_detail(), (_) {}));

    expect(find.text('No hay otras variantes registradas.'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
