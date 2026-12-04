import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/features/favorites/data/local/favorite_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/local/pokemon_detail_local_data_source.dart';
import 'package:pokedex_flutter/features/pokemon/data/models/pokemon_detail_snapshot.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/type_matchup.dart';

final _date = DateTime.utc(2026, 12, 4);

const _electric = PokemonType(id: 13, name: 'electric', slot: 1);

const _version = PokemonVersionGroup(
  id: 25,
  name: 'scarlet-violet',
  generationId: 9,
  sortOrder: 25,
);

const _static = PokemonAbility(id: 9, name: 'static', slot: 1, isHidden: false);

const _lightningRod = PokemonAbility(
  id: 31,
  name: 'lightning-rod',
  slot: 3,
  isHidden: true,
);

const _thunderbolt = PokemonMove(
  id: 85,
  name: 'thunderbolt',
  type: TypeReference(id: 13, name: 'electric'),
  damageClass: 'special',
  power: 90,
  accuracy: 100,
  pp: 15,
  versionGroup: _version,
  learnMethodId: 1,
  learnMethod: 'level-up',
  levelLearned: 36,
);

const _thunderWave = PokemonMove(
  id: 86,
  name: 'thunder-wave',
  damageClass: 'status',
  versionGroup: _version,
  learnMethodId: 4,
  learnMethod: 'machine',
  levelLearned: 0,
);

const _typeNames = [
  'normal',
  'fighting',
  'flying',
  'poison',
  'ground',
  'rock',
  'bug',
  'ghost',
  'steel',
  'fire',
  'water',
  'grass',
  'electric',
  'psychic',
  'ice',
  'dragon',
  'dark',
  'fairy',
];

PokemonSpeciesInfo _species(int id, String name) {
  return PokemonSpeciesInfo(
    id: id,
    name: name,
    generationId: 1,
    evolutionChainId: 10,
    isLegendary: false,
    isMythical: false,
    isBaby: false,
    updatedAt: _date,
    eggGroups: const [
      PokemonEggGroup(id: 5, name: 'ground'),
      PokemonEggGroup(id: 6, name: 'fairy'),
    ],
  );
}

PokemonDetailSnapshot _snapshot({
  String name = 'pikachu',
  List<PokemonAbility> abilities = const [_static, _lightningRod],
  List<PokemonMove> moves = const [_thunderbolt, _thunderWave],
  bool includeAlternateForm = true,
  bool incompleteDamage = false,
}) {
  final attackingTypes = [
    for (var index = 0; index < _typeNames.length; index++)
      TypeReference(id: index + 1, name: _typeNames[index]),
  ];

  final relations = [
    for (final type in attackingTypes)
      TypeDamageRelation(
        attackingTypeId: type.id,
        defendingTypeId: 13,
        damageFactor: switch (type.id) {
          5 => 200,
          3 || 9 || 13 => 50,
          _ => 100,
        },
      ),
  ];

  final matchups = calculateTypeMatchups(
    defendingTypeIds: [13],
    attackingTypes: attackingTypes,
    relations: relations,
  );

  final detail = PokemonDetail(
    pokemon: Pokemon(
      id: 25,
      nationalDexNumber: 25,
      name: name,
      types: [_electric],
      updatedAt: _date,
    ),
    height: 4,
    weight: 60,
    stats: const PokemonStats(
      hp: 35,
      attack: 55,
      defense: 40,
      specialAttack: 50,
      specialDefense: 50,
      speed: 90,
    ),
    species: _species(25, 'pikachu'),
    updatedAt: _date,
    shinySpriteUrl: 'https://example.com/shiny/25.png',
    abilities: abilities,
    evolutions: const [
      PokemonEvolution(
        id: 1,
        from: SpeciesReference(id: 25, name: 'pikachu'),
        to: SpeciesReference(id: 26, name: 'raichu'),
        trigger: 'use-item',
        item: 'thunder-stone',
      ),
    ],
    variants: [
      PokemonVariant(
        pokemonId: 25,
        speciesId: 25,
        name: 'pikachu',
        isDefault: true,
        forms: [
          PokemonFormInfo(
            id: 25,
            pokemonId: 25,
            name: 'pikachu',
            isDefault: true,
            isMega: false,
            isBattleOnly: false,
            types: [_electric],
          ),
          if (includeAlternateForm)
            PokemonFormInfo(
              id: 999,
              pokemonId: 25,
              name: 'pikachu-alternate-test',
              formName: 'alternate-test',
              isDefault: false,
              isMega: false,
              isBattleOnly: false,
              types: [_electric],
            ),
        ],
      ),
    ],
    moves: moves,
    matchups: matchups,
  );

  return PokemonDetailSnapshot(
    detail: detail,
    relatedSpecies: [_species(26, 'raichu')],
    attackingTypes: attackingTypes,
    damageRelations: incompleteDamage ? relations.take(17).toList() : relations,
  );
}

