import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';

import 'package:pokedex_flutter/features/favorites/data/local/favorite_local_data_source.dart';
import 'package:pokedex_flutter/features/favorites/data/repositories/favorite_local_repository.dart';

import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/repositories/pokemon_local_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';

void main() {
  test('Los favoritos funcionan con los Pokémon locales', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    try {
      final pokemonLocal = PokemonLocalDataSource(db);
      final pokemonRepository = PokemonLocalRepository(pokemonLocal);

      final favoriteRepository = FavoriteLocalRepository(
        FavoriteLocalDataSource(db),
      );

      await pokemonLocal.upsertPokemons([
        Pokemon(id: 1, nationalDexNumber: 1, name: 'bulbasaur', types: []),
        Pokemon(id: 25, nationalDexNumber: 25, name: 'pikachu', types: []),
      ]);

      await favoriteRepository.addFavorite(1);
      await favoriteRepository.addFavorite(25);

      // Agregar el mismo favorito no debe duplicarlo.
      await favoriteRepository.addFavorite(25);

      final favorites = await favoriteRepository.watchFavorites().first;

      expect(favorites.length, 2);

      final catalog = await pokemonRepository
          .watchCatalog(limit: 100, offset: 0)
          .first;

      final favoriteIds = favorites
          .map((favorite) => favorite.pokemonId)
          .toSet();

      final favoritePokemons = catalog
          .where((pokemon) => favoriteIds.contains(pokemon.id))
          .toList();

      expect(favoritePokemons.length, 2);

      expect(
        favoritePokemons.map((pokemon) => pokemon.name),
        containsAll(['bulbasaur', 'pikachu']),
      );

      await favoriteRepository.removeFavorite(1);

      final remaining = await favoriteRepository.watchFavorites().first;

      expect(remaining.length, 1);
      expect(remaining.single.pokemonId, 25);
    } finally {
      await db.close();
    }
  });
}
