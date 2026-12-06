import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/core/sync/automatic_sync_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';

import 'package:pokedex_flutter/features/favorites/domain/repositories/favorite_repository.dart';

import 'package:pokedex_flutter/features/pokemon/data/local/catalog_preferences_store.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/catalog_preferences.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon_sort_order.dart';

import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_detail_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_filter_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_search_repository.dart';

import 'pokemon_detail_page.dart';

class CatalogPage extends StatefulWidget {
  final PokemonRepository repository;
  final PokemonDetailRepository? detailRepository;
  final FavoriteRepository? favoriteRepository;
  final PokemonSearchRepository? searchRepository;
  final PokemonFilterRepository? filterRepository;

  final AutomaticSyncService automaticSync;
  final Stream<SyncMetadata?> paginationStream;
  final Stream<SyncMetadata?> refreshStream;

  const CatalogPage({
    super.key,
    required this.repository,
    this.detailRepository,
    this.favoriteRepository,
    this.searchRepository,
    this.filterRepository,
    required this.automaticSync,
    required this.paginationStream,
    required this.refreshStream,
  });

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

// Representa un grupo visual de Pokémon.
class _CatalogSection {
  final String title;
  final String subtitle;
  final List<Pokemon> pokemons;

  const _CatalogSection({
    required this.title,
    required this.subtitle,
    required this.pokemons,
  });
}

class _CatalogPageState extends State<CatalogPage> {
  // --------------------------------------------------
  // COLORES DEL DISEÑO
  // --------------------------------------------------

  static const _background = Color(0xFF090B10);
  static const _surface = Color(0xFF181B24);
  static const _border = Color(0xFF343946);
  static const _red = Color(0xFFE53935);
  static const _muted = Color(0xFFADB6C7);

  // --------------------------------------------------
  // ESTADO
  // --------------------------------------------------

  late Stream<List<Pokemon>> catalogStream;

  late final TextEditingController _searchController;
  late final CatalogPreferencesStore _preferencesStore;

  Timer? _searchDebounce;
  Future<void> _pendingSave = Future<void>.value();

  String _searchQuery = '';
  String? _selectedType;
  int? _selectedGeneration;

  PokemonSortOrder _selectedSort = PokemonSortOrder.numberAsc;

  bool _preferencesLoaded = false;

  // --------------------------------------------------
  // TIPOS Y GENERACIONES
  // --------------------------------------------------

  static const _types = <String, String>{
    'normal': 'Normal',
    'fire': 'Fuego',
    'water': 'Agua',
    'electric': 'Eléctrico',
    'grass': 'Planta',
    'ice': 'Hielo',
    'fighting': 'Lucha',
    'poison': 'Veneno',
    'ground': 'Tierra',
    'flying': 'Volador',
    'psychic': 'Psíquico',
    'bug': 'Bicho',
    'rock': 'Roca',
    'ghost': 'Fantasma',
    'dragon': 'Dragón',
    'dark': 'Siniestro',
    'steel': 'Acero',
    'fairy': 'Hada',
  };

  static const _generations = <int, String>{
    1: 'Kanto · Gen. I',
    2: 'Johto · Gen. II',
    3: 'Hoenn · Gen. III',
    4: 'Sinnoh · Gen. IV',
    5: 'Teselia · Gen. V',
    6: 'Kalos · Gen. VI',
    7: 'Alola · Gen. VII',
    8: 'Galar / Hisui · Gen. VIII',
    9: 'Paldea · Gen. IX',
  };

  static const _typeColors = <String, Color>{
    'normal': Color(0xFF9CA3A8),
    'fire': Color(0xFFEF593D),
    'water': Color(0xFF238DDF),
    'electric': Color(0xFFF2C94C),
    'grass': Color(0xFF43B658),
    'ice': Color(0xFF66C7CF),
    'fighting': Color(0xFFD46A51),
    'poison': Color(0xFFAB69D3),
    'ground': Color(0xFFCB9B58),
    'flying': Color(0xFF8AADD9),
    'psychic': Color(0xFFEE71A3),
    'bug': Color(0xFF8DAE3C),
    'rock': Color(0xFFB7A374),
    'ghost': Color(0xFF8066B5),
    'dragon': Color(0xFF6578D6),
    'dark': Color(0xFF6F6B83),
    'steel': Color(0xFF789BA9),
    'fairy': Color(0xFFE68EBF),
  };

  bool get _hasActiveFilters =>
      _selectedType != null || _selectedGeneration != null;

  bool get _isFiltering => _searchQuery.isNotEmpty || _hasActiveFilters;

