import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/widgets/pokemon_breeding_card.dart';

PokemonSpeciesInfo _species({int? genderRate = 1, int? hatchCounter = 20}) {
  return PokemonSpeciesInfo(
    id: 1,
    name: 'bulbasaur',
    isLegendary: false,
    isMythical: false,
    isBaby: false,
    updatedAt: DateTime.utc(2026, 12, 7),
    genderRate: genderRate,
    hatchCounter: hatchCounter,
    eggGroups: const [
      PokemonEggGroup(id: 1, name: 'monster'),
      PokemonEggGroup(id: 7, name: 'plant'),
    ],
  );
}

Widget _app(PokemonSpeciesInfo species) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(child: PokemonBreedingCard(species: species)),
    ),
  );
}

void main() {
  group('Crianza Pokemon', () {
    testWidgets('Muestra grupos huevo, sexo y eclosion', (tester) async {
      await tester.pumpWidget(_app(_species()));

      expect(find.text('Monstruo'), findsOneWidget);
      expect(find.text('Planta'), findsOneWidget);

      expect(find.text('♂ Macho: 87.5 %'), findsOneWidget);

      expect(find.text('♀ Hembra: 12.5 %'), findsOneWidget);

      expect(find.text('Contador inicial de eclosión'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Reconoce Pokemon sin genero', (tester) async {
      await tester.pumpWidget(_app(_species(genderRate: -1)));

      expect(find.text('Pokémon sin género.'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Maneja datos que aun no se han descargado', (tester) async {
      await tester.pumpWidget(
        _app(_species(genderRate: null, hatchCounter: null)),
      );

      expect(find.textContaining('Dato no disponible'), findsNWidgets(2));

      expect(tester.takeException(), isNull);
    });

    test('Migra desde SQLite v5 y conserva la especie', () async {
      final directory = await Directory.systemTemp.createTemp(
        'pokedex_breeding_v5_',
      );

      final file = File(
        '${directory.path}'
        '${Platform.pathSeparator}'
        'pokedex.sqlite',
      );

      addTearDown(() async {
        await directory.delete(recursive: true);
      });

      final database = AppDatabase.forTesting(
        NativeDatabase(
          file,
          setup: (raw) {
            // Esquema de PokemonSpecies antes
            // de incorporar gender_rate y
            // hatch_counter.
            raw.execute('''
                CREATE TABLE pokemon_species (
                  id INTEGER NOT NULL PRIMARY KEY,
                  name TEXT NOT NULL,
                  generation_id INTEGER,
                  evolution_chain_id INTEGER,
                  genus TEXT,
                  description TEXT,
                  is_legendary INTEGER NOT NULL,
                  is_mythical INTEGER NOT NULL,
                  is_baby INTEGER NOT NULL,
                  updated_at INTEGER NOT NULL
                )
              ''');

            raw.execute('''
                INSERT INTO pokemon_species (
                  id,
                  name,
                  is_legendary,
                  is_mythical,
                  is_baby,
                  updated_at
                )
                VALUES (
                  1,
                  'bulbasaur',
                  0,
                  0,
                  0,
                  1796601600
                )
              ''');

            raw.execute('PRAGMA user_version = 5');
          },
        ),
      );

      try {
        // La primera consulta ejecuta
        // automaticamente la migracion v6.
        final species = await database
            .select(database.pokemonSpecies)
            .getSingle();

        expect(species.id, 1);
        expect(species.name, 'bulbasaur');
        expect(species.genderRate, isNull);
        expect(species.hatchCounter, isNull);

        await database.customStatement('''
            UPDATE pokemon_species
            SET gender_rate = 1,
                hatch_counter = 20
            WHERE id = 1
          ''');

        final updated = await database
            .select(database.pokemonSpecies)
            .getSingle();

        expect(updated.genderRate, 1);
        expect(updated.hatchCounter, 20);
      } finally {
        await database.close();
      }
    });
  });
}
