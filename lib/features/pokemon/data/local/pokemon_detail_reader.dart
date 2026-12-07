import 'package:drift/drift.dart';
import 'package:pokedex_flutter/core/database/app_database.dart';

import '../../domain/entities/pokemon.dart';
import '../../domain/entities/pokemon_detail.dart';
import '../../domain/entities/pokemon_type.dart';
import '../../domain/entities/type_matchup.dart';

class PokemonDetailReader {
  final AppDatabase db;

  PokemonDetailReader(this.db);

  /// Observa todas las tablas necesarias para reconstruir el detalle.
  /// No realiza solicitudes de red.
  Stream<PokemonDetail?> watchById(int pokemonId) {
    if (pokemonId <= 0) {
      throw ArgumentError.value(pokemonId, 'pokemonId');
    }

    return db
        .customSelect(
          'SELECT ? AS pokemon_id',
          variables: [Variable.withInt(pokemonId)],
          readsFrom: {
            db.pokemons,
            db.pokemonTypes,
            db.pokemonTypeLinks,
            db.pokemonDetails,
            db.abilities,
            db.pokemonAbilityLinks,
            db.pokemonSpecies,
            db.eggGroups,
            db.speciesEggGroupLinks,
            db.pokemonEvolutions,
            db.pokemonVarieties,
            db.pokemonForms,
            db.pokemonFormTypeLinks,
            db.moves,
            db.versionGroups,
            db.moveLearnMethods,
            db.pokemonMoveLinks,
            db.typeDamageRelations,
          },
        )
        .watch()
        .asyncMap((_) => readById(pokemonId));
  }

  /// Lee todas las secciones dentro de una misma transaccion.
  Future<PokemonDetail?> readById(int pokemonId) async {
    if (pokemonId <= 0) {
      throw ArgumentError.value(pokemonId, 'pokemonId');
    }

    return db.transaction(() async {
      final basic = await (db.select(
        db.pokemonDetails,
      )..where((row) => row.pokemonId.equals(pokemonId))).getSingleOrNull();

      if (basic == null) {
        return null;
      }

      final row = await (db.select(
        db.pokemons,
      )..where((row) => row.id.equals(pokemonId))).getSingleOrNull();

      if (row == null) {
        return null;
      }

      final types = await _readPokemonTypes(pokemonId);

      if (types.isEmpty || types.length > 2) {
        return null;
      }

      final pokemon = Pokemon(
        id: row.id,
        nationalDexNumber: row.nationalDexNumber,
        name: row.name,
        artworkUrl: row.artworkUrl,
        spriteUrl: row.spriteUrl,
        updatedAt: row.updatedAt,
        types: types,
      );

      final species = await _readSpecies(row.nationalDexNumber);

      if (species == null) {
        return null;
      }

      final variants = await _readVariants(species.id);

      if (!variants.any((variant) => variant.pokemonId == pokemonId)) {
        return null;
      }

      final matchups = await _readMatchups(types);

      // Un detalle incompleto no debe presentarse
      // como si todos sus datos estuvieran disponibles.
      if (matchups == null) {
        return null;
      }

      return PokemonDetail(
        pokemon: pokemon,
        height: basic.height,
        weight: basic.weight,
        stats: PokemonStats(
          hp: basic.hp,
          attack: basic.attack,
          defense: basic.defense,
          specialAttack: basic.specialAttack,
          specialDefense: basic.specialDefense,
          speed: basic.speed,
        ),
        species: species,
        updatedAt: basic.updatedAt,
        shinySpriteUrl: basic.shinySpriteUrl,
        shinyArtworkUrl: basic.shinyArtworkUrl,
        abilities: await _readAbilities(pokemonId),
        evolutions: await _readEvolutions(species),
        variants: variants,
        moves: await _readMoves(pokemonId),
        matchups: matchups,
      );
    });
  }

  Future<List<PokemonType>> _readPokemonTypes(int pokemonId) async {
    final links = db.pokemonTypeLinks;
    final types = db.pokemonTypes;

    final query =
        db.select(links).join([
            innerJoin(types, types.id.equalsExp(links.typeId)),
          ])
          ..where(links.pokemonId.equals(pokemonId))
          ..orderBy([OrderingTerm.asc(links.slot)]);

    final rows = await query.get();

    return rows.map((result) {
      final link = result.readTable(links);
      final type = result.readTable(types);

      return PokemonType(id: type.id, name: type.name, slot: link.slot);
    }).toList();
  }