  bool get _hasCustomSort => _selectedSort != PokemonSortOrder.numberAsc;

  int get _activeFilterCount =>
      (_selectedType == null ? 0 : 1) +
      (_selectedGeneration == null ? 0 : 1) +
      (_hasCustomSort ? 1 : 0);

  // --------------------------------------------------
  // INICIALIZACIÓN
  // --------------------------------------------------

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();
    _preferencesStore = CatalogPreferencesStore();

    catalogStream = widget.repository.watchCatalog(limit: 10000, offset: 0);

    unawaited(_restorePreferences());
  }

  Future<void> _restorePreferences() async {
    final saved = await _preferencesStore.load();

    if (!mounted) return;

    _searchController.text = saved.search;
    _searchQuery = saved.search.trim();
    _selectedType = saved.type;
    _selectedGeneration = saved.generation;
    _selectedSort = saved.sort;

    _preferencesLoaded = true;
    _updateCatalogStream();
  }

  void _savePreferences() {
    if (!_preferencesLoaded) return;

    final snapshot = CatalogPreferences(
      search: _searchController.text.trim(),
      type: _selectedType,
      generation: _selectedGeneration,
      sort: _selectedSort,
    );

    _pendingSave = _pendingSave
        .then((_) => _preferencesStore.save(snapshot))
        .catchError((Object error, StackTrace stackTrace) {
          debugPrint('Error guardando preferencias: $error');
        });
  }

  // --------------------------------------------------
  // CONSULTAS LOCALES
  // --------------------------------------------------

  void _updateCatalogStream() {
    setState(() {
      if (!_isFiltering && !_hasCustomSort) {
        catalogStream = widget.repository.watchCatalog(limit: 10000, offset: 0);
      } else if (widget.filterRepository != null) {
        catalogStream = widget.filterRepository!.watchFilteredCatalog(
          name: _searchQuery,
          type: _selectedType,
          generation: _selectedGeneration,
          sort: _selectedSort,
          limit: 10000,
          offset: 0,
        );
      } else if (_searchQuery.isNotEmpty && widget.searchRepository != null) {
        catalogStream = widget.searchRepository!.watchSearchByName(
          name: _searchQuery,
          limit: 10000,
          offset: 0,
        );
      } else {
        catalogStream = widget.repository.watchCatalog(limit: 10000, offset: 0);
      }
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;

      final query = value.trim();

      if (_searchQuery != query) {
        _searchQuery = query;
        _updateCatalogStream();
      }

      _savePreferences();
    });
  }

  void _onTypeChanged(String? value) {
    _selectedType = value == 'all' ? null : value;

    _updateCatalogStream();
    _savePreferences();
  }

  void _onGenerationChanged(int? value) {
    _selectedGeneration = value == 0 ? null : value;

    _updateCatalogStream();
    _savePreferences();
  }

  void _onSortChanged(PokemonSortOrder? value) {
    if (value == null || value == _selectedSort) {
      return;
    }

    _selectedSort = value;

    _updateCatalogStream();
    _savePreferences();
  }

