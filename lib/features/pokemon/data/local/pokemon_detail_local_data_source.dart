import 'package:drift/drift.dart';
import 'package:pokedex_flutter/core/database/app_database.dart';

import '../../domain/entities/pokemon_detail.dart';
import '../../domain/entities/type_matchup.dart';
import '../models/pokemon_detail_snapshot.dart';
import 'pokemon_local_data_source.dart';

class PokemonDetailLocalDataSource {
  final AppDatabase db;

  PokemonDetailLocalDataSource(this.db);

  /// Guarda un detalle completo en una unica transaccion.
  ///
  /// Si una escritura falla, se conservan los datos anteriores.
  Future<void> saveSnapshot(PokemonDetailSnapshot snapshot) async {
    _validateSnapshot(snapshot);

    final detail = snapshot.detail;

    await db.transaction(() async {
      await PokemonLocalDataSource(db).upsertPokemons([detail.pokemon]);

      await _saveBasicDetail(detail);

      await _saveAbilities(detail);

      await _saveSpecies(snapshot);

      await _saveEvolutions(snapshot);

      await _saveVariants(detail);

      await _saveMoves(detail);

      await _saveDamageRelations(snapshot);
    });
  }

  void _validateSnapshot(PokemonDetailSnapshot snapshot) {
    final detail = snapshot.detail;

    if (detail.id <= 0 ||
        detail.species.id != detail.pokemon.nationalDexNumber) {
      throw ArgumentError('El Pokemon y su especie no coinciden.');
    }

    if (detail.height < 0 ||
        detail.weight < 0 ||
        detail.stats.values.values.any((value) => value < 0)) {
      throw ArgumentError('Las dimensiones o estadisticas no son validas.');
    }

    final speciesById = <int, PokemonSpeciesInfo>{
      detail.species.id: detail.species,
    };

    for (final species in snapshot.relatedSpecies) {
      if (species.id <= 0 ||
          speciesById.containsKey(species.id) ||
          detail.species.evolutionChainId == null ||
          species.evolutionChainId != detail.species.evolutionChainId) {
        throw ArgumentError('Especie relacionada invalida.');
      }

      speciesById[species.id] = species;
    }

    final evolutionIds = <int>{};

    for (final evolution in detail.evolutions) {
      if (evolution.id <= 0 ||
          !evolutionIds.add(evolution.id) ||
          !speciesById.containsKey(evolution.from.id) ||
          !speciesById.containsKey(evolution.to.id) ||
          evolution.from.id == evolution.to.id) {
        throw ArgumentError('Relacion evolutiva invalida.');
      }
    }

    final variantIds = <int>{};

    for (final variant in detail.variants) {
      if (variant.pokemonId <= 0 ||
          variant.speciesId != detail.species.id ||
          !variantIds.add(variant.pokemonId)) {
        throw ArgumentError('Variedad invalida.');
      }

      for (final form in variant.forms) {
        if (form.pokemonId != variant.pokemonId) {
          throw ArgumentError('La forma no pertenece a la variedad.');
        }
      }
    }

    if (!variantIds.contains(detail.id)) {
      throw ArgumentError('El detalle no incluye su propia variedad.');
    }

    // La tabla clasica contiene los 18 tipos convencionales.
    final expectedAttackingIds = {for (var id = 1; id <= 18; id++) id};

    final attackingIds = snapshot.attackingTypes.map((type) => type.id).toSet();

    if (snapshot.attackingTypes.length != 18 ||
        !attackingIds.containsAll(expectedAttackingIds)) {
      throw ArgumentError('La tabla de efectividad debe incluir los 18 tipos.');
    }

    final defendingIds = detail.pokemon.types.map((type) => type.id).toSet();

    if (snapshot.damageRelations.length !=
            attackingIds.length * defendingIds.length ||
        snapshot.damageRelations.any(
          (relation) =>
              !attackingIds.contains(relation.attackingTypeId) ||
              !defendingIds.contains(relation.defendingTypeId),
        )) {
      throw ArgumentError('La matriz de relaciones de dano es incompleta.');
    }

    // Valida factores, duplicados y relaciones faltantes.
    calculateTypeMatchups(
      defendingTypeIds: detail.pokemon.types.map((type) => type.id),
      attackingTypes: snapshot.attackingTypes,
      relations: snapshot.damageRelations,
    );
  }

  Future<void> _saveBasicDetail(PokemonDetail detail) async {
    final stats = detail.stats;

    await db
        .into(db.pokemonDetails)
        .insertOnConflictUpdate(
          PokemonDetailRow(
            pokemonId: detail.id,
            height: detail.height,
            weight: detail.weight,
            hp: stats.hp,
            attack: stats.attack,
            defense: stats.defense,
            specialAttack: stats.specialAttack,
            specialDefense: stats.specialDefense,
            speed: stats.speed,
            shinySpriteUrl: detail.shinySpriteUrl,
            shinyArtworkUrl: detail.shinyArtworkUrl,
            updatedAt: detail.updatedAt,
          ),
        );
  }

