import 'package:pokedex_flutter/core/network/graphql_client.dart';

import '../../domain/entities/pokemon_detail.dart';
import '../models/pokemon_detail_snapshot.dart';

import 'pokemon_battle_remote_data_source.dart';
import 'pokemon_detail_remote_data_source.dart';
import 'pokemon_species_remote_data_source.dart';

class PokemonDetailSnapshotRemoteDataSource {
  final PokemonDetailRemoteDataSource basicSource;
  final PokemonSpeciesRemoteDataSource speciesSource;
  final PokemonBattleRemoteDataSource battleSource;

  PokemonDetailSnapshotRemoteDataSource(
    GraphqlClient client, {
    DateTime Function()? now,
  }) : basicSource = PokemonDetailRemoteDataSource(client, now: now),
       speciesSource = PokemonSpeciesRemoteDataSource(client, now: now),
       battleSource = PokemonBattleRemoteDataSource(client);

  Future<PokemonDetailSnapshot> fetchSnapshot(int pokemonId) async {
    if (pokemonId <= 0) {
      throw ArgumentError.value(pokemonId, 'pokemonId');
    }

    final basic = await basicSource.fetchBasic(pokemonId);

    final species = await speciesSource.fetchSpecies(
      basic.pokemon.nationalDexNumber,
      pokemonId: pokemonId,
    );

    final battle = await battleSource.fetchBattle(
      pokemonId: pokemonId,
      defendingTypeIds: basic.pokemon.types.map((type) => type.id).toList(),
    );

    final detail = PokemonDetail(
      pokemon: basic.pokemon,
      height: basic.height,
      weight: basic.weight,
      stats: basic.stats,
      species: species.species,
      updatedAt: basic.updatedAt,
      shinySpriteUrl: basic.shinySpriteUrl,
      shinyArtworkUrl: basic.shinyArtworkUrl,
      abilities: basic.abilities,
      evolutions: species.evolutions,
      variants: species.variants,
      moves: battle.moves,
      matchups: battle.matchups,
    );

    return PokemonDetailSnapshot(
      detail: detail,
      relatedSpecies: species.relatedSpecies,
      attackingTypes: battle.attackingTypes,
      damageRelations: battle.damageRelations,
    );
  }
}
