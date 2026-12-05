import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_evolution_card.dart';

const _bulbasaur = SpeciesReference(id: 1, name: 'bulbasaur');

const _ivysaur = SpeciesReference(id: 2, name: 'ivysaur');

const _venusaur = SpeciesReference(id: 3, name: 'venusaur');

const _eevee = SpeciesReference(id: 133, name: 'eevee');

const _vaporeon = SpeciesReference(id: 134, name: 'vaporeon');

const _jolteon = SpeciesReference(id: 135, name: 'jolteon');

const _flareon = SpeciesReference(id: 136, name: 'flareon');

const _umbreon = SpeciesReference(id: 197, name: 'umbreon');

PokemonSpeciesInfo _species(SpeciesReference reference) {
  return PokemonSpeciesInfo(
    id: reference.id,
    name: reference.name,
    isLegendary: false,
    isMythical: false,
    isBaby: false,
    updatedAt: DateTime.utc(2026, 12, 4),
    eggGroups: const [],
  );
}

Widget _screen({
  required SpeciesReference current,
  required List<PokemonEvolution> evolutions,
}) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: PokemonEvolutionCard(
          species: _species(current),
          evolutions: evolutions,
          imageBuilder: (context, species) {
            return const Icon(Icons.catching_pokemon);
          },
        ),
      ),
    ),
  );
}

