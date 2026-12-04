import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// Tabla principal del catálogo.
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

// Tipos disponibles.
@DataClassName('PokemonTypeRow')
class PokemonTypes extends Table {
  IntColumn get id => integer()();

  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};
}

// Relación entre Pokémon y tipos.
class PokemonTypeLinks extends Table {
  IntColumn get pokemonId => integer().references(Pokemons, #id)();

  IntColumn get typeId => integer().references(PokemonTypes, #id)();

  IntColumn get slot => integer()();

  @override
  Set<Column> get primaryKey => {pokemonId, typeId};
}

// Favoritos guardados por el usuario.
class Favorites extends Table {
  IntColumn get pokemonId => integer().references(Pokemons, #id)();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {pokemonId};
}

// Metadatos de sincronización.
class SyncRecords extends Table {
  TextColumn get resourceKey => text()();

  DateTimeColumn get lastSuccessAt => dateTime().nullable()();

  TextColumn get status => text()();

  TextColumn get paginationMarker => text().nullable()();

  @override
  Set<Column> get primaryKey => {resourceKey};
}

// Información ampliada de cada Pokémon.
//
// La ausencia de un registro indica que el detalle
// todavía no se ha descargado.
@DataClassName('PokemonDetailRow')
class PokemonDetails extends Table {
  IntColumn get pokemonId => integer().references(Pokemons, #id)();

  // Unidades originales de PokeAPI.
  IntColumn get height => integer()();

  IntColumn get weight => integer()();

  // Estadísticas base.
  IntColumn get hp => integer()();

  IntColumn get attack => integer()();

  IntColumn get defense => integer()();

  IntColumn get specialAttack => integer()();

  IntColumn get specialDefense => integer()();

  IntColumn get speed => integer()();

  // Recursos gráficos alternativos.
  TextColumn get shinySpriteUrl => text().nullable()();

  TextColumn get shinyArtworkUrl => text().nullable()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {pokemonId};
}

// Habilidades oficiales del catálogo.
@DataClassName('AbilityRow')
@TableIndex(name: 'idx_ability_name', columns: {#name})
class Abilities extends Table {
  IntColumn get id => integer()();

  TextColumn get name => text()();

  TextColumn get effectSummary => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// Relación entre Pokémon y habilidades.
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
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'pokedex_flutter'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
    },

    onUpgrade: (migrator, from, to) async {
      // Migración no destructiva desde la versión anterior.
      await transaction(() async {
        if (from < 2 && to >= 2) {
          await migrator.createTable(pokemonDetails);

          await migrator.createTable(abilities);

          await migrator.createTable(pokemonAbilityLinks);

          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_ability_name '
            'ON abilities (name)',
          );
        }
      });
    },

    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
