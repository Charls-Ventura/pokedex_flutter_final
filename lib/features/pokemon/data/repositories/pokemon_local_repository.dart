import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_sort_order.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_search_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_filter_repository.dart';

class PokemonLocalRepository
    implements
        PokemonRepository,
        PokemonSearchRepository,
        PokemonFilterRepository {
  final PokemonLocalDataSource local;

  PokemonLocalRepository(this.local);

  @override
  Stream<List<Pokemon>> watchCatalog({
    required int limit,
    required int offset,
  }) {
    return local.watchCatalogEntities(limit: limit, offset: offset);
  }

  @override
  Stream<Pokemon?> watchById(int id) {
    return local.watchPokemonEntityById(id);
  }

  @override
  Stream<List<Pokemon>> watchSearchByName({
    required String name,
    required int limit,
    required int offset,
  }) {
    return local.watchSearchByName(name: name, limit: limit, offset: offset);
  }

  @override
  Stream<List<Pokemon>> watchFilteredCatalog({
    required String name,
    String? type,
    int? generation,
    PokemonSortOrder sort = PokemonSortOrder.numberAsc,
    required int limit,
    required int offset,
  }) {
    return local.watchFilteredCatalog(
      name: name,
      type: type,
      generation: generation,
      sort: sort,
      limit: limit,
      offset: offset,
    );
  }
}