  Future<void> _saveAbilities(PokemonDetail detail) async {
    await (db.delete(
      db.pokemonAbilityLinks,
    )..where((row) => row.pokemonId.equals(detail.id))).go();

    for (final ability in detail.abilities) {
      await db
          .into(db.abilities)
          .insertOnConflictUpdate(
            AbilityRow(
              id: ability.id,
              name: ability.name,
              effectSummary: ability.effectSummary,
            ),
          );

      await db
          .into(db.pokemonAbilityLinks)
          .insert(
            PokemonAbilityLinkRow(
              pokemonId: detail.id,
              abilityId: ability.id,
              slot: ability.slot,
              isHidden: ability.isHidden,
            ),
          );
    }
  }

  Future<void> _saveSpecies(PokemonDetailSnapshot snapshot) async {
    final speciesList = [snapshot.detail.species, ...snapshot.relatedSpecies];

    for (final species in speciesList) {
      await db
          .into(db.pokemonSpecies)
          .insertOnConflictUpdate(
            PokemonSpeciesRow(
              id: species.id,
              name: species.name,
              generationId: species.generationId,
              evolutionChainId: species.evolutionChainId,
              genus: species.genus,
              description: species.description,
              genderRate: species.genderRate,
              hatchCounter: species.hatchCounter,
              isLegendary: species.isLegendary,
              isMythical: species.isMythical,
              isBaby: species.isBaby,
              updatedAt: species.updatedAt,
            ),
          );

      await (db.delete(
        db.speciesEggGroupLinks,
      )..where((row) => row.speciesId.equals(species.id))).go();

      for (final group in species.eggGroups) {
        await db
            .into(db.eggGroups)
            .insertOnConflictUpdate(
              EggGroupRow(id: group.id, name: group.name),
            );

        await db
            .into(db.speciesEggGroupLinks)
            .insert(
              SpeciesEggGroupLinkRow(
                speciesId: species.id,
                eggGroupId: group.id,
              ),
            );
      }
    }
  }

  Future<void> _saveEvolutions(PokemonDetailSnapshot snapshot) async {
    final detail = snapshot.detail;
    final chainId = detail.species.evolutionChainId;

    final speciesIds = <int>{
      detail.species.id,
      ...snapshot.relatedSpecies.map((species) => species.id),
    };

    if (chainId != null) {
      final chainSpecies = await (db.select(
        db.pokemonSpecies,
      )..where((row) => row.evolutionChainId.equals(chainId))).get();

      speciesIds.addAll(chainSpecies.map((row) => row.id));
    }

    // Reemplaza las relaciones anteriores de la cadena.
    await (db.delete(db.pokemonEvolutions)..where(
          (row) =>
              row.fromSpeciesId.isIn(speciesIds) |
              row.toSpeciesId.isIn(speciesIds),
        ))
        .go();

    for (final evolution in detail.evolutions) {
      await db
          .into(db.pokemonEvolutions)
          .insert(
            PokemonEvolutionRow(
              id: evolution.id,
              fromSpeciesId: evolution.from.id,
              toSpeciesId: evolution.to.id,
              trigger: evolution.trigger,
              minimumLevel: evolution.minimumLevel,
              item: evolution.item,
              heldItem: evolution.heldItem,
              timeOfDay: evolution.timeOfDay,
              minimumHappiness: evolution.minimumHappiness,
              minimumAffection: evolution.minimumAffection,
              minimumBeauty: evolution.minimumBeauty,
              knownMove: evolution.knownMove,
              knownMoveType: evolution.knownMoveType,
              location: evolution.location,
              gender: evolution.gender,
              tradeSpecies: evolution.tradeSpecies,
              partySpecies: evolution.partySpecies,
              partyType: evolution.partyType,
              relativePhysicalStats: evolution.relativePhysicalStats,
              needsOverworldRain: evolution.needsOverworldRain,
              turnUpsideDown: evolution.turnUpsideDown,
            ),
          );
    }
  }

