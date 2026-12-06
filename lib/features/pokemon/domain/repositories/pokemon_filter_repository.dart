import '../entities/pokemon.dart';

abstract interface class PokemonFilterRepository {
  Stream<List<Pokemon>> watchFilteredCatalog({
    required String name,
    String? type,
    int? generation,
    required int limit,
    required int offset,
  });
}