  Future<List<PokemonAbility>> _readAbilities(int pokemonId) async {
    final links = db.pokemonAbilityLinks;
    final abilities = db.abilities;

    final query =
        db.select(links).join([
            innerJoin(abilities, abilities.id.equalsExp(links.abilityId)),
          ])
          ..where(links.pokemonId.equals(pokemonId))
          ..orderBy([OrderingTerm.asc(links.slot)]);

    final rows = await query.get();

    return rows.map((result) {
      final link = result.readTable(links);
      final ability = result.readTable(abilities);

      return PokemonAbility(
        id: ability.id,
        name: ability.name,
        slot: link.slot,
        isHidden: link.isHidden,
        effectSummary: ability.effectSummary,
      );
    }).toList();
  }

  Future<PokemonSpeciesInfo?> _readSpecies(int speciesId) async {
    final species = await (db.select(
      db.pokemonSpecies,
    )..where((row) => row.id.equals(speciesId))).getSingleOrNull();

    if (species == null) {
      return null;
    }

    final links = db.speciesEggGroupLinks;
    final groups = db.eggGroups;

    final query =
        db.select(links).join([
            innerJoin(groups, groups.id.equalsExp(links.eggGroupId)),
          ])
          ..where(links.speciesId.equals(speciesId))
          ..orderBy([OrderingTerm.asc(groups.id)]);

    final rows = await query.get();

    return PokemonSpeciesInfo(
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
      eggGroups: rows.map((result) {
        final group = result.readTable(groups);

        return PokemonEggGroup(id: group.id, name: group.name);
      }).toList(),
    );
  }