  Future<void> _saveVariants(PokemonDetail detail) async {
    final speciesId = detail.species.id;

    final oldVariants = await (db.select(
      db.pokemonVarieties,
    )..where((row) => row.speciesId.equals(speciesId))).get();

    final oldVariantIds = oldVariants.map((row) => row.pokemonId).toList();

    if (oldVariantIds.isNotEmpty) {
      final oldForms = await (db.select(
        db.pokemonForms,
      )..where((row) => row.pokemonId.isIn(oldVariantIds))).get();

      final oldFormIds = oldForms.map((row) => row.id).toList();

      if (oldFormIds.isNotEmpty) {
        await (db.delete(
          db.pokemonFormTypeLinks,
        )..where((row) => row.formId.isIn(oldFormIds))).go();
      }

      await (db.delete(
        db.pokemonForms,
      )..where((row) => row.pokemonId.isIn(oldVariantIds))).go();

      await (db.delete(
        db.pokemonVarieties,
      )..where((row) => row.speciesId.equals(speciesId))).go();
    }

    for (final variant in detail.variants) {
      await db
          .into(db.pokemonVarieties)
          .insert(
            PokemonVarietyRow(
              pokemonId: variant.pokemonId,
              speciesId: variant.speciesId,
              name: variant.name,
              isDefault: variant.isDefault,
              spriteUrl: variant.spriteUrl,
              artworkUrl: variant.artworkUrl,
              shinySpriteUrl: variant.shinySpriteUrl,
              shinyArtworkUrl: variant.shinyArtworkUrl,
            ),
          );

      for (final form in variant.forms) {
        await db
            .into(db.pokemonForms)
            .insert(
              PokemonFormRow(
                id: form.id,
                pokemonId: form.pokemonId,
                name: form.name,
                formName: form.formName,
                isDefault: form.isDefault,
                isMega: form.isMega,
                isBattleOnly: form.isBattleOnly,
                spriteUrl: form.spriteUrl,
                shinySpriteUrl: form.shinySpriteUrl,
              ),
            );

        for (final type in form.types) {
          await _saveType(type.id, type.name);

          await db
              .into(db.pokemonFormTypeLinks)
              .insert(
                PokemonFormTypeLinkRow(
                  formId: form.id,
                  typeId: type.id,
                  slot: type.slot,
                ),
              );
        }
      }
    }
  }

  Future<void> _saveMoves(PokemonDetail detail) async {
    await (db.delete(
      db.pokemonMoveLinks,
    )..where((row) => row.pokemonId.equals(detail.id))).go();

    final savedMoves = <int>{};
    final savedMethods = <int>{};
    final savedVersions = <int>{};

    for (final move in detail.moves) {
      final type = move.type;

      if (savedMoves.add(move.id)) {
        if (type != null) {
          await _saveType(type.id, type.name);
        }

        await db
            .into(db.moves)
            .insertOnConflictUpdate(
              MoveRow(
                id: move.id,
                name: move.name,
                typeId: type?.id,
                damageClass: move.damageClass,
                power: move.power,
                accuracy: move.accuracy,
                pp: move.pp,
                priority: move.priority,
                effectSummary: move.effectSummary,
              ),
            );
      }

      final version = move.versionGroup;

      if (savedVersions.add(version.id)) {
        await db
            .into(db.versionGroups)
            .insertOnConflictUpdate(
              VersionGroupRow(
                id: version.id,
                name: version.name,
                generationId: version.generationId,
                sortOrder: version.sortOrder,
              ),
            );
      }

      if (savedMethods.add(move.learnMethodId)) {
        await db
            .into(db.moveLearnMethods)
            .insertOnConflictUpdate(
              MoveLearnMethodRow(
                id: move.learnMethodId,
                name: move.learnMethod,
              ),
            );
      }

      await db
          .into(db.pokemonMoveLinks)
          .insert(
            PokemonMoveLinkRow(
              pokemonId: detail.id,
              moveId: move.id,
              versionGroupId: version.id,
              learnMethodId: move.learnMethodId,
              levelLearned: move.levelLearned,
              sortOrder: move.sortOrder,
            ),
          );
    }
  }

  Future<void> _saveType(int id, String name) async {
    await db
        .into(db.pokemonTypes)
        .insertOnConflictUpdate(PokemonTypeRow(id: id, name: name));
  }

  Future<void> _saveDamageRelations(PokemonDetailSnapshot snapshot) async {
    for (final type in snapshot.attackingTypes) {
      await _saveType(type.id, type.name);
    }

    final defendingIds = snapshot.detail.pokemon.types
        .map((type) => type.id)
        .toList();

    await (db.delete(
      db.typeDamageRelations,
    )..where((row) => row.defendingTypeId.isIn(defendingIds))).go();

    for (final relation in snapshot.damageRelations) {
      await db
          .into(db.typeDamageRelations)
          .insert(
            TypeDamageRelationRow(
              attackingTypeId: relation.attackingTypeId,
              defendingTypeId: relation.defendingTypeId,
              damageFactor: relation.damageFactor,
            ),
          );
    }
  }
}
