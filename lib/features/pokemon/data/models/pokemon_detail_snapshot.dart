import '../../domain/entities/pokemon_detail.dart';
import '../../domain/entities/type_matchup.dart';

/// Conjunto completo de datos que se persistira atomicamente.
class PokemonDetailSnapshot {
  final PokemonDetail detail;

  final List<PokemonSpeciesInfo> relatedSpecies;

  final List<TypeReference> attackingTypes;

  final List<TypeDamageRelation> damageRelations;

  PokemonDetailSnapshot({
    required this.detail,
    required List<TypeReference> attackingTypes,
    required List<TypeDamageRelation> damageRelations,
    List<PokemonSpeciesInfo> relatedSpecies = const [],
  }) : relatedSpecies = List.unmodifiable(relatedSpecies),
       attackingTypes = List.unmodifiable(attackingTypes),
       damageRelations = List.unmodifiable(damageRelations);
}
