import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/repositories/pokemon_local_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_sort_order.dart';

void main() {
  test('Ordena el catálogo desde SQLite', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    try {
      final local = PokemonLocalDataSource(db);
      final repository = PokemonLocalRepository(local);

      await local.upsertPokemons([
        Pokemon(id: 1, nationalDexNumber: 1, name: 'bulbasaur', types: []),
        Pokemon(id: 4, nationalDexNumber: 4, name: 'charmander', types: []),
        Pokemon(id: 25, nationalDexNumber: 25, name: 'pikachu', types: []),
      ]);

      // Bulbasaur: total 300.
      // Charmander: total 360.
      // Pikachu no tiene detalle descargado.
      for (final row in [
        [1, 50, 50, 50, 50, 50, 50],
        [4, 60, 60, 60, 60, 60, 60],
      ]) {
        await db.customStatement(
          '''
          INSERT INTO pokemon_details (
            pokemon_id, height, weight,
            hp, attack, defense,
            special_attack, special_defense, speed,
            updated_at
          ) VALUES (?, 10, 100, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [...row, 1700000000],
        );
      }

      Future<List<String>> orderedNames(PokemonSortOrder sort) async {
        final results = await repository
            .watchFilteredCatalog(name: '', sort: sort, limit: 100, offset: 0)
            .first;

        return results.map((pokemon) => pokemon.name).toList();
      }

      expect(await orderedNames(PokemonSortOrder.nameAsc), [
        'bulbasaur',
        'charmander',
        'pikachu',
      ]);

      expect(await orderedNames(PokemonSortOrder.numberDesc), [
        'pikachu',
        'charmander',
        'bulbasaur',
      ]);

      expect(await orderedNames(PokemonSortOrder.totalDesc), [
        'charmander',
        'bulbasaur',
        'pikachu',
      ]);

      expect(await orderedNames(PokemonSortOrder.totalAsc), [
        'bulbasaur',
        'charmander',
        'pikachu',
      ]);
    } finally {
      await db.close();
    }
  });
}