void main() {
  group('Persistencia completa del detalle', () {
    late AppDatabase db;
    late PokemonDetailLocalDataSource local;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());

      local = PokemonDetailLocalDataSource(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('Persiste todas las secciones del detalle', () async {
      await local.saveSnapshot(_snapshot());

      final pokemon = await db.select(db.pokemons).getSingle();

      expect(pokemon.id, 25);
      expect(pokemon.name, 'pikachu');

      final detail = await db.select(db.pokemonDetails).getSingle();

      expect(detail.hp, 35);
      expect(detail.speed, 90);
      expect(detail.height, 4);
      expect(detail.weight, 60);

      expect(detail.shinySpriteUrl, 'https://example.com/shiny/25.png');

      expect(await db.select(db.abilities).get(), hasLength(2));

      final abilities = await db.select(db.pokemonAbilityLinks).get();

      expect(abilities.length, 2);

      expect(abilities.where((row) => row.isHidden).single.abilityId, 31);

      expect(await db.select(db.pokemonSpecies).get(), hasLength(2));

      expect(await db.select(db.eggGroups).get(), hasLength(2));

      expect(await db.select(db.speciesEggGroupLinks).get(), hasLength(4));

      final evolution = await db.select(db.pokemonEvolutions).getSingle();

      expect(evolution.fromSpeciesId, 25);
      expect(evolution.toSpeciesId, 26);
      expect(evolution.item, 'thunder-stone');

      expect(await db.select(db.pokemonVarieties).get(), hasLength(1));

      expect(await db.select(db.pokemonForms).get(), hasLength(2));

      expect(await db.select(db.pokemonFormTypeLinks).get(), hasLength(2));

      expect(await db.select(db.moves).get(), hasLength(2));

      expect(await db.select(db.pokemonMoveLinks).get(), hasLength(2));

      expect(await db.select(db.versionGroups).get(), hasLength(1));

      expect(await db.select(db.moveLearnMethods).get(), hasLength(2));

      expect(await db.select(db.typeDamageRelations).get(), hasLength(18));

      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test('Actualiza relaciones sin duplicados ni perder favoritos', () async {
      await local.saveSnapshot(_snapshot());

      final favorites = FavoriteLocalDataSource(db);

      await favorites.addFavorite(25);

      final original = (await favorites.watchFavorites().first).single;

      final updated = _snapshot(
        name: 'pikachu-updated',
        abilities: const [_static],
        moves: const [_thunderbolt],
        includeAlternateForm: false,
      );

      // Dos actualizaciones consecutivas deben ser idempotentes.
      await local.saveSnapshot(updated);
      await local.saveSnapshot(updated);

      final pokemon = await db.select(db.pokemons).getSingle();

      expect(pokemon.name, 'pikachu-updated');

      expect(await db.select(db.pokemonDetails).get(), hasLength(1));

      final ability = await db.select(db.pokemonAbilityLinks).getSingle();

      expect(ability.abilityId, 9);

      final move = await db.select(db.pokemonMoveLinks).getSingle();

      expect(move.moveId, 85);

      expect(await db.select(db.pokemonForms).get(), hasLength(1));

      expect(await db.select(db.pokemonFormTypeLinks).get(), hasLength(1));

      expect(await db.select(db.typeDamageRelations).get(), hasLength(18));

      final favorite = (await favorites.watchFavorites().first).single;

      expect(favorite.pokemonId, 25);
      expect(favorite.createdAt, original.createdAt);

      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test('Una escritura invalida revierte toda la transaccion', () async {
      await local.saveSnapshot(_snapshot());

      final favorites = FavoriteLocalDataSource(db);

      await favorites.addFavorite(25);

      final invalid = _snapshot(
        name: 'no-debe-guardarse',
        abilities: const [
          _static,
          PokemonAbility(
            id: 31,
            name: 'lightning-rod',
            slot: 1,
            isHidden: true,
          ),
        ],
      );

      // Dos habilidades en el mismo slot violan UNIQUE.
      await expectLater(local.saveSnapshot(invalid), throwsA(isA<Exception>()));

      final pokemon = await db.select(db.pokemons).getSingle();

      expect(pokemon.name, 'pikachu');

      expect(await db.select(db.pokemonAbilityLinks).get(), hasLength(2));

      expect(await db.select(db.pokemonMoveLinks).get(), hasLength(2));

      expect(await db.select(db.favorites).get(), hasLength(1));
    });

    test('Rechaza una matriz de dano incompleta', () async {
      await local.saveSnapshot(_snapshot());

      await expectLater(
        local.saveSnapshot(
          _snapshot(name: 'no-debe-guardarse', incompleteDamage: true),
        ),
        throwsArgumentError,
      );

      final pokemon = await db.select(db.pokemons).getSingle();

      expect(pokemon.name, 'pikachu');

      expect(await db.select(db.typeDamageRelations).get(), hasLength(18));
    });
  });
}
