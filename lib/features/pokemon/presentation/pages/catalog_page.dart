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

class _CatalogPageState extends State<CatalogPage> {
  static const _red = Color(0xFFD83333);
  static const _ink = Color(0xFF243042);
  static const _background = Color(0xFFF5F7FB);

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
  bool _filtersExpanded = false;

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
    1: 'Generación I',
    2: 'Generación II',
    3: 'Generación III',
    4: 'Generación IV',
    5: 'Generación V',
    6: 'Generación VI',
    7: 'Generación VII',
    8: 'Generación VIII',
    9: 'Generación IX',
  };

  static const _typeColors = <String, Color>{
    'normal': Color(0xFF929AA2),
    'fire': Color(0xFFFF8542),
    'water': Color(0xFF5096E8),
    'electric': Color(0xFFE1AA14),
    'grass': Color(0xFF48A969),
    'ice': Color(0xFF54B7C4),
    'fighting': Color(0xFFCB5D54),
    'poison': Color(0xFFA365CA),
    'ground': Color(0xFFBD894E),
    'flying': Color(0xFF8299C9),
    'psychic': Color(0xFFE76B9B),
    'bug': Color(0xFF86A83C),
    'rock': Color(0xFFA69766),
    'ghost': Color(0xFF7974AE),
    'dragon': Color(0xFF6D7DD6),
    'dark': Color(0xFF646579),
    'steel': Color(0xFF7193A3),
    'fairy': Color(0xFFDC86B4),
  };

  bool get _hasActiveFilters =>
      _selectedType != null || _selectedGeneration != null;

  bool get _isFiltering => _searchQuery.isNotEmpty || _hasActiveFilters;

  bool get _hasCustomSort => _selectedSort != PokemonSortOrder.numberAsc;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();
    _preferencesStore = CatalogPreferencesStore();

    catalogStream = widget.repository.watchCatalog(limit: 10000, offset: 0);

    unawaited(_restorePreferences());
  }

  // --------------------------------------------------
  // PREFERENCIAS GUARDADAS
  // --------------------------------------------------

  Future<void> _restorePreferences() async {
    final saved = await _preferencesStore.load();

    if (!mounted) return;

    _searchController.text = saved.search;
    _searchQuery = saved.search.trim();
    _selectedType = saved.type;
    _selectedGeneration = saved.generation;
    _selectedSort = saved.sort;

    _preferencesLoaded = true;

    // Abrimos el panel si había filtros u orden activos.
    _filtersExpanded = _hasActiveFilters || _hasCustomSort;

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
    if (value == null || value == _selectedSort) return;

    _selectedSort = value;
    _updateCatalogStream();
    _savePreferences();
  }

  void _clearFilters() {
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
  // BUSCADOR COMPACTO
  // --------------------------------------------------

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      enabled:
          widget.searchRepository != null || widget.filterRepository != null,
      onChanged: _onSearchChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Buscar Pokémon...',
        hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF8490A2)),
        prefixIcon: const Icon(Icons.search, color: _ink),
        suffixIcon: IconButton(
          tooltip: 'Limpiar búsqueda',
          onPressed: () {
            _searchDebounce?.cancel();
            _searchController.clear();
            _searchQuery = '';
            _updateCatalogStream();
            _savePreferences();
          },
          icon: const Icon(Icons.close, size: 19),
        ),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _red, width: 1.5),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FILTROS PLEGABLES
  // --------------------------------------------------

  Widget _buildFilterPanel() {
    final activeCount =
        (_selectedType == null ? 0 : 1) +
        (_selectedGeneration == null ? 0 : 1) +
        (_hasCustomSort ? 1 : 0);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4E9F1)),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() {
                _filtersExpanded = !_filtersExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  const Icon(Icons.tune, color: _ink, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Filtros y ordenación',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                  ),
                  if (activeCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$activeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Icon(
                    _filtersExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: _ink,
                  ),
                ],
              ),
            ),
          ),

          if (_filtersExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _selectedType ?? 'all',
                    isExpanded: true,
                    decoration: _filterDecoration(
                      'Tipo de Pokémon',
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
                        : _onTypeChanged,
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField<int>(
                    initialValue: _selectedGeneration ?? 0,
                    isExpanded: true,
                    decoration: _filterDecoration(
                      'Generación',
                      Icons.layers_outlined,
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: 0,
                        child: Text('Todas las generaciones'),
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
                        : _onGenerationChanged,
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField<PokemonSortOrder>(
                    initialValue: _selectedSort,
                    isExpanded: true,
                    decoration: _filterDecoration(
                      'Ordenar catálogo',
                      Icons.sort,
                    ),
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
                        : _onSortChanged,
                  ),

                  if (_hasActiveFilters || _hasCustomSort)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.restart_alt),
                        label: const Text('Restablecer filtros'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  InputDecoration _filterDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 19),
      filled: true,
      fillColor: _background,
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  // --------------------------------------------------
  // ETIQUETAS DE TIPOS
  // --------------------------------------------------

  Widget _buildTypeBadge(String typeName) {
    final normalized = typeName.toLowerCase();
    final color = _typeColors[normalized] ?? const Color(0xFF64748B);
    final label = _types[normalized] ?? typeName;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
          color: color,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FICHAS DE POKÉMON
  // --------------------------------------------------

  Widget _buildPokemonCard(Pokemon pokemon) {
    final imageUrl = pokemon.artworkUrl ?? pokemon.spriteUrl;

    final primaryType = pokemon.types.isEmpty
        ? 'normal'
        : pokemon.types.first.name.toLowerCase();

    final accent = _typeColors[primaryType] ?? const Color(0xFF929AA2);

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: const BorderSide(color: Color(0xFFE9EDF4)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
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
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Row(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.catching_pokemon,
                      size: 61,
                      color: accent.withValues(alpha: 0.15),
                    ),
                    if (imageUrl == null)
                      const Icon(Icons.catching_pokemon, size: 37)
                    else
                      Padding(
                        padding: const EdgeInsets.all(5),
                        child: CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.contain,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.catching_pokemon),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'REGISTRO #${pokemon.nationalDexNumber.toString().padLeft(3, '0')}',
                      style: const TextStyle(
                        color: Color(0xFF8390A1),
                        letterSpacing: 1,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      pokemon.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        color: _ink,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                      ),
                    ),

                    const SizedBox(height: 9),

                    Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: pokemon.types
                          .map((type) => _buildTypeBadge(type.name))
                          .toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 4),

              const Icon(Icons.chevron_right, color: Color(0xFF9CA8B7)),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // CONTROLES DE SINCRONIZACIÓN
  // --------------------------------------------------

  Widget _buildCatalogActions({required bool busy, required bool hasMore}) {
    return Column(
      children: [
        if (hasMore)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: OutlinedButton.icon(
              onPressed: busy
                  ? null
                  : () {
                      widget.automaticSync.loadMore();
                    },
              icon: const Icon(Icons.download_rounded),
              label: const Text('Cargar más Pokémon'),
            ),
          )
        else
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Todos los Pokémon disponibles están cargados.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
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
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
                  decoration: const BoxDecoration(color: _background),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'EXPLORAR POKÉMON',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Actualizar catálogo',
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              widget.automaticSync.requestSync();
                            },
                            icon: const Icon(
                              Icons.refresh_rounded,
                              color: _red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      _buildSearchField(),
                      const SizedBox(height: 10),
                      _buildFilterPanel(),
                    ],
                  ),
                ),

                Expanded(
                  child: StreamBuilder<List<Pokemon>>(
                    stream: catalogStream,
                    builder: (context, catalogSnapshot) {
                      if (catalogSnapshot.hasError) {
                        return const Center(
                          child: Text('Error al consultar el catálogo local.'),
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
                                    'No se pudo consultar el estado '
                                    'de sincronización.',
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

                                  return Column(
                                    children: [
                                      if (busy)
                                        const LinearProgressIndicator(
                                          minHeight: 2,
                                        ),

                                      if (failed && !busy && !_isFiltering)
                                        _buildErrorMessage(),

                                      Expanded(
                                        child: ListView.builder(
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            8,
                                            16,
                                            18,
                                          ),
                                          itemCount:
                                              pokemons.length +
                                              (_isFiltering ? 0 : 1),
                                          itemBuilder: (context, index) {
                                            if (index == pokemons.length) {
                                              return _buildCatalogActions(
                                                busy: busy,
                                                hasMore: hasMore,
                                              );
                                            }

                                            return _buildPokemonCard(
                                              pokemons[index],
                                            );
                                          },
                                        ),
                                      ),
                                    ],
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

  Widget _buildFilteredEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 60, color: Color(0xFF98A3B3)),
            SizedBox(height: 16),
            Text(
              'No hay coincidencias en tu Pokédex local.',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, color: _ink),
            ),
            SizedBox(height: 8),
            Text(
              'Prueba con otro nombre, tipo o generación.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({required bool busy, required bool failed}) {
    if (busy) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Cargando Pokémon...'),
          ],
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.catching_pokemon, size: 64, color: _red),
            const SizedBox(height: 12),
            Text(
              failed
                  ? 'No se pudo descargar el catálogo. '
                        'Comprueba tu conexión.'
                  : 'Todavía no hay Pokémon guardados.',
              textAlign: TextAlign.center,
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
      content: const Text(
        'No se pudo actualizar. '
        'Los Pokémon guardados siguen disponibles.',
      ),
      leading: const Icon(Icons.warning_amber),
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
}
