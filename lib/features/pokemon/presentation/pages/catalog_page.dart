import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/core/sync/automatic_sync_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';

import 'package:pokedex_flutter/features/favorites/domain/repositories/favorite_repository.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_detail_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_search_repository.dart';

import 'pokemon_detail_page.dart';

class CatalogPage extends StatefulWidget {
  final PokemonRepository repository;
  final PokemonDetailRepository? detailRepository;
  final FavoriteRepository? favoriteRepository;
  final PokemonSearchRepository? searchRepository;
  final AutomaticSyncService automaticSync;

  final Stream<SyncMetadata?> paginationStream;
  final Stream<SyncMetadata?> refreshStream;

  const CatalogPage({
    super.key,
    required this.repository,
    this.detailRepository,
    this.favoriteRepository,
    this.searchRepository,
    required this.automaticSync,
    required this.paginationStream,
    required this.refreshStream,
  });

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  // La interfaz siempre observa datos locales de SQLite.
  late Stream<List<Pokemon>> catalogStream;

  // Control de búsqueda con debounce.
  Timer? _searchDebounce;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    catalogStream = widget.repository.watchCatalog(
      limit: 10000,
      offset: 0,
    );
  }

  // BÚSQUEDA LOCAL CON DEBOUNCE

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();

    _searchDebounce = Timer(
      const Duration(milliseconds: 400),
          () {
        if (!mounted) return;

        final query = value.trim();

        if (_searchQuery == query) return;

        setState(() {
          _searchQuery = query;

          if (query.isEmpty || widget.searchRepository == null) {
            catalogStream = widget.repository.watchCatalog(
              limit: 10000,
              offset: 0,
            );
          } else {
            catalogStream = widget.searchRepository!.watchSearchByName(
              name: query,
              limit: 10000,
              offset: 0,
            );
          }
        });
      },
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  // CAMPO DE BÚSQUEDA
  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: TextField(
        enabled: widget.searchRepository != null,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Buscar Pokémon por nombre',
          prefixIcon: const Icon(Icons.search),
          helperText: 'Busca entre los Pokémon descargados',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  // PANTALLA PRINCIPAL
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildSearchField(),

          Expanded(
            child: StreamBuilder<List<Pokemon>>(
              stream: catalogStream,
              builder: (context, catalogSnapshot) {
                if (catalogSnapshot.hasError) {
                  return const Center(
                    child: Text(
                      'Error al consultar la base de datos local.',
                    ),
                  );
                }

                if (!catalogSnapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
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
                                pagination?.status != SyncStatus.exhausted;

                            final failed =
                                pagination?.status == SyncStatus.failed ||
                                    refresh?.status == SyncStatus.failed;

                            // Si estamos buscando y no hay coincidencias,
                            // mostramos un mensaje específico.
                            if (pokemons.isEmpty && _searchQuery.isNotEmpty) {
                              return _buildSearchEmptyState();
                            }

                            // Si todavía no tenemos Pokémon guardados,
                            // mantenemos el estado vacío original.
                            if (pokemons.isEmpty) {
                              return _buildEmptyState(
                                busy: busy,
                                failed: failed,
                              );
                            }

                            return Column(
                              children: [
                                // Los errores remotos no eliminan
                                // los Pokémon ya almacenados.
                                if (failed && !busy && _searchQuery.isEmpty)
                                  _buildErrorMessage(),

                                if (busy)
                                  const LinearProgressIndicator(),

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

                                // Solo mostramos la paginación
                                // cuando estamos viendo el catálogo.
                                if (_searchQuery.isEmpty)
                                  _buildPaginationControls(
                                    busy: busy,
                                    hasMore: hasMore,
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

  // ESTADO SIN RESULTADOS DE BÚSQUEDA
  Widget _buildSearchEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off,
              size: 64,
            ),

            const SizedBox(height: 16),

            Text(
              'No encontramos Pokémon con el nombre '
                  '"$_searchQuery" entre los que tienes descargados.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            const Text(
              'Puedes intentar con otro nombre.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ESTADO VACÍO DEL CATÁLOGO
  Widget _buildEmptyState({
    required bool busy,
    required bool failed,
  }) {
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
            const Icon(
              Icons.catching_pokemon,
              size: 64,
            ),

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

  // MENSAJE DE ERROR DE SINCRONIZACIÓN
  Widget _buildErrorMessage() {
    return MaterialBanner(
      content: const Text(
        'No se pudo actualizar el catálogo. '
            'Se conservan los datos guardados.',
      ),
      leading: const Icon(
        Icons.warning_amber,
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

  // TARJETAS DE POKÉMON
  Widget _buildPokemonCard(Pokemon pokemon) {
    final imageUrl = pokemon.artworkUrl ?? pokemon.spriteUrl;

    final detailRepository = widget.detailRepository;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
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
              ? const Icon(
            Icons.catching_pokemon,
          )
              : CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.contain,
            placeholder: (context, url) {
              return const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              );
            },
            errorWidget: (context, url, error) {
              return const Icon(
                Icons.catching_pokemon,
              );
            },
          ),
        ),

        title: Text(
          pokemon.name.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          pokemon.types.map((type) => type.name).join(' / '),
        ),

        trailing: Text(
          '#${pokemon.nationalDexNumber.toString().padLeft(3, '0')}',
        ),
      ),
    );
  }

  // BOTONES DE SINCRONIZACIÓN Y PAGINACIÓN
  Widget _buildPaginationControls({
    required bool busy,
    required bool hasMore,
  }) {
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
              icon: const Icon(
                Icons.refresh,
              ),
              label: const Text('Actualizar'),
            ),

            if (hasMore)
              ElevatedButton.icon(
                onPressed: busy
                    ? null
                    : () {
                  widget.automaticSync.loadMore();
                },
                icon: const Icon(
                  Icons.download,
                ),
                label: const Text('Cargar más Pokémon'),
              )
            else
              const Text(
                'No hay más Pokémon para descargar.',
              ),
          ],
        ),
      ),
    );
  }
}