  void _resetFilters() {
    _selectedType = null;
    _selectedGeneration = null;
    _selectedSort = PokemonSortOrder.numberAsc;

    _updateCatalogStream();
    _savePreferences();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _savePreferences();
    _searchController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // BÚSQUEDA
  // --------------------------------------------------

  Widget _buildSearchField() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: TextField(
        controller: _searchController,
        enabled:
            widget.searchRepository != null || widget.filterRepository != null,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Buscar Pokémon...',
          hintStyle: const TextStyle(color: _muted, fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: _muted),
          suffixIcon: IconButton(
            tooltip: 'Limpiar búsqueda',
            icon: const Icon(Icons.close, color: _muted, size: 19),
            onPressed: () {
              _searchDebounce?.cancel();
              _searchController.clear();
              _searchQuery = '';

              _updateCatalogStream();
              _savePreferences();
            },
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // PANEL INFERIOR DE FILTROS
  // --------------------------------------------------

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, refreshSheet) {
            return SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: _muted,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'FILTROS Y ORDENACIÓN',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Personaliza tu Pokédex local.',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),

                    const SizedBox(height: 22),

                    DropdownButtonFormField<String>(
                      key: ValueKey('type-${_selectedType ?? 'all'}'),
                      initialValue: _selectedType ?? 'all',
                      dropdownColor: _surface,
                      isExpanded: true,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: _filterDecoration(
                        'Tipo',
                        Icons.category_outlined,
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: 'all',
                          child: Text('Todos los tipos'),
                        ),
                        ..._types.entries.map(
                          (entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        ),
                      ],
                      onChanged: widget.filterRepository == null
                          ? null
                          : (value) {
                              _onTypeChanged(value);
                              refreshSheet(() {});
                            },
                    ),

                    const SizedBox(height: 14),

                    DropdownButtonFormField<int>(
                      key: ValueKey('gen-${_selectedGeneration ?? 0}'),
                      initialValue: _selectedGeneration ?? 0,
                      dropdownColor: _surface,
                      isExpanded: true,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: _filterDecoration(
                        'Región de origen / generación',
                        Icons.public,
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: 0,
                          child: Text('Todas las regiones'),
                        ),
                        ..._generations.entries.map(
                          (entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        ),
                      ],
                      onChanged: widget.filterRepository == null
                          ? null
                          : (value) {
                              _onGenerationChanged(value);
                              refreshSheet(() {});
                            },
                    ),

                    const SizedBox(height: 14),

                    DropdownButtonFormField<PokemonSortOrder>(
                      key: ValueKey('sort-${_selectedSort.name}'),
                      initialValue: _selectedSort,
                      dropdownColor: _surface,
                      isExpanded: true,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: _filterDecoration('Ordenación', Icons.sort),
                      items: const [
                        DropdownMenuItem(
                          value: PokemonSortOrder.numberAsc,
                          child: Text('Número: ascendente'),
                        ),
                        DropdownMenuItem(
                          value: PokemonSortOrder.numberDesc,
                          child: Text('Número: descendente'),
                        ),
                        DropdownMenuItem(
                          value: PokemonSortOrder.nameAsc,
                          child: Text('Nombre: A-Z'),
                        ),
                        DropdownMenuItem(
                          value: PokemonSortOrder.nameDesc,
                          child: Text('Nombre: Z-A'),
                        ),
                        DropdownMenuItem(
                          value: PokemonSortOrder.totalDesc,
                          child: Text('Estadísticas: mayor a menor'),
                        ),
                        DropdownMenuItem(
                          value: PokemonSortOrder.totalAsc,
                          child: Text('Estadísticas: menor a mayor'),
                        ),
                      ],
                      onChanged: widget.filterRepository == null
                          ? null
                          : (value) {
                              _onSortChanged(value);
                              refreshSheet(() {});
                            },
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              _resetFilters();
                              refreshSheet(() {});
                            },
                            child: const Text('Restablecer'),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: _red,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              Navigator.of(sheetContext).pop();
                            },
                            child: const Text('Listo'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _filterDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _muted),
      prefixIcon: Icon(icon, color: _muted, size: 20),
      filled: true,
      fillColor: _background,
      isDense: true,
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: _border),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: _red),
        borderRadius: BorderRadius.circular(12),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildFilterButton() {
    return OutlinedButton.icon(
      onPressed: _openFilters,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: _activeFilterCount > 0
            ? const Color(0xFF78252B)
            : _surface,
        side: BorderSide(color: _activeFilterCount > 0 ? _red : _border),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
      icon: const Icon(Icons.tune, size: 19),
      label: Text(
        _activeFilterCount == 0 ? 'Filtros' : 'Filtros ($_activeFilterCount)',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }

  // --------------------------------------------------
  // ENCABEZADO COMPACTO
  // --------------------------------------------------

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: const BoxDecoration(
        color: _background,
        border: Border(bottom: BorderSide(color: _border)),
      ),
      child: Column(
        children: [
          _buildSearchField(),

          const SizedBox(height: 10),

          Row(
            children: [
              _buildFilterButton(),

              const SizedBox(width: 10),

              const Expanded(
                child: Text(
                  'CATÁLOGO NACIONAL',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),

              IconButton(
                tooltip: 'Actualizar catálogo',
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  widget.automaticSync.requestSync();
                },
                icon: const Icon(Icons.refresh, color: _red),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // REGIONES DE ORIGEN
  // --------------------------------------------------

  int _generationForDex(int number) {
    if (number <= 151) return 1;
    if (number <= 251) return 2;
    if (number <= 386) return 3;
    if (number <= 493) return 4;
    if (number <= 649) return 5;
    if (number <= 721) return 6;
    if (number <= 809) return 7;
    if (number <= 905) return 8;
    if (number <= 1025) return 9;

    return 0;
  }

  String _regionName(int generation) {
    return switch (generation) {
      1 => 'KANTO',
      2 => 'JOHTO',
      3 => 'HOENN',
      4 => 'SINNOH',
      5 => 'TESELIA',
      6 => 'KALOS',
      7 => 'ALOLA',
      8 => 'GALAR / HISUI',
      9 => 'PALDEA',
      _ => 'OTRAS ESPECIES',
    };
  }

  String _generationLabel(int generation) {
    return switch (generation) {
      1 => 'Generación I',
      2 => 'Generación II',
      3 => 'Generación III',
      4 => 'Generación IV',
      5 => 'Generación V',
      6 => 'Generación VI',
      7 => 'Generación VII',
      8 => 'Generación VIII',
      9 => 'Generación IX',
      _ => 'Sin clasificación',
    };
  }

  List<_CatalogSection> _buildSections(List<Pokemon> pokemons) {
    // Agrupamos por origen solo cuando estamos
    // ordenando por número nacional.
    final groupByRegion =
        _selectedSort == PokemonSortOrder.numberAsc ||
        _selectedSort == PokemonSortOrder.numberDesc;

    if (!groupByRegion) {
      return [
        _CatalogSection(
          title: 'RESULTADOS',
          subtitle: '${pokemons.length} Pokémon',
          pokemons: pokemons,
        ),
      ];
    }

    final groups = <int, List<Pokemon>>{};

    for (final pokemon in pokemons) {
      final generation = _generationForDex(pokemon.nationalDexNumber);

      groups.putIfAbsent(generation, () => <Pokemon>[]).add(pokemon);
    }

    return groups.entries.map((entry) {
      return _CatalogSection(
        title: _regionName(entry.key),
        subtitle:
            '${_generationLabel(entry.key)} · '
            '${entry.value.length} descargados',
        pokemons: entry.value,
      );
    }).toList();
  }

  // --------------------------------------------------
  // ETIQUETAS DE TIPO
  // --------------------------------------------------

  Widget _buildTypeBadge(String typeName) {
    final normalized = typeName.toLowerCase();

    final color = _typeColors[normalized] ?? const Color(0xFF64748B);

    final label = _types[normalized] ?? typeName;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        border: Border.all(color: color.withValues(alpha: 0.85)),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          height: 1,
          shadows: [Shadow(color: color, blurRadius: 4)],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // TARJETA DE POKÉMON
  // --------------------------------------------------

  Widget _buildPokemonCard(Pokemon pokemon) {
    final imageUrl = pokemon.artworkUrl ?? pokemon.spriteUrl;

    final primaryType = pokemon.types.isEmpty
        ? 'normal'
        : pokemon.types.first.name.toLowerCase();

    final accent = _typeColors[primaryType] ?? const Color(0xFF929AA2);

    final topColor = Color.lerp(_surface, accent, 0.47)!;

    final bottomColor = Color.lerp(_background, accent, 0.18)!;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: widget.detailRepository == null
            ? null
            : () {
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => PokemonDetailPage(
                      pokemonId: pokemon.id,
                      pokemonName: pokemon.name,
                      repository: widget.detailRepository!,
                      favoriteRepository: widget.favoriteRepository,
                    ),
                  ),
                );
              },
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topColor, bottomColor],
            ),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: accent.withValues(alpha: 0.50)),
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'N.º ${pokemon.nationalDexNumber.toString().padLeft(3, '0')}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              const SizedBox(height: 3),

              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: Icon(
                        Icons.catching_pokemon,
                        size: 64,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),

                    if (imageUrl == null)
                      const Center(
                        child: Icon(
                          Icons.catching_pokemon,
                          color: Colors.white70,
                          size: 42,
                        ),
                      )
                    else
                      CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.contain,
                        placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        errorWidget: (context, url, error) => const Center(
                          child: Icon(
                            Icons.catching_pokemon,
                            color: Colors.white70,
                            size: 40,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 4),

              Text(
                pokemon.name.toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),

              const SizedBox(height: 6),

              Wrap(
                alignment: WrapAlignment.center,
                spacing: 3,
                runSpacing: 3,
                children: pokemon.types.map((type) {
                  return _buildTypeBadge(type.name);
                }).toList(),
              ),

              const SizedBox(height: 2),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ENCABEZADO POR REGIÓN
  // --------------------------------------------------

  Widget _buildSectionHeader(_CatalogSection section) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 19, 2, 12),
      child: Row(
        children: [
          const Icon(Icons.catching_pokemon, color: _red, size: 19),

          const SizedBox(width: 7),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),

                Text(
                  section.subtitle,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // CUADRÍCULA ADAPTABLE
  // --------------------------------------------------

  Widget _buildPokemonGrid(
    List<Pokemon> pokemons, {
    required bool busy,
    required bool hasMore,
    required bool failed,
  }) {
    final sections = _buildSections(pokemons);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final columns = width >= 700
            ? 5
            : width >= 560
            ? 4
            : width >= 350
            ? 3
            : 2;

        final ratio = columns == 2 ? 0.76 : 0.61;

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              sliver: SliverMainAxisGroup(
                slivers: [
                  // Indicador de sincronización.
                  if (busy)
                    const SliverToBoxAdapter(
                      child: LinearProgressIndicator(minHeight: 2),
                    ),

                  // Mensaje de error de actualización.
                  if (failed && !_isFiltering)
                    SliverToBoxAdapter(child: _buildErrorMessage()),

                  // Secciones organizadas por región.
                  for (final section in sections) ...[
                    SliverToBoxAdapter(child: _buildSectionHeader(section)),

                    SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: ratio,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        return _buildPokemonCard(section.pokemons[index]);
                      }, childCount: section.pokemons.length),
                    ),
                  ],

                  // Controles al final del catálogo.
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: _isFiltering
                            ? const Text(
                                'Resultados del catálogo descargado',
                                style: TextStyle(color: _muted, fontSize: 12),
                              )
                            : hasMore
                            ? OutlinedButton.icon(
                                onPressed: busy
                                    ? null
                                    : () {
                                        widget.automaticSync.loadMore();
                                      },
                                icon: const Icon(Icons.download),
                                label: const Text('Cargar más Pokémon'),
                              )
                            : const Text(
                                'No hay más Pokémon para descargar.',
                                style: TextStyle(color: _muted, fontSize: 12),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // --------------------------------------------------
  // ESTADOS VACÍOS Y ERRORES
  // --------------------------------------------------

  Widget _buildFilteredEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, color: _muted, size: 56),

            SizedBox(height: 16),

            Text(
              'No encontramos coincidencias.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),

            SizedBox(height: 8),

            Text(
              'Prueba con otro nombre, tipo o región.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({required bool busy, required bool failed}) {
    if (busy) {
      return const Center(child: CircularProgressIndicator());
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.catching_pokemon, color: _red, size: 60),

            const SizedBox(height: 12),

            Text(
              failed
                  ? 'No se pudo actualizar el catálogo.'
                  : 'Todavía no hay Pokémon descargados.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),

            const SizedBox(height: 16),

            FilledButton(
              onPressed: () {
                widget.automaticSync.requestSync();
              },
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return MaterialBanner(
      backgroundColor: const Color(0xFF35231F),
      leading: const Icon(Icons.warning_amber, color: Colors.orangeAccent),
      content: const Text(
        'No se pudo actualizar. '
        'Los datos locales siguen disponibles.',
        style: TextStyle(color: Colors.white),
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.automaticSync.requestSync();
          },
          child: const Text('Reintentar'),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // PANTALLA PRINCIPAL
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: !_preferencesLoaded
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildToolbar(),

                Expanded(
                  child: StreamBuilder<List<Pokemon>>(
                    stream: catalogStream,
                    builder: (context, catalogSnapshot) {
                      if (catalogSnapshot.hasError) {
                        return const Center(
                          child: Text(
                            'Error al consultar SQLite.',
                            style: TextStyle(color: Colors.white),
                          ),
                        );
                      }

                      if (!catalogSnapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final pokemons = catalogSnapshot.data!;

                      return StreamBuilder<SyncMetadata?>(
                        stream: widget.paginationStream,
                        builder: (context, paginationSnapshot) {
                          return StreamBuilder<SyncMetadata?>(
                            stream: widget.refreshStream,
                            builder: (context, refreshSnapshot) {
                              if (paginationSnapshot.hasError ||
                                  refreshSnapshot.hasError) {
                                return const Center(
                                  child: Text(
                                    'No se pudo consultar '
                                    'la sincronización.',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                );
                              }

                              return StreamBuilder<bool>(
                                stream: widget.automaticSync.busyChanges,
                                initialData: widget.automaticSync.isBusy,
                                builder: (context, busySnapshot) {
                                  final pagination = paginationSnapshot.data;
                                  final refresh = refreshSnapshot.data;

                                  final busy = busySnapshot.data ?? false;

                                  final hasMore =
                                      pagination?.status !=
                                      SyncStatus.exhausted;

                                  final failed =
                                      pagination?.status == SyncStatus.failed ||
                                      refresh?.status == SyncStatus.failed;

                                  if (pokemons.isEmpty && _isFiltering) {
                                    return _buildFilteredEmptyState();
                                  }

                                  if (pokemons.isEmpty) {
                                    return _buildEmptyState(
                                      busy: busy,
                                      failed: failed,
                                    );
                                  }

                                  return _buildPokemonGrid(
                                    pokemons,
                                    busy: busy,
                                    hasMore: hasMore,
                                    failed: failed,
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
