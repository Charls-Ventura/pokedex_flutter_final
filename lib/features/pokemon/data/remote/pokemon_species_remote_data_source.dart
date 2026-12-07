import 'dart:convert';

import 'package:pokedex_flutter/core/errors/failures.dart';
import 'package:pokedex_flutter/core/network/graphql_client.dart';

import '../../domain/entities/pokemon_detail.dart';
import '../../domain/entities/pokemon_type.dart';

class PokemonSpeciesBundle {
  final PokemonSpeciesInfo species;
  final List<PokemonSpeciesInfo> relatedSpecies;
  final List<PokemonEvolution> evolutions;
  final List<PokemonVariant> variants;

  PokemonSpeciesBundle({
    required this.species,
    required List<PokemonSpeciesInfo> relatedSpecies,
    required List<PokemonEvolution> evolutions,
    required List<PokemonVariant> variants,
  }) : relatedSpecies = List.unmodifiable(relatedSpecies),
       evolutions = List.unmodifiable(evolutions),
       variants = List.unmodifiable(variants);
}

class PokemonSpeciesRemoteDataSource {
  final GraphqlClient client;
  final DateTime Function() _now;

  PokemonSpeciesRemoteDataSource(this.client, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const String speciesQuery = r'''
    query PokemonSpeciesDetail($id: Int!) {
      species: pokemonspecies(where: {id: {_eq: $id}}) {
        ...SpeciesFields

        chain: evolutionchain {
          id
          members: pokemonspecies(order_by: {id: asc}) {
            ...SpeciesFields

            evolutions: pokemonevolutions(order_by: {id: asc}) {
              id
              evolved_species_id
              min_level
              min_happiness
              min_affection
              min_beauty
              time_of_day
              relative_physical_stats
              needs_overworld_rain
              turn_upside_down

              trigger: evolutiontrigger { name }
              item { name }
              heldItem: ItemByHeldItemId { name }
              knownMove: move { name }
              knownMoveType: type { name }
              location { name }
              gender { name }
              tradeSpecies: PokemonspecyByTradeSpeciesId { name }
              partySpecies: PokemonspecyByPartySpeciesId { name }
              partyType: TypeByPartyTypeId { name }
            }
          }
        }

        variants: pokemons(order_by: {id: asc}) {
          id
          name
          is_default

          sprites: pokemonsprites {
            sprites
          }

          forms: pokemonforms(order_by: {id: asc}) {
            id
            pokemon_id
            name
            form_name
            is_default
            is_mega
            is_battle_only

            sprites: pokemonformsprites {
              sprites
            }

            types: pokemonformtypes(order_by: {slot: asc}) {
              slot
              type { id name }
            }
          }
        }
      }
    }

    fragment SpeciesFields on pokemonspecies {
      id
      name
      generation_id
      evolution_chain_id
      evolves_from_species_id
      is_legendary
      is_mythical
      is_baby
      gender_rate
      hatch_counter

      namesEs: pokemonspeciesnames(
        where: {language_id: {_eq: 7}}
        order_by: {id: asc}
        limit: 1
      ) {
        genus
      }

      namesEn: pokemonspeciesnames(
        where: {language_id: {_eq: 9}}
        order_by: {id: asc}
        limit: 1
      ) {
        genus
      }

      descriptionsEs: pokemonspeciesflavortexts(
        where: {language_id: {_eq: 7}}
        order_by: {version_id: desc}
        limit: 1
      ) {
        flavor_text
      }

      descriptionsEn: pokemonspeciesflavortexts(
        where: {language_id: {_eq: 9}}
        order_by: {version_id: desc}
        limit: 1
      ) {
        flavor_text
      }

      eggGroups: pokemonegggroups {
        egggroup {
          id
          name
        }
      }
    }
  ''';

  Future<PokemonSpeciesBundle> fetchSpecies(
    int speciesId, {
    required int pokemonId,
  }) async {
    if (speciesId <= 0 || pokemonId <= 0) {
      throw ArgumentError('Identificadores invalidos.');
    }

    final data = await client.query(speciesQuery, variables: {'id': speciesId});

    final rows = _rows(data['species']);

    if (rows.length != 1) {
      _invalid('No se encontro una especie unica.');
    }

    final root = rows.single;
    final now = _now().toUtc();

    final species = _parseSpecies(root, now);

    if (species.id != speciesId) {
      _invalid('La especie recibida no coincide.');
    }

    final members = <int, PokemonSpeciesInfo>{};
    final rawMembers = <int, Map<String, dynamic>>{};

    final chainValue = root['chain'];

    if (chainValue != null) {
      final chain = _object(chainValue);

      if (_id(chain['id']) != species.evolutionChainId) {
        _invalid('La cadena evolutiva no coincide.');
      }

      for (final row in _rows(chain['members'])) {
        final member = _parseSpecies(row, now);

        if (member.evolutionChainId != species.evolutionChainId ||
            members.containsKey(member.id)) {
          _invalid('Miembro de cadena invalido o duplicado.');
        }

        members[member.id] = member;
        rawMembers[member.id] = row;
      }

      if (!members.containsKey(speciesId)) {
        _invalid('La cadena no incluye la especie solicitada.');
      }
    } else if (species.evolutionChainId != null) {
      _invalid('Falta la cadena evolutiva.');
    }

    final evolutions = <PokemonEvolution>[];
    final evolutionIds = <int>{};

    for (final entry in rawMembers.entries) {
      final target = members[entry.key]!;
      final parentId = _optionalInt(entry.value['evolves_from_species_id']);

      final conditions = _rows(entry.value['evolutions']);

      if (parentId == null) {
        continue;
      }

      final parent = members[parentId];

      if (parent == null || parent.id == target.id) {
        _invalid('Especie de origen invalida.');
      }

      if (conditions.isEmpty) {
        _invalid('Faltan condiciones de evolucion.');
      }

      for (final row in conditions) {
        final evolutionId = _id(row['id']);

        if (!evolutionIds.add(evolutionId) ||
            _id(row['evolved_species_id']) != target.id) {
          _invalid('Evolucion invalida o duplicada.');
        }

        evolutions.add(
          PokemonEvolution(
            id: evolutionId,
            from: SpeciesReference(id: parent.id, name: parent.name),
            to: SpeciesReference(id: target.id, name: target.name),
            // Marcador explicito si la API no registra un trigger.
            trigger: _relatedName(row['trigger']) ?? 'unknown',
            minimumLevel: _optionalInt(row['min_level']),
            minimumHappiness: _optionalInt(row['min_happiness']),
            minimumAffection: _optionalInt(row['min_affection']),
            minimumBeauty: _optionalInt(row['min_beauty']),
            timeOfDay: _optionalText(row['time_of_day']),
            item: _relatedName(row['item']),
            heldItem: _relatedName(row['heldItem']),
            knownMove: _relatedName(row['knownMove']),
            knownMoveType: _relatedName(row['knownMoveType']),
            location: _relatedName(row['location']),
            gender: _relatedName(row['gender']),
            tradeSpecies: _relatedName(row['tradeSpecies']),
            partySpecies: _relatedName(row['partySpecies']),
            partyType: _relatedName(row['partyType']),
            relativePhysicalStats: _optionalInt(row['relative_physical_stats']),
            needsOverworldRain: _optionalFlag(row['needs_overworld_rain']),
            turnUpsideDown: _optionalFlag(row['turn_upside_down']),
          ),
        );
      }
    }

    _validateChain(rawMembers);

    final variants = _parseVariants(root['variants'], species.id);

    if (!variants.any((variant) => variant.pokemonId == pokemonId)) {
      _invalid('La variedad solicitada no pertenece a la especie.');
    }

    evolutions.sort((a, b) => a.id.compareTo(b.id));

    return PokemonSpeciesBundle(
      species: species,
      relatedSpecies: members.values
          .where((member) => member.id != speciesId)
          .toList(),
      evolutions: evolutions,
      variants: variants,
    );
  }

  void _validateChain(Map<int, Map<String, dynamic>> members) {
    if (members.isEmpty) {
      return;
    }

    var roots = 0;

    for (final row in members.values) {
      if (row['evolves_from_species_id'] == null) {
        roots++;
      }
    }

    if (roots != 1) {
      _invalid('La cadena debe tener una especie raiz.');
    }

    for (final id in members.keys) {
      final visited = <int>{};
      int? current = id;

      while (current != null) {
        if (!visited.add(current)) {
          _invalid('La cadena evolutiva contiene un ciclo.');
        }

        final row = members[current];

        if (row == null) {
          _invalid('La cadena evolutiva esta incompleta.');
        }

        current = _optionalInt(row['evolves_from_species_id']);
      }
    }
  }

  PokemonSpeciesInfo _parseSpecies(Map<String, dynamic> row, DateTime now) {
    final groups = <PokemonEggGroup>[];
    final ids = <int>{};

    for (final entry in _rows(row['eggGroups'])) {
      final group = _object(entry['egggroup']);
      final id = _id(group['id']);

      if (!ids.add(id)) {
        _invalid('Grupo huevo duplicado.');
      }

      groups.add(PokemonEggGroup(id: id, name: _text(group['name'])));
    }

    return PokemonSpeciesInfo(
      id: _id(row['id']),
      name: _text(row['name']),
      generationId: _optionalInt(row['generation_id']),
      evolutionChainId: _optionalInt(row['evolution_chain_id']),
      genus:
          _localized(row['namesEs'], 'genus') ??
          _localized(row['namesEn'], 'genus'),
      description:
          _localized(row['descriptionsEs'], 'flavor_text') ??
          _localized(row['descriptionsEn'], 'flavor_text'),
      isLegendary: _flag(row['is_legendary']),
      isMythical: _flag(row['is_mythical']),
      isBaby: _flag(row['is_baby']),
      genderRate: _optionalInt(row['gender_rate']),
      hatchCounter: _optionalInt(row['hatch_counter']),
      updatedAt: now,
      eggGroups: groups,
    );
  }

  List<PokemonVariant> _parseVariants(Object? value, int speciesId) {
    final variants = <PokemonVariant>[];
    final variantIds = <int>{};
    final formIds = <int>{};

    for (final row in _rows(value)) {
      final id = _id(row['id']);

      if (!variantIds.add(id)) {
        _invalid('Variedad duplicada.');
      }

      final sprites = _sprites(row['sprites']);
      final other = sprites['other'];

      final artwork = other == null ? <String, dynamic>{} : _object(other);

      final officialValue = artwork['official-artwork'];

      final official = officialValue == null
          ? <String, dynamic>{}
          : _object(officialValue);

      final forms = <PokemonFormInfo>[];

      for (final form in _rows(row['forms'])) {
        final formId = _id(form['id']);

        if (!formIds.add(formId) || _id(form['pokemon_id']) != id) {
          _invalid('Forma invalida o duplicada.');
        }

        final formSprites = _sprites(form['sprites']);

        forms.add(
          PokemonFormInfo(
            id: formId,
            pokemonId: id,
            name: _text(form['name']),
            formName: _optionalText(form['form_name']),
            isDefault: _flag(form['is_default']),
            isMega: _flag(form['is_mega']),
            isBattleOnly: _flag(form['is_battle_only']),
            spriteUrl: _url(formSprites['front_default']),
            shinySpriteUrl: _url(formSprites['front_shiny']),
            types: _parseFormTypes(form['types']),
          ),
        );
      }

      variants.add(
        PokemonVariant(
          pokemonId: id,
          speciesId: speciesId,
          name: _text(row['name']),
          isDefault: _flag(row['is_default']),
          spriteUrl: _url(sprites['front_default']),
          artworkUrl: _url(official['front_default']),
          shinySpriteUrl: _url(sprites['front_shiny']),
          shinyArtworkUrl: _url(official['front_shiny']),
          forms: forms,
        ),
      );
    }

    if (variants.isEmpty ||
        variants.where((row) => row.isDefault).length != 1) {
      _invalid('La especie no contiene una variedad principal unica.');
    }

    variants.sort((a, b) {
      if (a.isDefault != b.isDefault) {
        return a.isDefault ? -1 : 1;
      }

      return a.pokemonId.compareTo(b.pokemonId);
    });

    return variants;
  }

  List<PokemonType> _parseFormTypes(Object? value) {
    final result = <PokemonType>[];
    final ids = <int>{};
    final slots = <int>{};

    for (final row in _rows(value)) {
      final type = _object(row['type']);
      final id = _id(type['id']);
      final slot = _id(row['slot']);

      if (slot > 2 || !ids.add(id) || !slots.add(slot)) {
        _invalid('Tipos de forma invalidos.');
      }

      result.add(PokemonType(id: id, name: _text(type['name']), slot: slot));
    }

    result.sort((a, b) => a.slot.compareTo(b.slot));

    return result;
  }

  Map<String, dynamic> _sprites(Object? value) {
    final rows = _rows(value);

    if (rows.isEmpty) {
      return {};
    }

    if (rows.length != 1) {
      _invalid('Registros de sprites duplicados.');
    }

    var sprites = rows.single['sprites'];

    if (sprites == null) {
      return {};
    }

    if (sprites is String) {
      try {
        sprites = jsonDecode(sprites);
      } on FormatException {
        _invalid('JSON de sprites invalido.');
      }
    }

    return _object(sprites);
  }

  String? _localized(Object? value, String field) {
    final rows = _rows(value);

    if (rows.isEmpty) {
      return null;
    }

    final text = _optionalText(rows.first[field]);

    return text?.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String? _relatedName(Object? value) {
    if (value == null) {
      return null;
    }

    return _text(_object(value)['name']);
  }

  String? _url(Object? value) {
    final text = _optionalText(value);

    if (text == null) {
      return null;
    }

    final uri = Uri.tryParse(text);

    if (uri == null ||
        !const ['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      _invalid('URL de imagen invalida.');
    }

    return text;
  }

  int _id(Object? value) {
    if (value is! int || value <= 0) {
      _invalid('Identificador invalido.');
    }

    return value;
  }

  int? _optionalInt(Object? value) {
    if (value == null) {
      return null;
    }

    if (value is! int) {
      _invalid('Numero invalido.');
    }

    return value;
  }

  bool _flag(Object? value) {
    if (value is! bool) {
      _invalid('Valor booleano invalido.');
    }

    return value;
  }

  bool _optionalFlag(Object? value) {
    return value == null ? false : _flag(value);
  }

  String _text(Object? value) {
    final text = _optionalText(value);

    if (text == null) {
      _invalid('Texto obligatorio ausente.');
    }

    return text;
  }

  String? _optionalText(Object? value) {
    if (value == null) {
      return null;
    }

    if (value is! String) {
      _invalid('Texto invalido.');
    }

    final text = value.trim();

    return text.isEmpty ? null : text;
  }

  Map<String, dynamic> _object(Object? value) {
    if (value is! Map<String, dynamic>) {
      _invalid('Objeto invalido.');
    }

    return value;
  }

  List<Map<String, dynamic>> _rows(Object? value) {
    if (value is! List) {
      _invalid('Lista invalida.');
    }

    return value.map(_object).toList();
  }

  Never _invalid(String message) {
    throw InvalidResponseFailure(message);
  }
}
