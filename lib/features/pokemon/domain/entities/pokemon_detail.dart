import 'pokemon.dart';
import 'pokemon_type.dart';
import 'type_matchup.dart';

// ============================================================
// ESTADISTICAS BASE
// ============================================================

class PokemonStats {
  final int hp;
  final int attack;
  final int defense;
  final int specialAttack;
  final int specialDefense;
  final int speed;

  const PokemonStats({
    required this.hp,
    required this.attack,
    required this.defense,
    required this.specialAttack,
    required this.specialDefense,
    required this.speed,
  });

  int get total =>
      hp + attack + defense + specialAttack + specialDefense + speed;

  Map<String, int> get values => Map.unmodifiable({
    'HP': hp,
    'Atk': attack,
    'Def': defense,
    'SpA': specialAttack,
    'SpD': specialDefense,
    'Spe': speed,
  });
}

// ============================================================
// HABILIDADES
// ============================================================

class PokemonAbility {
  final int id;
  final String name;
  final int slot;
  final bool isHidden;
  final String? effectSummary;

  const PokemonAbility({
    required this.id,
    required this.name,
    required this.slot,
    required this.isHidden,
    this.effectSummary,
  });
}

// ============================================================
// ESPECIES Y GRUPOS HUEVO
// ============================================================

class PokemonEggGroup {
  final int id;
  final String name;

  const PokemonEggGroup({required this.id, required this.name});
}

class PokemonSpeciesInfo {
  final int id;
  final String name;

  final int? generationId;
  final int? evolutionChainId;

  final String? genus;
  final String? description;

  final bool isLegendary;
  final bool isMythical;
  final bool isBaby;

  final DateTime updatedAt;

  final List<PokemonEggGroup> eggGroups;

  /// Proporcion de hembras en octavos.
  /// -1 indica especie sin genero.
  final int? genderRate;

  /// Contador inicial de eclosion de PokeAPI.
  final int? hatchCounter;

  PokemonSpeciesInfo({
    required this.id,
    required this.name,
    required this.isLegendary,
    required this.isMythical,
    required this.isBaby,
    required this.updatedAt,
    required List<PokemonEggGroup> eggGroups,
    this.generationId,
    this.evolutionChainId,
    this.genus,
    this.description,
    this.genderRate,
    this.hatchCounter,
  }) : eggGroups = List.unmodifiable(eggGroups);
}

// ============================================================
// EVOLUCIONES
// ============================================================

class SpeciesReference {
  final int id;
  final String name;

  const SpeciesReference({required this.id, required this.name});
}

class PokemonEvolution {
  final int id;

  final SpeciesReference from;
  final SpeciesReference to;

  final String trigger;

  final int? minimumLevel;
  final String? item;
  final String? heldItem;
  final String? timeOfDay;

  final int? minimumHappiness;
  final int? minimumAffection;
  final int? minimumBeauty;

  final String? knownMove;
  final String? knownMoveType;
  final String? location;
  final String? gender;
  final String? tradeSpecies;
  final String? partySpecies;
  final String? partyType;

  final int? relativePhysicalStats;

  final bool needsOverworldRain;
  final bool turnUpsideDown;

  const PokemonEvolution({
    required this.id,
    required this.from,
    required this.to,
    required this.trigger,
    this.minimumLevel,
    this.item,
    this.heldItem,
    this.timeOfDay,
    this.minimumHappiness,
    this.minimumAffection,
    this.minimumBeauty,
    this.knownMove,
    this.knownMoveType,
    this.location,
    this.gender,
    this.tradeSpecies,
    this.partySpecies,
    this.partyType,
    this.relativePhysicalStats,
    this.needsOverworldRain = false,
    this.turnUpsideDown = false,
  });
}

// ============================================================
// FORMAS Y VARIEDADES
// ============================================================

class PokemonFormInfo {
  final int id;
  final int pokemonId;
  final String name;
  final String? formName;

  final bool isDefault;
  final bool isMega;
  final bool isBattleOnly;

  final String? spriteUrl;
  final String? shinySpriteUrl;

  final List<PokemonType> types;

  PokemonFormInfo({
    required this.id,
    required this.pokemonId,
    required this.name,
    required this.isDefault,
    required this.isMega,
    required this.isBattleOnly,
    required List<PokemonType> types,
    this.formName,
    this.spriteUrl,
    this.shinySpriteUrl,
  }) : types = List.unmodifiable(types);

  bool get hasShiny => shinySpriteUrl?.isNotEmpty ?? false;
}

class PokemonVariant {
  final int pokemonId;
  final int speciesId;
  final String name;
  final bool isDefault;

  final String? spriteUrl;
  final String? artworkUrl;
  final String? shinySpriteUrl;
  final String? shinyArtworkUrl;

  final List<PokemonFormInfo> forms;

  PokemonVariant({
    required this.pokemonId,
    required this.speciesId,
    required this.name,
    required this.isDefault,
    required List<PokemonFormInfo> forms,
    this.spriteUrl,
    this.artworkUrl,
    this.shinySpriteUrl,
    this.shinyArtworkUrl,
  }) : forms = List.unmodifiable(forms);

  bool get hasShiny =>
      (shinySpriteUrl?.isNotEmpty ?? false) ||
      (shinyArtworkUrl?.isNotEmpty ?? false);
}

