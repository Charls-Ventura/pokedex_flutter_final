import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_variants_card.dart';

PokemonDetail _createDetail() {
  final now = DateTime.utc(2026, 12, 7);

  return PokemonDetail(
    pokemon: Pokemon(
      id: 6,
      nationalDexNumber: 6,
      name: 'charizard',
      types: const [],
      updatedAt: now,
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
      updatedAt: now,
      eggGroups: const [],
    ),
    updatedAt: now,
    abilities: const [],
    evolutions: const [],
    moves: const [],
    matchups: const [],
    variants: [
      PokemonVariant(
        pokemonId: 6,
        speciesId: 6,
        name: 'charizard',
        isDefault: true,
        forms: [
          PokemonFormInfo(
            id: 6,
            pokemonId: 6,
            name: 'charizard',
            isDefault: true,
            isMega: false,
            isBattleOnly: false,
            types: const [PokemonType(id: 10, name: 'fire', slot: 1)],
          ),
        ],
      ),
      PokemonVariant(
        pokemonId: 90001,
        speciesId: 6,
        name: 'charizard-mega-x',
        isDefault: false,
        forms: [
          PokemonFormInfo(
            id: 90001,
            pokemonId: 90001,
            name: 'charizard-mega-x',
            formName: 'mega-x',
            isDefault: true,
            isMega: true,
            isBattleOnly: true,
            types: const [
              PokemonType(id: 10, name: 'fire', slot: 1),
              PokemonType(id: 16, name: 'dragon', slot: 2),
            ],
          ),
        ],
      ),
      PokemonVariant(
        pokemonId: 90002,
        speciesId: 6,
        name: 'charizard-gmax',
        isDefault: false,
        forms: [
          PokemonFormInfo(
            id: 90002,
            pokemonId: 90002,
            name: 'charizard-gmax',
            formName: 'gmax',
            isDefault: true,
            isMega: false,
            isBattleOnly: true,
            types: const [],
          ),
        ],
      ),
    ],
  );
}

Widget _buildTestApp(ValueChanged<PokemonVariant> onSelected) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: PokemonVariantsCard(
          detail: _createDetail(),
          onVariantSelected: onSelected,
        ),
      ),
    ),
  );
}

void main() {
  group('Formas especiales Pokémon', () {
    testWidgets('Muestra Mega Evoluciones y Gigamax disponibles', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp((_) {}));

      expect(find.text('MEGA EVOLUCIONES'), findsOneWidget);

      expect(find.text('GIGAMAX'), findsOneWidget);

      expect(find.byKey(const ValueKey('special-mega-90001')), findsOneWidget);

      expect(find.byKey(const ValueKey('special-gmax-90002')), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Permite seleccionar una Mega Evolución', (tester) async {
      PokemonVariant? selected;

      await tester.pumpWidget(
        _buildTestApp((variant) {
          selected = variant;
        }),
      );

      final button = find.byKey(const ValueKey('special-mega-90001'));

      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();

      expect(selected?.pokemonId, 90001);
      expect(selected?.name, 'charizard-mega-x');
      expect(tester.takeException(), isNull);
    });

    testWidgets('Permite seleccionar una forma Gigamax', (tester) async {
      PokemonVariant? selected;

      await tester.pumpWidget(
        _buildTestApp((variant) {
          selected = variant;
        }),
      );

      final button = find.byKey(const ValueKey('special-gmax-90002'));

      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();

      expect(selected?.pokemonId, 90002);
      expect(selected?.name, 'charizard-gmax');
      expect(tester.takeException(), isNull);
    });
  });
}
