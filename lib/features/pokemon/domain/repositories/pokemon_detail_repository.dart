import '../entities/pokemon_detail.dart';

abstract interface class PokemonDetailRepository {
  /// Observa exclusivamente informacion persistida localmente.
  ///
  /// Devuelve null cuando el detalle no esta disponible en SQLite.
  Stream<PokemonDetail?> watchById(int pokemonId);

  /// Descarga y actualiza el detalle desde PokeAPI.
  ///
  /// Debe conservar los datos locales anteriores si la
  /// actualizacion falla o la respuesta remota es incompleta.
  ///
  /// No debe modificar los datos propios del usuario.
  Future<void> refreshById(int pokemonId);
}
