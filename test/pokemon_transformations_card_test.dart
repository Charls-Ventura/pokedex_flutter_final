import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_transformations_card.dart';

PokemonVariant _variant({
  required int id,
  required String name,
  bool isMega = false,
}) {
  return PokemonVariant(
    pokemonId: id,
    speciesId: 6,
    name: name,
    isDefault: false,
    forms: [
      PokemonFormInfo(
        id: id,
        pokemonId: id,
        name: name,
        isDefault: true,
        isMega: isMega,
        isBattleOnly: true,
        types: const [],
      ),
    ],
  );
}

Widget _app({
  required List<PokemonVariant> variants,
  required ValueChanged<PokemonVariant> onSelected,
}) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: PokemonTransformationsCard(
          variants: variants,
          onVariantSelected: onSelected,
        ),
      ),
    ),
  );
}

void main() {
  group('Transformaciones en Evoluciones', () {
    testWidgets('Muestra Mega Evolución y Gigamax con botón Ver', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          variants: [
            _variant(id: 10034, name: 'charizard-mega-x', isMega: true),
            _variant(id: 10196, name: 'charizard-gmax'),
          ],
          onSelected: (_) {},
        ),
      );

      expect(find.text('MEGA EVOLUCIÓN'), findsOneWidget);

      expect(find.text('DINAMAX / GIGAMAX'), findsOneWidget);

      expect(
        find.byKey(const ValueKey('transformation-view-10034')),
        findsOneWidget,
      );

      expect(
        find.byKey(const ValueKey('transformation-view-10196')),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('El botón Ver entrega la variante seleccionada', (
      tester,
    ) async {
      PokemonVariant? selected;

      await tester.pumpWidget(
        _app(
          variants: [
            _variant(id: 10034, name: 'charizard-mega-x', isMega: true),
          ],
          onSelected: (variant) {
            selected = variant;
          },
        ),
      );

      final button = find.byKey(const ValueKey('transformation-view-10034'));

      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();

      expect(selected?.pokemonId, 10034);
      expect(selected?.name, 'charizard-mega-x');
      expect(tester.takeException(), isNull);
    });

    testWidgets('No muestra transformaciones inexistentes', (tester) async {
      await tester.pumpWidget(
        _app(
          variants: [_variant(id: 6, name: 'charizard')],
          onSelected: (_) {},
        ),
      );

      expect(find.text('TRANSFORMACIONES ESPECIALES'), findsNothing);

      expect(find.text('MEGA EVOLUCIÓN'), findsNothing);

      expect(find.text('DINAMAX / GIGAMAX'), findsNothing);
    });
  });
}
