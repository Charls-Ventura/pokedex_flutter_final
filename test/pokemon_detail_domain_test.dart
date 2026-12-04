import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/type_matchup.dart';

const _stats = PokemonStats(
  hp: 35,
  attack: 55,
  defense: 40,
  specialAttack: 50,
  specialDefense: 50,
  speed: 90,
);

const _oldVersion = PokemonVersionGroup(
  id: 18,
  name: 'ultra-sun-ultra-moon',
  generationId: 7,
  sortOrder: 18,
);

const _newVersion = PokemonVersionGroup(
  id: 25,
  name: 'scarlet-violet',
  generationId: 9,
  sortOrder: 25,
);

const _moves = [
  PokemonMove(
    id: 85,
    name: 'thunderbolt',
    versionGroup: _newVersion,
    learnMethodId: 1,
    learnMethod: 'level-up',
    levelLearned: 36,
  ),
  PokemonMove(
    id: 45,
    name: 'growl',
    versionGroup: _newVersion,
    learnMethodId: 1,
    learnMethod: 'level-up',
    levelLearned: 5,
  ),
  PokemonMove(
    id: 84,
    name: 'thunder-shock',
    versionGroup: _newVersion,
    learnMethodId: 1,
    learnMethod: 'level-up',
    levelLearned: 1,
  ),
  PokemonMove(
    id: 86,
    name: 'thunder-wave',
    versionGroup: _newVersion,
    learnMethodId: 4,
    learnMethod: 'machine',
    levelLearned: 0,
    damageClass: 'status',
  ),
  PokemonMove(
    id: 84,
    name: 'thunder-shock',
    versionGroup: _oldVersion,
    learnMethodId: 1,
    learnMethod: 'level-up',
    levelLearned: 1,
  ),
];

PokemonDetail _detail({
  List<PokemonMove> moves = const [],
  List<PokemonAbility> abilities = const [],
  List<PokemonEvolution> evolutions = const [],
  List<PokemonVariant> variants = const [],
  List<TypeMatchup> matchups = const [],
  String? shinySpriteUrl,
}) {
  return PokemonDetail(
    pokemon: Pokemon(
      id: 25,
      nationalDexNumber: 25,
      name: 'pikachu',
      types: [const PokemonType(id: 13, name: 'electric', slot: 1)],
    ),
    height: 4,
    weight: 60,
    stats: _stats,
    species: PokemonSpeciesInfo(
      id: 25,
      name: 'pikachu',
      generationId: 1,
      isLegendary: false,
      isMythical: false,
      isBaby: false,
      updatedAt: DateTime.utc(2026, 12, 4),
      eggGroups: [
        const PokemonEggGroup(id: 5, name: 'ground'),
        const PokemonEggGroup(id: 6, name: 'fairy'),
      ],
    ),
    updatedAt: DateTime.utc(2026, 12, 4),
    abilities: abilities,
    evolutions: evolutions,
    variants: variants,
    moves: moves,
    matchups: matchups,
    shinySpriteUrl: shinySpriteUrl,
  );
}