void main() {
  group('Condiciones de evolucion', () {
    test('Formatea condiciones de nivel y objeto', () {
      const levelEvolution = PokemonEvolution(
        id: 1,
        from: _bulbasaur,
        to: _ivysaur,
        trigger: 'level-up',
        minimumLevel: 16,
      );

      const stoneEvolution = PokemonEvolution(
        id: 2,
        from: _eevee,
        to: _vaporeon,
        trigger: 'use-item',
        item: 'water-stone',
      );

      expect(formatEvolutionConditions(levelEvolution), 'Nivel 16');

      expect(formatEvolutionConditions(stoneEvolution), 'Objeto: Water Stone');

      expect(formatEvolutionTrigger('trade'), 'Intercambio');
    });

    test('Conserva condiciones multiples y especiales', () {
      const friendshipEvolution = PokemonEvolution(
        id: 3,
        from: _eevee,
        to: _umbreon,
        trigger: 'level-up',
        minimumHappiness: 160,
        timeOfDay: 'night',
      );

      final friendship = formatEvolutionConditions(friendshipEvolution);

      expect(friendship, contains('Amistad minima: 160'));

      expect(friendship, contains('Durante la noche'));

      const specialEvolution = PokemonEvolution(
        id: 4,
        from: SpeciesReference(id: 686, name: 'inkay'),
        to: SpeciesReference(id: 687, name: 'malamar'),
        trigger: 'level-up',
        minimumLevel: 30,
        turnUpsideDown: true,
      );

      final special = formatEvolutionConditions(specialEvolution);

      expect(special, contains('Nivel 30'));

      expect(special, contains('Dispositivo invertido'));

      const tradeEvolution = PokemonEvolution(
        id: 5,
        from: SpeciesReference(id: 95, name: 'onix'),
        to: SpeciesReference(id: 208, name: 'steelix'),
        trigger: 'trade',
        heldItem: 'metal-coat',
      );

      final trade = formatEvolutionConditions(tradeEvolution);

      expect(trade, contains('Intercambio'));

      expect(trade, contains('Objeto equipado: Metal Coat'));
    });
  });

  group('Arbol de evoluciones', () {
    testWidgets('Presenta una cadena lineal ordenada', (tester) async {
      await tester.pumpWidget(
        _screen(
          current: _ivysaur,
          evolutions: const [
            PokemonEvolution(
              id: 2,
              from: _ivysaur,
              to: _venusaur,
              trigger: 'level-up',
              minimumLevel: 32,
            ),
            PokemonEvolution(
              id: 1,
              from: _bulbasaur,
              to: _ivysaur,
              trigger: 'level-up',
              minimumLevel: 16,
            ),
          ],
        ),
      );

      expect(find.text('Bulbasaur'), findsOneWidget);
      expect(find.text('Ivysaur'), findsOneWidget);
      expect(find.text('Venusaur'), findsOneWidget);

      expect(find.text('Nivel 16'), findsOneWidget);
      expect(find.text('Nivel 32'), findsOneWidget);

      expect(find.text('Actual'), findsOneWidget);

      final first = tester.getTopLeft(
        find.byKey(const ValueKey('evolution-node-1')),
      );

      final second = tester.getTopLeft(
        find.byKey(const ValueKey('evolution-node-2')),
      );

      final third = tester.getTopLeft(
        find.byKey(const ValueKey('evolution-node-3')),
      );

      expect(first.dx, lessThan(second.dx));
      expect(second.dx, lessThan(third.dx));

      expect(find.byIcon(Icons.arrow_forward), findsNWidgets(2));

      for (final id in [1, 2, 3]) {
        expect(find.byKey(ValueKey('evolution-image-$id')), findsOneWidget);
      }
    });

    testWidgets('Presenta ramas distintas desde la misma especie', (
      tester,
    ) async {
      await tester.pumpWidget(
        _screen(
          current: _eevee,
          evolutions: const [
            PokemonEvolution(
              id: 1,
              from: _eevee,
              to: _vaporeon,
              trigger: 'use-item',
              item: 'water-stone',
            ),
            PokemonEvolution(
              id: 2,
              from: _eevee,
              to: _jolteon,
              trigger: 'use-item',
              item: 'thunder-stone',
            ),
            PokemonEvolution(
              id: 3,
              from: _eevee,
              to: _flareon,
              trigger: 'use-item',
              item: 'fire-stone',
            ),
          ],
        ),
      );

      expect(find.text('Eevee'), findsOneWidget);
      expect(find.text('Vaporeon'), findsOneWidget);
      expect(find.text('Jolteon'), findsOneWidget);
      expect(find.text('Flareon'), findsOneWidget);

      expect(find.text('Objeto: Water Stone'), findsOneWidget);

      expect(find.text('Objeto: Thunder Stone'), findsOneWidget);

      expect(find.text('Objeto: Fire Stone'), findsOneWidget);

      final vaporeon = tester.getTopLeft(
        find.byKey(const ValueKey('evolution-node-134')),
      );

      final jolteon = tester.getTopLeft(
        find.byKey(const ValueKey('evolution-node-135')),
      );

      final flareon = tester.getTopLeft(
        find.byKey(const ValueKey('evolution-node-136')),
      );

      expect(vaporeon.dx, jolteon.dx);
      expect(jolteon.dx, flareon.dx);
    });

    testWidgets('Agrupa condiciones alternativas sin duplicar especies', (
      tester,
    ) async {
      await tester.pumpWidget(
        _screen(
          current: _eevee,
          evolutions: const [
            PokemonEvolution(
              id: 1,
              from: _eevee,
              to: _umbreon,
              trigger: 'level-up',
              minimumHappiness: 160,
              timeOfDay: 'night',
            ),
            PokemonEvolution(
              id: 2,
              from: _eevee,
              to: _umbreon,
              trigger: 'level-up',
              minimumHappiness: 220,
              timeOfDay: 'night',
            ),
          ],
        ),
      );

      expect(find.text('Eevee'), findsOneWidget);
      expect(find.text('Umbreon'), findsOneWidget);
      expect(find.text('O bien:'), findsOneWidget);

      expect(find.textContaining('Amistad minima: 160'), findsOneWidget);

      expect(find.textContaining('Amistad minima: 220'), findsOneWidget);
    });

    testWidgets('Muestra No evoluciona cuando no existen relaciones', (
      tester,
    ) async {
      await tester.pumpWidget(
        _screen(
          current: const SpeciesReference(id: 150, name: 'mewtwo'),
          evolutions: const [],
        ),
      );

      expect(find.text('Mewtwo'), findsOneWidget);
      expect(find.text('No evoluciona'), findsOneWidget);
      expect(find.text('Actual'), findsOneWidget);
    });

    testWidgets('Evita recursion infinita en una cadena ciclica', (
      tester,
    ) async {
      await tester.pumpWidget(
        _screen(
          current: _bulbasaur,
          evolutions: const [
            PokemonEvolution(
              id: 1,
              from: _bulbasaur,
              to: _ivysaur,
              trigger: 'level-up',
            ),
            PokemonEvolution(
              id: 2,
              from: _ivysaur,
              to: _bulbasaur,
              trigger: 'level-up',
            ),
          ],
        ),
      );

      expect(find.text('Cadena de evolucion no disponible.'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  });

  test('Genera rutas de artwork y sprite para evoluciones', () {
    expect(evolutionArtworkUrl(532), endsWith('/official-artwork/532.png'));

    expect(evolutionArtworkUrl(533), endsWith('/official-artwork/533.png'));

    expect(evolutionSpriteUrl(534), endsWith('/pokemon/534.png'));
  });
}
