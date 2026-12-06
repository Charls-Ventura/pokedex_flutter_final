import '../entities/pokemon.dart';
import '../entities/pokemon_sort_order.dart';

abstract interface class PokemonFilterRepository {
  Stream<List<Pokemon>> watchFilteredCatalog({
    required String name,
    String? type,
    int? generation,
    PokemonSortOrder sort = PokemonSortOrder.numberAsc,
    required int limit,
    required int offset,
  });
}
