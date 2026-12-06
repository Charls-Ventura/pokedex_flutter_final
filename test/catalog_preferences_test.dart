import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/catalog_preferences.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_sort_order.dart';

void main() {
  test('Convierte preferencias a JSON y las recupera', () {
    const original = CatalogPreferences(
      search: 'char',
      type: 'fire',
      generation: 1,
      sort: PokemonSortOrder.nameDesc,
    );

    final recovered = CatalogPreferences.fromJson(original.toJson());

    expect(recovered.search, 'char');
    expect(recovered.type, 'fire');
    expect(recovered.generation, 1);
    expect(recovered.sort, PokemonSortOrder.nameDesc);
  });

  test('Usa valores seguros si las preferencias no son válidas', () {
    final recovered = CatalogPreferences.fromJson({
      'search': 123,
      'type': 'invalid',
      'generation': 99,
      'sort': 'unknown',
    });

    expect(recovered.search, '');
    expect(recovered.type, isNull);
    expect(recovered.generation, isNull);
    expect(recovered.sort, PokemonSortOrder.numberAsc);
  });
}