void main() {
  group('Detalle del Pokemon', () {
    test('Calcula estadisticas totales y unidades fisicas', () {
      final detail = _detail();

      expect(detail.id, 25);
      expect(detail.stats.total, 320);
      expect(detail.heightMeters, 0.4);
      expect(detail.weightKilograms, 6.0);

      expect(detail.stats.values, {
        'HP': 35,
        'Atk': 55,
        'Def': 40,
        'SpA': 50,
        'SpD': 50,
        'Spe': 90,
      });

      expect(detail.species.eggGroups.length, 2);
      expect(detail.hasShiny, isFalse);
      expect(detail.hasEvolutions, isFalse);
    });

    test('Protege las colecciones del dominio', () {
      final abilities = [
        const PokemonAbility(id: 9, name: 'static', slot: 1, isHidden: false),
        const PokemonAbility(
          id: 31,
          name: 'lightning-rod',
          slot: 3,
          isHidden: true,
        ),
      ];

      final detail = _detail(abilities: abilities);

      abilities.clear();

      expect(detail.abilities.length, 2);

      expect(
        detail.abilities.where((ability) => ability.isHidden).single.id,
        31,
      );

      expect(() => detail.abilities.clear(), throwsA(isA<UnsupportedError>()));

      expect(
        () => detail.species.eggGroups.clear(),
        throwsA(isA<UnsupportedError>()),
      );

      expect(
        () => detail.stats.values.clear(),
        throwsA(isA<UnsupportedError>()),
      );
    });

    test('Selecciona el grupo de versiones mas reciente', () {
      final detail = _detail(moves: _moves);

      expect(detail.availableVersionGroups.map((group) => group.id).toList(), [
        25,
        18,
      ]);

      expect(detail.defaultVersionGroup?.id, 25);

      expect(_detail().defaultVersionGroup, isNull);
    });

    test('Filtra y ordena movimientos sin mezclar versiones', () {
      final detail = _detail(moves: _moves);

      final byLevel = detail.filterMoves(versionGroupId: 25);

      expect(byLevel.map((move) => move.id).toList(), [84, 45, 85]);

      final byName = detail.filterMoves(
        versionGroupId: 25,
        sort: MoveSort.name,
      );

      expect(byName.map((move) => move.name).toList(), [
        'growl',
        'thunder-shock',
        'thunderbolt',
      ]);

      final machine = detail.filterMoves(versionGroupId: 25, method: 'machine');

      expect(machine.single.id, 86);
      expect(machine.single.power, isNull);

      final old = detail.filterMoves(versionGroupId: 18);

      expect(old.single.id, 84);

      expect(detail.filterMoves(versionGroupId: 999), isEmpty);
    });

    test('Representa ramas evolutivas y recursos shiny', () {
      const eevee = SpeciesReference(id: 133, name: 'eevee');

      final detail = _detail(
        shinySpriteUrl: 'https://example.com/shiny/25.png',
        evolutions: [
          const PokemonEvolution(
            id: 1,
            from: eevee,
            to: SpeciesReference(id: 134, name: 'vaporeon'),
            trigger: 'use-item',
            item: 'water-stone',
          ),
          const PokemonEvolution(
            id: 2,
            from: eevee,
            to: SpeciesReference(id: 135, name: 'jolteon'),
            trigger: 'use-item',
            item: 'thunder-stone',
          ),
        ],
      );

      expect(detail.hasShiny, isTrue);
      expect(detail.hasEvolutions, isTrue);

      expect(detail.evolutions.map((evolution) => evolution.from.id).toSet(), {
        133,
      });

      expect(detail.evolutions.map((evolution) => evolution.to.id).toSet(), {
        134,
        135,
      });
    });
  });

  group('Efectividad de tipos', () {
    test('Calcula debilidades resistencias e inmunidades', () {
      const attackingTypes = [
        TypeReference(id: 6, name: 'rock'),
        TypeReference(id: 12, name: 'grass'),
        TypeReference(id: 5, name: 'ground'),
        TypeReference(id: 13, name: 'electric'),
        TypeReference(id: 1, name: 'normal'),
      ];

      const relations = [
        TypeDamageRelation(
          attackingTypeId: 6,
          defendingTypeId: 10,
          damageFactor: 200,
        ),
        TypeDamageRelation(
          attackingTypeId: 6,
          defendingTypeId: 3,
          damageFactor: 200,
        ),
        TypeDamageRelation(
          attackingTypeId: 12,
          defendingTypeId: 10,
          damageFactor: 50,
        ),
        TypeDamageRelation(
          attackingTypeId: 12,
          defendingTypeId: 3,
          damageFactor: 50,
        ),
        TypeDamageRelation(
          attackingTypeId: 5,
          defendingTypeId: 10,
          damageFactor: 200,
        ),
        TypeDamageRelation(
          attackingTypeId: 5,
          defendingTypeId: 3,
          damageFactor: 0,
        ),
        TypeDamageRelation(
          attackingTypeId: 13,
          defendingTypeId: 10,
          damageFactor: 100,
        ),
        TypeDamageRelation(
          attackingTypeId: 13,
          defendingTypeId: 3,
          damageFactor: 200,
        ),
        TypeDamageRelation(
          attackingTypeId: 1,
          defendingTypeId: 10,
          damageFactor: 100,
        ),
        TypeDamageRelation(
          attackingTypeId: 1,
          defendingTypeId: 3,
          damageFactor: 100,
        ),
      ];

      // Charizard: fuego y volador.
      final matchups = calculateTypeMatchups(
        defendingTypeIds: [10, 3],
        attackingTypes: attackingTypes,
        relations: relations,
      );

      expect(
        {for (final item in matchups) item.attackingType.name: item.multiplier},
        {
          'rock': 4.0,
          'electric': 2.0,
          'normal': 1.0,
          'grass': 0.25,
          'ground': 0.0,
        },
      );

      expect(
        matchups.where((item) => item.isNeutral).single.attackingType.name,
        'normal',
      );

      final detail = _detail(matchups: matchups);

      expect(detail.weaknesses.length, 2);
      expect(detail.resistances.single.multiplier, 0.25);
      expect(detail.immunities.single.multiplier, 0.0);
    });

    test('No inventa relaciones de dano ausentes', () {
      expect(
        () => calculateTypeMatchups(
          defendingTypeIds: [10, 3],
          attackingTypes: [const TypeReference(id: 6, name: 'rock')],
          relations: [
            const TypeDamageRelation(
              attackingTypeId: 6,
              defendingTypeId: 10,
              damageFactor: 200,
            ),
          ],
        ),
        throwsStateError,
      );
    });

    test('Rechaza factores y relaciones invalidas', () {
      const rock = TypeReference(id: 6, name: 'rock');

      const relation = TypeDamageRelation(
        attackingTypeId: 6,
        defendingTypeId: 10,
        damageFactor: 200,
      );

      expect(
        () => calculateTypeMatchups(
          defendingTypeIds: [10, 10],
          attackingTypes: [rock],
          relations: [relation],
        ),
        throwsArgumentError,
      );

      expect(
        () => calculateTypeMatchups(
          defendingTypeIds: [10],
          attackingTypes: [rock],
          relations: [relation, relation],
        ),
        throwsArgumentError,
      );

      expect(
        () => calculateTypeMatchups(
          defendingTypeIds: [10],
          attackingTypes: [rock],
          relations: [
            const TypeDamageRelation(
              attackingTypeId: 6,
              defendingTypeId: 10,
              damageFactor: 400,
            ),
          ],
        ),
        throwsArgumentError,
      );
    });
  });
}
