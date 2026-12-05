import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/core/sync/automatic_sync_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_detail_repository.dart';

import 'pokemon_detail_page.dart';

import 'package:pokedex_flutter/features/favorites/domain/repositories/favorite_repository.dart';

class CatalogPage extends StatefulWidget {
  final PokemonRepository repository;
  final PokemonDetailRepository? detailRepository;
  final FavoriteRepository? favoriteRepository;
  final AutomaticSyncService automaticSync;

  final Stream<SyncMetadata?> paginationStream;
  final Stream<SyncMetadata?> refreshStream;

  const CatalogPage({
    super.key,
    required this.repository,
    this.detailRepository,
    this.favoriteRepository,
    required this.automaticSync,
    required this.paginationStream,
    required this.refreshStream,
  });

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  late final Stream<List<Pokemon>> catalogStream;

  @override
  void initState() {
    super.initState();

    // SQLite continúa siendo la fuente de verdad de la interfaz.
    catalogStream = widget.repository.watchCatalog(limit: 10000, offset: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<Pokemon>>(
        stream: catalogStream,
        builder: (context, catalogSnapshot) {
          if (catalogSnapshot.hasError) {
            return const Center(
              child: Text('Error al consultar la base de datos local.'),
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
                  if (paginationSnapshot.hasError || refreshSnapshot.hasError) {
                    return const Center(
                      child: Text(
                        'No se pudo consultar el estado de sincronización.',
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

                      if (pokemons.isEmpty) {
                        return _buildEmptyState(busy: busy, failed: failed);
                      }

                      return Column(
                        children: [
                          if (failed && !busy) _buildErrorMessage(),

                          if (busy) const LinearProgressIndicator(),

                          Expanded(
                            child: ListView.builder(
                              itemCount: pokemons.length,
                              itemBuilder: (context, index) {
                                return _buildPokemonCard(pokemons[index]);
                              },
                            ),
                          ),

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
    );
  }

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
