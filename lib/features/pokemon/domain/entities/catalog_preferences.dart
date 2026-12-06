import 'pokemon_sort_order.dart';

class CatalogPreferences {
  final String search;
  final String? type;
  final int? generation;
  final PokemonSortOrder sort;

  const CatalogPreferences({
    this.search = '',
    this.type,
    this.generation,
    this.sort = PokemonSortOrder.numberAsc,
  });

  static const _allowedTypes = {
    'normal',
    'fire',
    'water',
    'electric',
    'grass',
    'ice',
    'fighting',
    'poison',
    'ground',
    'flying',
    'psychic',
    'bug',
    'rock',
    'ghost',
    'dragon',
    'dark',
    'steel',
    'fairy',
  };

  Map<String, dynamic> toJson() {
    return {
      'search': search,
      'type': type,
      'generation': generation,
      'sort': sort.name,
    };
  }

  factory CatalogPreferences.fromJson(Map<String, dynamic> json) {
    final rawSearch = json['search'];
    final rawType = json['type'];
    final rawGeneration = json['generation'];
    final rawSort = json['sort'];

    final savedSort = PokemonSortOrder.values.firstWhere(
      (value) => value.name == rawSort,
      orElse: () => PokemonSortOrder.numberAsc,
    );

    return CatalogPreferences(
      search: rawSearch is String ? rawSearch : '',
      type: rawType is String && _allowedTypes.contains(rawType)
          ? rawType
          : null,
      generation:
          rawGeneration is int && rawGeneration >= 1 && rawGeneration <= 9
          ? rawGeneration
          : null,
      sort: savedSort,
    );
  }
}
