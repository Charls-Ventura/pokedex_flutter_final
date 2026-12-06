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
  late Stream<List<Pokemon>> catalogStream;

  late final TextEditingController _searchController;
  late final CatalogPreferencesStore _preferencesStore;

  Timer? _searchDebounce;

  String _searchQuery = '';
  String? _selectedType;
  int? _selectedGeneration;

  PokemonSortOrder _selectedSort = PokemonSortOrder.numberAsc;

  // Evita mostrar controles con valores incorrectos
  // mientras se cargan las preferencias.
  bool _preferencesLoaded = false;

  // Serializa los guardados para que una escritura
  // anterior no sobrescriba una preferencia más nueva.
  Future<void> _pendingSave = Future<void>.value();

  static const Map<String, String> _types = {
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

  static const Map<int, String> _generations = {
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

  bool get _hasActiveFilters =>
      _selectedType != null || _selectedGeneration != null;

  bool get _isFiltering => _searchQuery.isNotEmpty || _hasActiveFilters;

  bool get _hasCustomSort => _selectedSort != PokemonSortOrder.numberAsc;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController();
    _preferencesStore = CatalogPreferencesStore();

    // SQLite continúa siendo la fuente de verdad.
    catalogStream = widget.repository.watchCatalog(limit: 10000, offset: 0);

    // Restaurar las preferencias guardadas.
    unawaited(_restorePreferences());
  }

  // --------------------------------------------------
  // RESTAURAR PREFERENCIAS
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

    _updateCatalogStream();
  }

  // --------------------------------------------------
  // GUARDAR PREFERENCIAS
  // --------------------------------------------------

  void _savePreferences() {
    if (!_preferencesLoaded) return;

    final preferences = CatalogPreferences(
      search: _searchController.text.trim(),
      type: _selectedType,
      generation: _selectedGeneration,
      sort: _selectedSort,
    );

    _pendingSave = _pendingSave
        .then((_) {
          return _preferencesStore.save(preferences);
        })
        .catchError((Object error, StackTrace stackTrace) {
          debugPrint('No se pudieron guardar las preferencias: $error');
        });
  }

  // --------------------------------------------------
  // ACTUALIZAR CONSULTA DEL CATÁLOGO
  // --------------------------------------------------

  void _updateCatalogStream() {
    setState(() {
      if (!_isFiltering && !_hasCustomSort) {
        // Catálogo sin criterios especiales.
        catalogStream = widget.repository.watchCatalog(limit: 10000, offset: 0);
      } else if (widget.filterRepository != null) {
        // Búsqueda, filtros y ordenación combinados.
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

  // --------------------------------------------------
  // BÚSQUEDA CON DEBOUNCE DE 400 MS
  // --------------------------------------------------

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

  // --------------------------------------------------
  // CAMBIAR FILTROS
  // --------------------------------------------------

  void _onTypeChanged(String? value) {
    final newType = value == 'all' ? null : value;

    if (_selectedType == newType) return;

    _selectedType = newType;

    _updateCatalogStream();
    _savePreferences();
  }

  void _onGenerationChanged(int? value) {
    final newGeneration = value == 0 ? null : value;

    if (_selectedGeneration == newGeneration) return;

    _selectedGeneration = newGeneration;

    _updateCatalogStream();
    _savePreferences();
  }

  // --------------------------------------------------
  // CAMBIAR ORDENACIÓN
  // --------------------------------------------------

  void _onSortChanged(PokemonSortOrder? value) {
    if (value == null || value == _selectedSort) return;

    _selectedSort = value;

    _updateCatalogStream();
    _savePreferences();
  }

  // --------------------------------------------------
  // LIBERAR RECURSOS
  // --------------------------------------------------

  @override
  void dispose() {
    _searchDebounce?.cancel();

    // Captura el último texto, incluso si el usuario
    // salió antes de completarse el debounce.
    _savePreferences();

    _searchController.dispose();

    super.dispose();
  }

  // --------------------------------------------------
  // CAMPO DE BÚSQUEDA
  // --------------------------------------------------

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: TextField(
        controller: _searchController,
        enabled:
            widget.searchRepository != null || widget.filterRepository != null,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Buscar Pokémon por nombre',
          prefixIcon: const Icon(Icons.search),
          helperText: 'Busca entre los Pokémon descargados',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FILTROS POR TIPO Y GENERACIÓN
  // --------------------------------------------------

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          DropdownButton<String>(
            value: _selectedType ?? 'all',
            onChanged: widget.filterRepository == null ? null : _onTypeChanged,
            items: [
              const DropdownMenuItem<String>(
                value: 'all',
                child: Text('Todos los tipos'),
              ),
              ..._types.entries.map(
                (entry) => DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                ),
              ),
            ],
          ),

          DropdownButton<int>(
            value: _selectedGeneration ?? 0,
            onChanged: widget.filterRepository == null
                ? null
                : _onGenerationChanged,
            items: [
              const DropdownMenuItem<int>(
                value: 0,
                child: Text('Todas las generaciones'),
              ),
              ..._generations.entries.map(
                (entry) => DropdownMenuItem<int>(
                  value: entry.key,
                  child: Text(entry.value),
                ),
              ),
            ],
          ),

          if (_hasActiveFilters)
            TextButton.icon(
              onPressed: () {
                _selectedType = null;
                _selectedGeneration = null;

                _updateCatalogStream();
                _savePreferences();
              },
              icon: const Icon(Icons.filter_alt_off),
              label: const Text('Limpiar filtros'),
            ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SELECTOR DE ORDENACIÓN
  // --------------------------------------------------

  Widget _buildSortControl() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.sort, size: 20),
          const SizedBox(width: 8),
          const Text('Ordenar:'),
          const SizedBox(width: 12),

          Expanded(
            child: DropdownButton<PokemonSortOrder>(
              isExpanded: true,
              value: _selectedSort,
              onChanged: widget.filterRepository == null
                  ? null
                  : _onSortChanged,
              items: const [
                DropdownMenuItem(
                  value: PokemonSortOrder.numberAsc,
                  child: Text('Número: menor a mayor'),
                ),
                DropdownMenuItem(
                  value: PokemonSortOrder.numberDesc,
                  child: Text('Número: mayor a menor'),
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
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // PANTALLA PRINCIPAL
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: !_preferencesLoaded
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildSearchField(),
                _buildFilters(),
                _buildSortControl(),

                Expanded(
                  child: StreamBuilder<List<Pokemon>>(
                    stream: catalogStream,
                    builder: (context, catalogSnapshot) {
                      if (catalogSnapshot.hasError) {
                        return const Center(
                          child: Text(
                            'Error al consultar '
                            'la base de datos local.',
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
                                      if (failed && !busy && !_isFiltering)
                                        _buildErrorMessage(),

                                      if (busy) const LinearProgressIndicator(),

                                      Expanded(
                                        child: ListView.builder(
                                          itemCount: pokemons.length,
                                          itemBuilder: (context, index) {
                                            return _buildPokemonCard(
                                              pokemons[index],
                                            );
                                          },
                                        ),
                                      ),

                                      if (!_isFiltering)
                                        _buildPaginationControls(
                                          busy: busy,
                                          hasMore: hasMore,
                                        )
                                      else
                                        const Padding(
                                          padding: EdgeInsets.all(8),
                                          child: Text(
                                            'Resultados del catálogo local',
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

  // --------------------------------------------------
  // SIN RESULTADOS DE BÚSQUEDA O FILTROS
  // --------------------------------------------------

  Widget _buildFilteredEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 64),
            SizedBox(height: 16),
            Text(
              'No encontramos Pokémon con estos criterios '
              'entre los que tienes descargados.',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12),
            Text(
              'Prueba con otro nombre, tipo o generación.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ESTADO VACÍO
  // --------------------------------------------------

  Widget _buildEmptyState({required bool busy, required bool failed}) {
    if (busy) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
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
            const Icon(Icons.catching_pokemon, size: 64),
            const SizedBox(height: 12),
            Text(
              failed
                  ? 'No se pudo descargar el catálogo. '
                        'Comprueba tu conexión e inténtalo nuevamente.'
                  : 'Todavía no hay Pokémon guardados.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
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

  // --------------------------------------------------
  // ERROR DE SINCRONIZACIÓN
  // --------------------------------------------------

  Widget _buildErrorMessage() {
    return MaterialBanner(
      content: const Text(
        'No se pudo actualizar el catálogo. '
        'Se conservan los datos guardados.',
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

  // --------------------------------------------------
  // TARJETAS DE POKÉMON
  // --------------------------------------------------

  Widget _buildPokemonCard(Pokemon pokemon) {
    final imageUrl = pokemon.artworkUrl ?? pokemon.spriteUrl;

    final detailRepository = widget.detailRepository;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        onTap: detailRepository == null
            ? null
            : () {
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => PokemonDetailPage(
                      pokemonId: pokemon.id,
                      pokemonName: pokemon.name,
                      repository: detailRepository,
                      favoriteRepository: widget.favoriteRepository,
                    ),
                  ),
                );
              },

        leading: SizedBox(
          width: 64,
          height: 64,
          child: imageUrl == null
              ? const Icon(Icons.catching_pokemon)
              : CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) {
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  },
                  errorWidget: (context, url, error) {
                    return const Icon(Icons.catching_pokemon);
                  },
                ),
        ),

        title: Text(
          pokemon.name.toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        subtitle: Text(pokemon.types.map((type) => type.name).join(' / ')),

        trailing: Text(
          '#${pokemon.nationalDexNumber.toString().padLeft(3, '0')}',
        ),
      ),
    );
  }

  // --------------------------------------------------
  // PAGINACIÓN Y SINCRONIZACIÓN
  // --------------------------------------------------

  Widget _buildPaginationControls({required bool busy, required bool hasMore}) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            TextButton.icon(
              onPressed: busy
                  ? null
                  : () {
                      widget.automaticSync.requestSync();
                    },
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar'),
            ),

            if (hasMore)
              ElevatedButton.icon(
                onPressed: busy
                    ? null
                    : () {
                        widget.automaticSync.loadMore();
                      },
                icon: const Icon(Icons.download),
                label: const Text('Cargar más Pokémon'),
              )
            else
              const Text('No hay más Pokémon para descargar.'),
          ],
        ),
      ),
    );
  }
}
