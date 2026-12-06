import '../entities/pokemon.dart';

abstract interface class PokemonSearchRepository {
  Stream<List<Pokemon>> watchSearchByName({
    required String name,
    required int limit,
    required int offset,
  });
}