  Future<List<PokemonEvolution>> _readEvolutions(
    PokemonSpeciesInfo species,
  ) async {
    final chainId = species.evolutionChainId;

    if (chainId == null) {
      return [];
    }

    final chain = await (db.select(
      db.pokemonSpecies,
    )..where((row) => row.evolutionChainId.equals(chainId))).get();

    final speciesById = {for (final row in chain) row.id: row};

    final ids = speciesById.keys.toList();

    final evolutions =
        await (db.select(db.pokemonEvolutions)
              ..where(
                (row) =>
                    row.fromSpeciesId.isIn(ids) & row.toSpeciesId.isIn(ids),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.id)]))
            .get();

    return evolutions.map((row) {
      final from = speciesById[row.fromSpeciesId]!;
      final to = speciesById[row.toSpeciesId]!;

      return PokemonEvolution(
        id: row.id,
        from: SpeciesReference(id: from.id, name: from.name),
        to: SpeciesReference(id: to.id, name: to.name),
        trigger: row.trigger,
        minimumLevel: row.minimumLevel,
        item: row.item,
        heldItem: row.heldItem,
        timeOfDay: row.timeOfDay,
        minimumHappiness: row.minimumHappiness,
        minimumAffection: row.minimumAffection,
        minimumBeauty: row.minimumBeauty,
        knownMove: row.knownMove,
        knownMoveType: row.knownMoveType,
        location: row.location,
        gender: row.gender,
        tradeSpecies: row.tradeSpecies,
        partySpecies: row.partySpecies,
        partyType: row.partyType,
        relativePhysicalStats: row.relativePhysicalStats,
        needsOverworldRain: row.needsOverworldRain,
        turnUpsideDown: row.turnUpsideDown,
      );
    }).toList();
  }

  Future<List<PokemonVariant>> _readVariants(int speciesId) async {
    final variants =
        await (db.select(db.pokemonVarieties)
              ..where((row) => row.speciesId.equals(speciesId))
              ..orderBy([
                (row) => OrderingTerm.desc(row.isDefault),
                (row) => OrderingTerm.asc(row.pokemonId),
              ]))
            .get();

    if (variants.isEmpty) {
      return [];
    }

    final ids = variants.map((row) => row.pokemonId).toList();

    final forms =
        await (db.select(db.pokemonForms)
              ..where((row) => row.pokemonId.isIn(ids))
              ..orderBy([(row) => OrderingTerm.asc(row.id)]))
            .get();

    final typesByForm = <int, List<PokemonType>>{};

    if (forms.isNotEmpty) {
      final links = db.pokemonFormTypeLinks;
      final types = db.pokemonTypes;

      final query =
          db.select(links).join([
              innerJoin(types, types.id.equalsExp(links.typeId)),
            ])
            ..where(links.formId.isIn(forms.map((row) => row.id)))
            ..orderBy([OrderingTerm.asc(links.slot)]);

      final rows = await query.get();

      for (final result in rows) {
        final link = result.readTable(links);
        final type = result.readTable(types);

        typesByForm
            .putIfAbsent(link.formId, () => [])
            .add(PokemonType(id: type.id, name: type.name, slot: link.slot));
      }
    }

    final formsByPokemon = <int, List<PokemonFormInfo>>{};

    for (final form in forms) {
      formsByPokemon
          .putIfAbsent(form.pokemonId, () => [])
          .add(
            PokemonFormInfo(
              id: form.id,
              pokemonId: form.pokemonId,
              name: form.name,
              formName: form.formName,
              isDefault: form.isDefault,
              isMega: form.isMega,
              isBattleOnly: form.isBattleOnly,
              spriteUrl: form.spriteUrl,
              shinySpriteUrl: form.shinySpriteUrl,
              types: typesByForm[form.id] ?? [],
            ),
          );
    }

    return variants.map((row) {
      return PokemonVariant(
        pokemonId: row.pokemonId,
        speciesId: row.speciesId,
        name: row.name,
        isDefault: row.isDefault,
        spriteUrl: row.spriteUrl,
        artworkUrl: row.artworkUrl,
        shinySpriteUrl: row.shinySpriteUrl,
        shinyArtworkUrl: row.shinyArtworkUrl,
        forms: formsByPokemon[row.pokemonId] ?? [],
      );
    }).toList();
  }

  Future<List<PokemonMove>> _readMoves(int pokemonId) async {
    final links = db.pokemonMoveLinks;
    final moves = db.moves;
    final versions = db.versionGroups;
    final methods = db.moveLearnMethods;
    final types = db.pokemonTypes;

    final query =
        db.select(links).join([
            innerJoin(moves, moves.id.equalsExp(links.moveId)),
            innerJoin(versions, versions.id.equalsExp(links.versionGroupId)),
            innerJoin(methods, methods.id.equalsExp(links.learnMethodId)),
            leftOuterJoin(types, types.id.equalsExp(moves.typeId)),
          ])
          ..where(links.pokemonId.equals(pokemonId))
          ..orderBy([
            OrderingTerm.asc(links.versionGroupId),
            OrderingTerm.asc(links.learnMethodId),
            OrderingTerm.asc(links.levelLearned),
            OrderingTerm.asc(moves.name),
          ]);

    final rows = await query.get();

    return rows.map((result) {
      final link = result.readTable(links);
      final move = result.readTable(moves);
      final version = result.readTable(versions);
      final method = result.readTable(methods);
      final type = result.readTableOrNull(types);

      return PokemonMove(
        id: move.id,
        name: move.name,
        type: type == null ? null : TypeReference(id: type.id, name: type.name),
        damageClass: move.damageClass,
        power: move.power,
        accuracy: move.accuracy,
        pp: move.pp,
        priority: move.priority,
        effectSummary: move.effectSummary,
        versionGroup: PokemonVersionGroup(
          id: version.id,
          name: version.name,
          generationId: version.generationId,
          sortOrder: version.sortOrder,
        ),
        learnMethodId: method.id,
        learnMethod: method.name,
        levelLearned: link.levelLearned,
        sortOrder: link.sortOrder,
      );
    }).toList();
  }

  Future<List<TypeMatchup>?> _readMatchups(
    List<PokemonType> defendingTypes,
  ) async {
    final expectedIds = [for (var id = 1; id <= 18; id++) id];

    final attackingRows = await (db.select(
      db.pokemonTypes,
    )..where((row) => row.id.isIn(expectedIds))).get();

    if (attackingRows.length != 18) {
      return null;
    }

    final defendingIds = defendingTypes.map((type) => type.id).toList();

    final rows =
        await (db.select(db.typeDamageRelations)..where(
              (row) =>
                  row.defendingTypeId.isIn(defendingIds) &
                  row.attackingTypeId.isIn(expectedIds),
            ))
            .get();

    if (rows.length != 18 * defendingIds.length) {
      return null;
    }

    return calculateTypeMatchups(
      defendingTypeIds: defendingIds,
      attackingTypes: attackingRows.map(
        (row) => TypeReference(id: row.id, name: row.name),
      ),
      relations: rows.map(
        (row) => TypeDamageRelation(
          attackingTypeId: row.attackingTypeId,
          defendingTypeId: row.defendingTypeId,
          damageFactor: row.damageFactor,
        ),
      ),
    );
  }
}
