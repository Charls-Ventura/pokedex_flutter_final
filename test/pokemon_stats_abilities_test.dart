import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_stats_card.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_abilities_card.dart';

const _charizardStats = PokemonStats(
  hp: 78,
  attack: 84,
  defense: 78,
  specialAttack: 109,
  specialDefense: 85,
  speed: 100,
);

const _blaze = PokemonAbility(
  id: 66,
  name: 'blaze',
  slot: 1,
  isHidden: false,
  effectSummary: 'Potencia los movimientos de fuego.',
);

const _solarPower = PokemonAbility(
  id: 94,
  name: 'solar-power',
  slot: 3,
  isHidden: true,
  effectSummary: 'Aumenta el ataque especial bajo el sol.',
);

Widget _screen(Widget child) {
  return MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('Estadisticas base', () {
    testWidgets('Muestra las seis estadisticas y el total correcto', (
      tester,
    ) async {
      await tester.pumpWidget(
        _screen(const PokemonStatsCard(stats: _charizardStats)),
      );

      expect(find.text('Estad\u00edsticas base'), findsOneWidget);

      expect(find.text('Total: 534'), findsOneWidget);

      for (final label in ['HP', 'Atk', 'Def', 'SpA', 'SpD', 'Spe']) {
        expect(find.text(label), findsOneWidget);
      }

      expect(find.byType(LinearProgressIndicator), findsNWidgets(6));
    });

    testWidgets('Presenta valores porcentajes y barras coherentes', (
      tester,
    ) async {
      await tester.pumpWidget(
        _screen(const PokemonStatsCard(stats: _charizardStats)),
      );

      expect(find.text('78 / 31%'), findsNWidgets(2));
      expect(find.text('84 / 33%'), findsOneWidget);
      expect(find.text('109 / 43%'), findsOneWidget);
      expect(find.text('85 / 33%'), findsOneWidget);
      expect(find.text('100 / 39%'), findsOneWidget);

      final bars = tester
          .widgetList<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          )
          .toList();

      expect(bars.first.value, closeTo(78 / 255, 0.0001));

      expect(bars.last.value, closeTo(100 / 255, 0.0001));
    });

    test('Normaliza los porcentajes dentro de limites seguros', () {
      expect(pokemonStatProgress(0), 0.0);
      expect(pokemonStatProgress(255), 1.0);
      expect(pokemonStatProgress(-1), 0.0);
      expect(pokemonStatProgress(300), 1.0);

      expect(pokemonStatPercentage(0), 0);
      expect(pokemonStatPercentage(255), 100);
      expect(pokemonStatPercentage(128), 50);
    });
  });

  group('Habilidades Pokemon', () {
    testWidgets('Distingue habilidades normales y ocultas', (tester) async {
      await tester.pumpWidget(
        _screen(const PokemonAbilitiesCard(abilities: [_solarPower, _blaze])),
      );

      expect(find.text('Habilidades'), findsOneWidget);
      expect(find.text('Blaze'), findsOneWidget);
      expect(find.text('Solar Power'), findsOneWidget);
      expect(find.text('Oculta'), findsOneWidget);

      expect(find.text('Potencia los movimientos de fuego.'), findsOneWidget);

      expect(
        find.text('Aumenta el ataque especial bajo el sol.'),
        findsOneWidget,
      );

      final normalPosition = tester.getTopLeft(find.text('Blaze'));

      final hiddenPosition = tester.getTopLeft(find.text('Solar Power'));

      expect(normalPosition.dy, lessThan(hiddenPosition.dy));
    });

    test('Limita las descripciones sin modificar textos cortos', () {
      final longText = List.filled(50, 'Pokemon').join(' ');

      final summary = summarizeAbilityEffect(longText);

      expect(summary.runes.length, lessThanOrEqualTo(160));

      expect(summary.endsWith('\u2026'), isTrue);

      expect(summarizeAbilityEffect('Texto corto.'), 'Texto corto.');

      expect(
        summarizeAbilityEffect('  Texto\ncon espacios.  '),
        'Texto con espacios.',
      );

      expect(summarizeAbilityEffect(null), 'Descripci\u00f3n no disponible.');

      expect(summarizeAbilityEffect('   '), 'Descripci\u00f3n no disponible.');
    });

    testWidgets('Presenta estados vacios y descripciones ausentes', (
      tester,
    ) async {
      await tester.pumpWidget(
        _screen(const PokemonAbilitiesCard(abilities: [])),
      );

      expect(find.text('No hay habilidades disponibles.'), findsOneWidget);

      await tester.pumpWidget(
        _screen(
          const PokemonAbilitiesCard(
            abilities: [
              PokemonAbility(id: 9, name: 'static', slot: 1, isHidden: false),
            ],
          ),
        ),
      );

      expect(find.text('Static'), findsOneWidget);

      expect(find.text('Descripci\u00f3n no disponible.'), findsOneWidget);

      expect(find.text('Oculta'), findsNothing);
    });
  });
}
