import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_search_repository.dart';

// Conecta las consultas locales con los contratos del dominio.
class PokemonLocalRepository
    implements PokemonRepository, PokemonSearchRepository {
  final PokemonLocalDataSource local;

  PokemonLocalRepository(this.local);

  // Observa el catálogo completo desde SQLite.
  @override
  Stream<List<Pokemon>> watchCatalog({
    required int limit,
    required int offset,
  }) {
    return local.watchCatalogEntities(limit: limit, offset: offset);
  }

  // Observa un Pokémon específico desde SQLite.
  @override
  Stream<Pokemon?> watchById(int id) {
    return local.watchPokemonEntityById(id);
  }

  // Busca Pokémon por nombre utilizando SQLite.
  @override
  Stream<List<Pokemon>> watchSearchByName({
    required String name,
    required int limit,
    required int offset,
  }) {
    return local.watchSearchByName(name: name, limit: limit, offset: offset);
  }
}
