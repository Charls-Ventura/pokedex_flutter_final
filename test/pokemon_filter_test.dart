import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/repositories/pokemon_local_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';

void main() {
  test('Filtra Pokémon por tipo y generación desde SQLite', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    try {
      final local = PokemonLocalDataSource(db);
      final repository = PokemonLocalRepository(local);

      await local.upsertPokemons([
        Pokemon(
          id: 1,
          nationalDexNumber: 1,
          name: 'bulbasaur',
          types: [
            const PokemonType(id: 12, name: 'grass', slot: 1),
            const PokemonType(id: 4, name: 'poison', slot: 2),
          ],
        ),
        Pokemon(
          id: 4,
          nationalDexNumber: 4,
          name: 'charmander',
          types: [const PokemonType(id: 10, name: 'fire', slot: 1)],
        ),
        Pokemon(
          id: 155,
          nationalDexNumber: 155,
          name: 'cyndaquil',
          types: [const PokemonType(id: 10, name: 'fire', slot: 1)],
        ),
      ]);

      final genOneFire = await repository
          .watchFilteredCatalog(
            name: '',
            type: 'fire',
            generation: 1,
            limit: 100,
            offset: 0,
          )
          .first;

      expect(genOneFire.length, 1);
      expect(genOneFire.single.name, 'charmander');

      final allFire = await repository
          .watchFilteredCatalog(name: '', type: 'fire', limit: 100, offset: 0)
          .first;

      expect(allFire.length, 2);

      final secondGeneration = await repository
          .watchFilteredCatalog(name: '', generation: 2, limit: 100, offset: 0)
          .first;

      expect(secondGeneration.single.name, 'cyndaquil');

      final combined = await repository
          .watchFilteredCatalog(
            name: 'CHAR',
            type: 'fire',
            generation: 1,
            limit: 100,
            offset: 0,
          )
          .first;

      expect(combined.single.name, 'charmander');
    } finally {
      await db.close();
    }
  });
}