// ============================================================
// VERSIONES Y MOVIMIENTOS
// ============================================================

class PokemonVersionGroup {
  final int id;
  final String name;
  final int? generationId;
  final int? sortOrder;

  const PokemonVersionGroup({
    required this.id,
    required this.name,
    this.generationId,
    this.sortOrder,
  });
}

enum MoveSort { level, name }

class PokemonMove {
  final int id;
  final String name;

  final TypeReference? type;

  final String? damageClass;
  final int? power;
  final int? accuracy;
  final int? pp;
  final int? priority;
  final String? effectSummary;

  final PokemonVersionGroup versionGroup;

  final int learnMethodId;
  final String learnMethod;
  final int levelLearned;
  final int? sortOrder;

  const PokemonMove({
    required this.id,
    required this.name,
    required this.versionGroup,
    required this.learnMethodId,
    required this.learnMethod,
    required this.levelLearned,
    this.type,
    this.damageClass,
    this.power,
    this.accuracy,
    this.pp,
    this.priority,
    this.effectSummary,
    this.sortOrder,
  });
}

// ============================================================
// DETALLE COMPLETO DEL POKEMON
// ============================================================

class PokemonDetail {
  final Pokemon pokemon;

  // Unidades originales de PokeAPI.
  final int height;
  final int weight;

  final PokemonStats stats;
  final PokemonSpeciesInfo species;

  final String? shinySpriteUrl;
  final String? shinyArtworkUrl;

  final DateTime updatedAt;

  final List<PokemonAbility> abilities;
  final List<PokemonEvolution> evolutions;
  final List<PokemonVariant> variants;
  final List<PokemonMove> moves;
  final List<TypeMatchup> matchups;

  PokemonDetail({
    required this.pokemon,
    required this.height,
    required this.weight,
    required this.stats,
    required this.species,
    required this.updatedAt,
    required List<PokemonAbility> abilities,
    required List<PokemonEvolution> evolutions,
    required List<PokemonVariant> variants,
    required List<PokemonMove> moves,
    required List<TypeMatchup> matchups,
    this.shinySpriteUrl,
    this.shinyArtworkUrl,
  }) : abilities = List.unmodifiable(abilities),
       evolutions = List.unmodifiable(evolutions),
       variants = List.unmodifiable(variants),
       moves = List.unmodifiable(moves),
       matchups = List.unmodifiable(matchups);

  int get id => pokemon.id;

  double get heightMeters => height / 10;

  double get weightKilograms => weight / 10;

  bool get hasShiny =>
      (shinyArtworkUrl?.isNotEmpty ?? false) ||
      (shinySpriteUrl?.isNotEmpty ?? false);

  bool get hasEvolutions => evolutions.isNotEmpty;

  List<TypeMatchup> get weaknesses =>
      List.unmodifiable(matchups.where((item) => item.isWeakness));

  List<TypeMatchup> get resistances =>
      List.unmodifiable(matchups.where((item) => item.isResistance));

  List<TypeMatchup> get immunities =>
      List.unmodifiable(matchups.where((item) => item.isImmune));

  /// Versiones disponibles para el Pokemon almacenado.
  List<PokemonVersionGroup> get availableVersionGroups {
    final groups = <int, PokemonVersionGroup>{};

    for (final move in moves) {
      groups[move.versionGroup.id] = move.versionGroup;
    }

    final result = groups.values.toList();

    result.sort((a, b) {
      final byOrder = (b.sortOrder ?? b.id).compareTo(a.sortOrder ?? a.id);

      if (byOrder != 0) {
        return byOrder;
      }

      return b.id.compareTo(a.id);
    });

    return List.unmodifiable(result);
  }

  /// Version mas reciente que tenga movimientos por nivel.
  ///
  /// El metodo predeterminado es level-up; si la version mas reciente
  /// solo tiene TM, tutor o huevo, la lista inicial quedaria vacia.
  /// Si ninguna version tiene level-up, se usa la mas reciente.
  PokemonVersionGroup? get defaultVersionGroup {
    final groups = availableVersionGroups;

    if (groups.isEmpty) {
      return null;
    }

    for (final group in groups) {
      final hasLevelUp = moves.any(
        (move) =>
            move.versionGroup.id == group.id && move.learnMethod == 'level-up',
      );

      if (hasLevelUp) {
        return group;
      }
    }

    return groups.first;
  }

  /// Filtra exclusivamente la version y el metodo elegido.
  ///
  /// El metodo predeterminado es level-up.
  List<PokemonMove> filterMoves({
    required int versionGroupId,
    String method = 'level-up',
    MoveSort sort = MoveSort.level,
  }) {
    final result = moves.where((move) {
      return move.versionGroup.id == versionGroupId &&
          move.learnMethod == method;
    }).toList();

    result.sort((a, b) {
      if (sort == MoveSort.level) {
        final byLevel = a.levelLearned.compareTo(b.levelLearned);

        if (byLevel != 0) {
          return byLevel;
        }
      }

      final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());

      if (byName != 0) {
        return byName;
      }

      final byId = a.id.compareTo(b.id);

      if (byId != 0) {
        return byId;
      }

      return a.levelLearned.compareTo(b.levelLearned);
    });

    return List.unmodifiable(result);
  }
}
