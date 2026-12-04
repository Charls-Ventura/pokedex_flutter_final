import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// ============================================================
// CATALOGO PRINCIPAL
// ============================================================

@DataClassName('PokemonRow')
@TableIndex(name: 'idx_pokemon_name', columns: {#name})
@TableIndex(name: 'idx_pokemon_number', columns: {#nationalDexNumber})
class Pokemons extends Table {
  IntColumn get id => integer()();

  IntColumn get nationalDexNumber => integer()();

  TextColumn get name => text()();

  TextColumn get artworkUrl => text().nullable()();

  TextColumn get spriteUrl => text().nullable()();

  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PokemonTypeRow')
class PokemonTypes extends Table {
  IntColumn get id => integer()();

  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class PokemonTypeLinks extends Table {
  IntColumn get pokemonId => integer().references(Pokemons, #id)();

  IntColumn get typeId => integer().references(PokemonTypes, #id)();

  IntColumn get slot => integer()();

  @override
  Set<Column> get primaryKey => {pokemonId, typeId};
}

// ============================================================
// DATOS DEL USUARIO Y SINCRONIZACION
// ============================================================

class Favorites extends Table {
  IntColumn get pokemonId => integer().references(Pokemons, #id)();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {pokemonId};
}

class SyncRecords extends Table {
  TextColumn get resourceKey => text()();

  DateTimeColumn get lastSuccessAt => dateTime().nullable()();

  TextColumn get status => text()();

  TextColumn get paginationMarker => text().nullable()();

  @override
  Set<Column> get primaryKey => {resourceKey};
}

// ============================================================
// DETALLES Y ESTADISTICAS - VERSION 2
// ============================================================

@DataClassName('PokemonDetailRow')
class PokemonDetails extends Table {
  IntColumn get pokemonId => integer().references(Pokemons, #id)();

  IntColumn get height => integer()();

  IntColumn get weight => integer()();

  IntColumn get hp => integer()();

  IntColumn get attack => integer()();

  IntColumn get defense => integer()();

  IntColumn get specialAttack => integer()();

  IntColumn get specialDefense => integer()();

  IntColumn get speed => integer()();

  TextColumn get shinySpriteUrl => text().nullable()();

  TextColumn get shinyArtworkUrl => text().nullable()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {pokemonId};
}

@DataClassName('AbilityRow')
@TableIndex(name: 'idx_ability_name', columns: {#name})
class Abilities extends Table {
  IntColumn get id => integer()();

  TextColumn get name => text()();

  TextColumn get effectSummary => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PokemonAbilityLinkRow')
class PokemonAbilityLinks extends Table {
  IntColumn get pokemonId => integer().references(Pokemons, #id)();

  IntColumn get abilityId => integer().references(Abilities, #id)();

  IntColumn get slot => integer()();

  BoolColumn get isHidden => boolean()();

  @override
  Set<Column> get primaryKey => {pokemonId, abilityId};

  @override
  List<Set<Column>> get uniqueKeys => [
    {pokemonId, slot},
  ];
}

// ============================================================
// ESPECIES - VERSION 3
// ============================================================

@DataClassName('PokemonSpeciesRow')
@TableIndex(name: 'idx_species_evolution_chain', columns: {#evolutionChainId})
class PokemonSpecies extends Table {
  IntColumn get id => integer()();

  TextColumn get name => text()();

  IntColumn get generationId => integer().nullable()();

  IntColumn get evolutionChainId => integer().nullable()();

  TextColumn get genus => text().nullable()();

  TextColumn get description => text().nullable()();

  BoolColumn get isLegendary => boolean()();

  BoolColumn get isMythical => boolean()();

  BoolColumn get isBaby => boolean()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// ============================================================
// GRUPOS HUEVO
// ============================================================

@DataClassName('EggGroupRow')
class EggGroups extends Table {
  IntColumn get id => integer()();

  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SpeciesEggGroupLinkRow')
class SpeciesEggGroupLinks extends Table {
  IntColumn get speciesId => integer().references(PokemonSpecies, #id)();

  IntColumn get eggGroupId => integer().references(EggGroups, #id)();

  @override
  Set<Column> get primaryKey => {speciesId, eggGroupId};
}

// ============================================================
// EVOLUCIONES
// ============================================================

// Una especie puede tener varias evoluciones.
// Cada registro representa una condicion de evolucion.
@DataClassName('PokemonEvolutionRow')
@TableIndex(name: 'idx_evolution_from_species', columns: {#fromSpeciesId})
@TableIndex(name: 'idx_evolution_to_species', columns: {#toSpeciesId})
class PokemonEvolutions extends Table {
  IntColumn get id => integer()();

  IntColumn get fromSpeciesId => integer().references(PokemonSpecies, #id)();

  IntColumn get toSpeciesId => integer().references(PokemonSpecies, #id)();

  TextColumn get trigger => text()();

  IntColumn get minimumLevel => integer().nullable()();

  TextColumn get item => text().nullable()();

  TextColumn get heldItem => text().nullable()();

  TextColumn get timeOfDay => text().nullable()();

  IntColumn get minimumHappiness => integer().nullable()();

  IntColumn get minimumAffection => integer().nullable()();

  IntColumn get minimumBeauty => integer().nullable()();

  TextColumn get knownMove => text().nullable()();

  TextColumn get knownMoveType => text().nullable()();

  TextColumn get location => text().nullable()();

  TextColumn get gender => text().nullable()();

  TextColumn get tradeSpecies => text().nullable()();

  TextColumn get partySpecies => text().nullable()();

  TextColumn get partyType => text().nullable()();

  IntColumn get relativePhysicalStats => integer().nullable()();

  BoolColumn get needsOverworldRain =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get turnUpsideDown =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

// ============================================================
// VARIEDADES Y FORMAS
// ============================================================

// Una variedad puede tener su propio identificador Pokemon,
// tipos, estadisticas y movimientos.
//
// No requiere que la variedad haya aparecido previamente
// en una pagina del catalogo principal.
@DataClassName('PokemonVarietyRow')
@TableIndex(name: 'idx_variety_species', columns: {#speciesId})
class PokemonVarieties extends Table {
  IntColumn get pokemonId => integer()();

  IntColumn get speciesId => integer().references(PokemonSpecies, #id)();

  TextColumn get name => text()();

  BoolColumn get isDefault => boolean()();

  TextColumn get spriteUrl => text().nullable()();

  TextColumn get artworkUrl => text().nullable()();

  TextColumn get shinySpriteUrl => text().nullable()();

  TextColumn get shinyArtworkUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {pokemonId};
}

// Una variedad puede contener varias formas visuales.
@DataClassName('PokemonFormRow')
@TableIndex(name: 'idx_form_pokemon', columns: {#pokemonId})
class PokemonForms extends Table {
  IntColumn get id => integer()();

  IntColumn get pokemonId =>
      integer().references(PokemonVarieties, #pokemonId)();

  TextColumn get name => text()();

  TextColumn get formName => text().nullable()();

  BoolColumn get isDefault => boolean()();

  BoolColumn get isMega => boolean()();

  BoolColumn get isBattleOnly => boolean()();

  TextColumn get spriteUrl => text().nullable()();

  TextColumn get shinySpriteUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Tipos particulares de cada forma.
@DataClassName('PokemonFormTypeLinkRow')
class PokemonFormTypeLinks extends Table {
  IntColumn get formId => integer().references(PokemonForms, #id)();

  IntColumn get typeId => integer().references(PokemonTypes, #id)();

  IntColumn get slot => integer()();

  @override
  Set<Column> get primaryKey => {formId, typeId};

  @override
  List<Set<Column>> get uniqueKeys => [
    {formId, slot},
  ];
}

// ============================================================
// BASE DE DATOS
// ============================================================

@DriftDatabase(
  tables: [
    Pokemons,
    PokemonTypes,
    PokemonTypeLinks,
    Favorites,
    SyncRecords,
    PokemonDetails,
    Abilities,
    PokemonAbilityLinks,
    PokemonSpecies,
    EggGroups,
    SpeciesEggGroupLinks,
    PokemonEvolutions,
    PokemonVarieties,
    PokemonForms,
    PokemonFormTypeLinks,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'pokedex_flutter'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
    },

    onUpgrade: (migrator, from, to) async {
      await transaction(() async {
        // Version 1 -> Version 2.
        if (from < 2 && to >= 2) {
          await migrator.createTable(pokemonDetails);
          await migrator.createTable(abilities);
          await migrator.createTable(pokemonAbilityLinks);

          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_ability_name '
            'ON abilities (name)',
          );
        }

        // Version 2 -> Version 3.
        if (from < 3 && to >= 3) {
          await migrator.createTable(pokemonSpecies);
          await migrator.createTable(eggGroups);
          await migrator.createTable(speciesEggGroupLinks);
          await migrator.createTable(pokemonEvolutions);
          await migrator.createTable(pokemonVarieties);
          await migrator.createTable(pokemonForms);
          await migrator.createTable(pokemonFormTypeLinks);

          await customStatement(
            'CREATE INDEX IF NOT EXISTS '
            'idx_species_evolution_chain '
            'ON pokemon_species (evolution_chain_id)',
          );

          await customStatement(
            'CREATE INDEX IF NOT EXISTS '
            'idx_evolution_from_species '
            'ON pokemon_evolutions (from_species_id)',
          );

          await customStatement(
            'CREATE INDEX IF NOT EXISTS '
            'idx_evolution_to_species '
            'ON pokemon_evolutions (to_species_id)',
          );

          await customStatement(
            'CREATE INDEX IF NOT EXISTS '
            'idx_variety_species '
            'ON pokemon_varieties (species_id)',
          );

          await customStatement(
            'CREATE INDEX IF NOT EXISTS '
            'idx_form_pokemon '
            'ON pokemon_forms (pokemon_id)',
          );
        }
      });
    },

    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
