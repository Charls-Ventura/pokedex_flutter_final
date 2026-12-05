import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_moves_card.dart';

const _latest = PokemonVersionGroup(
  id: 25,
  name: 'scarlet-violet',
  sortOrder: 25,
);

const _older = PokemonVersionGroup(id: 1, name: 'red-blue', sortOrder: 1);

PokemonMove _move(
  int id,
  String name,
  int level, {
  PokemonVersionGroup version = _latest,
  String method = 'level-up',
  int methodId = 1,
}) {
  return PokemonMove(
    id: id,
    name: name,
    versionGroup: version,
    learnMethodId: methodId,
    learnMethod: method,
    levelLearned: level,
  );
}

PokemonDetail _detail(List<PokemonMove> moves) {
  final date = DateTime.utc(2026, 12, 4);

  return PokemonDetail(
    pokemon: Pokemon(
      id: 4,
      nationalDexNumber: 4,
      name: 'charmander',
      types: const [],
      updatedAt: date,
    ),
    height: 6,
    weight: 85,
    stats: const PokemonStats(
      hp: 39,
      attack: 52,
      defense: 43,
      specialAttack: 60,
      specialDefense: 50,
      speed: 65,
    ),
    species: PokemonSpeciesInfo(
      id: 4,
      name: 'charmander',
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
    moves: moves,
    matchups: const [],
  );
}

Widget _screen(List<PokemonMove> moves) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: PokemonMovesCard(detail: _detail(moves)),
      ),
    ),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Selecciona la version reciente y level-up por defecto', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen([
        _move(1, 'scratch', 1),
        _move(2, 'ember', 4),
        _move(3, 'fire-blast', 0, method: 'machine', methodId: 4),
        _move(4, 'rage', 20, version: _older),
      ]),
    );

    expect(find.text('Scratch'), findsOneWidget);
    expect(find.text('Ember'), findsOneWidget);
    expect(find.text('Fire Blast'), findsNothing);
    expect(find.text('Rage'), findsNothing);

    await _tap(tester, find.byKey(const ValueKey('moves-version')));

    await _tap(tester, find.text('Red Blue').last);

    expect(find.text('Rage'), findsOneWidget);
    expect(find.text('Scratch'), findsNothing);
  });

  testWidgets('Filtra los cuatro metodos de aprendizaje', (tester) async {
    await tester.pumpWidget(
      _screen([
        _move(1, 'scratch', 1),
        _move(2, 'flamethrower', 0, method: 'machine', methodId: 4),
        _move(3, 'blast-burn', 0, method: 'tutor', methodId: 3),
        _move(4, 'dragon-dance', 0, method: 'egg', methodId: 2),
      ]),
    );

    await _tap(tester, find.text('TM').first);

    expect(find.text('Flamethrower'), findsOneWidget);
    expect(find.text('Scratch'), findsNothing);

    await _tap(tester, find.text('Tutor').first);

    expect(find.text('Blast Burn'), findsOneWidget);
    expect(find.text('Flamethrower'), findsNothing);

    await _tap(tester, find.text('Egg').first);

    expect(find.text('Dragon Dance'), findsOneWidget);
    expect(find.text('Blast Burn'), findsNothing);

    await _tap(tester, find.text('Level-up').first);

    expect(find.text('Scratch'), findsOneWidget);
    expect(find.text('Dragon Dance'), findsNothing);
  });

  testWidgets('Ordena movimientos por nivel y nombre', (tester) async {
    await tester.pumpWidget(
      _screen([_move(1, 'ember', 4), _move(2, 'scratch', 1)]),
    );

    expect(
      tester.getTopLeft(find.text('Scratch')).dy,
      lessThan(tester.getTopLeft(find.text('Ember')).dy),
    );

    await _tap(tester, find.text('Nombre'));

    expect(
      tester.getTopLeft(find.text('Ember')).dy,
      lessThan(tester.getTopLeft(find.text('Scratch')).dy),
    );
  });

  testWidgets('Divide listas grandes en secciones de veinte', (tester) async {
    await tester.pumpWidget(
      _screen([for (var i = 1; i <= 25; i++) _move(i, 'move-$i', i)]),
    );

    expect(find.text('25 movimientos'), findsOneWidget);
    expect(find.text('Pagina 1 de 2'), findsOneWidget);
    expect(find.text('Move 1'), findsOneWidget);
    expect(find.text('Move 20'), findsOneWidget);
    expect(find.text('Move 21'), findsNothing);

    await _tap(tester, find.byKey(const ValueKey('moves-next')));

    expect(find.text('Pagina 2 de 2'), findsOneWidget);
    expect(find.text('Move 21'), findsOneWidget);
    expect(find.text('Move 25'), findsOneWidget);
    expect(find.text('Move 1'), findsNothing);

    await _tap(tester, find.byKey(const ValueKey('moves-previous')));

    expect(find.text('Pagina 1 de 2'), findsOneWidget);
    expect(find.text('Move 1'), findsOneWidget);
  });

  testWidgets('Presenta estados vacios sin fallar', (tester) async {
    await tester.pumpWidget(_screen([]));

    expect(find.text('No hay movimientos disponibles.'), findsOneWidget);

    await tester.pumpWidget(_screen([_move(1, 'scratch', 1)]));

    await _tap(tester, find.text('Egg'));

    expect(find.text('No hay movimientos para estos filtros.'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
