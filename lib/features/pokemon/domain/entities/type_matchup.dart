class TypeReference {
  final int id;
  final String name;

  const TypeReference({required this.id, required this.name});
}

class TypeDamageRelation {
  final int attackingTypeId;
  final int defendingTypeId;
  final int damageFactor;

  const TypeDamageRelation({
    required this.attackingTypeId,
    required this.defendingTypeId,
    required this.damageFactor,
  });
}

class TypeMatchup {
  final TypeReference attackingType;
  final double multiplier;

  const TypeMatchup({required this.attackingType, required this.multiplier});

  bool get isWeakness => multiplier > 1;

  bool get isResistance => multiplier > 0 && multiplier < 1;

  bool get isImmune => multiplier == 0;

  bool get isNeutral => multiplier == 1;
}

/// Calcula el dano recibido combinando los tipos defensivos.
///
/// No presupone relaciones neutrales cuando faltan datos.
List<TypeMatchup> calculateTypeMatchups({
  required Iterable<int> defendingTypeIds,
  required Iterable<TypeReference> attackingTypes,
  required Iterable<TypeDamageRelation> relations,
}) {
  final defending = defendingTypeIds.toList();

  if (defending.isEmpty ||
      defending.length > 2 ||
      defending.any((id) => id <= 0) ||
      defending.toSet().length != defending.length) {
    throw ArgumentError('Se requieren uno o dos tipos defensivos distintos.');
  }

  final relationMap = <(int, int), int>{};

  for (final relation in relations) {
    if (relation.attackingTypeId <= 0 ||
        relation.defendingTypeId <= 0 ||
        !const [0, 50, 100, 200].contains(relation.damageFactor)) {
      throw ArgumentError('Relacion de dano invalida.');
    }

    final key = (relation.attackingTypeId, relation.defendingTypeId);

    if (relationMap.containsKey(key)) {
      throw ArgumentError('Relacion de dano duplicada.');
    }

    relationMap[key] = relation.damageFactor;
  }

  final results = <TypeMatchup>[];
  final seenTypes = <int>{};

  for (final attacking in attackingTypes) {
    if (attacking.id <= 0 || !seenTypes.add(attacking.id)) {
      throw ArgumentError('Tipo atacante invalido o duplicado.');
    }

    var multiplier = 1.0;

    for (final defendingId in defending) {
      final factor = relationMap[(attacking.id, defendingId)];

      if (factor == null) {
        throw StateError(
          'Falta la relacion de dano '
          '${attacking.id} -> $defendingId.',
        );
      }

      multiplier *= factor / 100;
    }

    results.add(TypeMatchup(attackingType: attacking, multiplier: multiplier));
  }

  results.sort((a, b) {
    final byMultiplier = b.multiplier.compareTo(a.multiplier);

    if (byMultiplier != 0) {
      return byMultiplier;
    }

    return a.attackingType.name.compareTo(b.attackingType.name);
  });

  return List.unmodifiable(results);
}
