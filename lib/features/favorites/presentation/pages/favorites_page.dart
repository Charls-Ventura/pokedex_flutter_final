import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/features/favorites/domain/entities/favorite.dart';
import 'package:pokedex_flutter/features/favorites/domain/repositories/favorite_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_detail_repository.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/pages/pokemon_detail_page.dart';

class FavoritesPage extends StatefulWidget {
  final FavoriteRepository favoriteRepository;
  final PokemonRepository pokemonRepository;
  final PokemonDetailRepository detailRepository;

  const FavoritesPage({
    super.key,
    required this.favoriteRepository,
    required this.pokemonRepository,
    required this.detailRepository,
  });

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late Stream<List<Favorite>> _favoritesStream;
  late Stream<List<Pokemon>> _catalogStream;

  final Set<int> _removingIds = {};

  @override
  void initState() {
    super.initState();

    _favoritesStream = widget.favoriteRepository.watchFavorites();

    _catalogStream = widget.pokemonRepository.watchCatalog(
      limit: 10000,
      offset: 0,
    );
  }

  @override
  void didUpdateWidget(covariant FavoritesPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.favoriteRepository != widget.favoriteRepository) {
      _favoritesStream = widget.favoriteRepository.watchFavorites();
    }

    if (oldWidget.pokemonRepository != widget.pokemonRepository) {
      _catalogStream = widget.pokemonRepository.watchCatalog(
        limit: 10000,
        offset: 0,
      );
    }
  }

  Future<void> _removeFavorite(Pokemon pokemon) async {
    if (_removingIds.contains(pokemon.id)) return;

    setState(() {
      _removingIds.add(pokemon.id);
    });

    try {
      await widget.favoriteRepository.removeFavorite(pokemon.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${pokemon.name.toUpperCase()} eliminado de favoritos.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo eliminar el Pokémon de favoritos.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _removingIds.remove(pokemon.id);
        });
      }
    }
  }

  void _openDetail(Pokemon pokemon) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PokemonDetailPage(
          pokemonId: pokemon.id,
          pokemonName: pokemon.name,
          repository: widget.detailRepository,
          favoriteRepository: widget.favoriteRepository,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border, size: 72),
            SizedBox(height: 16),
            Text(
              'Todavía no tienes Pokémon favoritos.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text(
              'Abre el detalle de un Pokémon y pulsa '
              'Favorito para guardarlo aquí.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPokemonCard(Pokemon pokemon) {
    final imageUrl = pokemon.artworkUrl ?? pokemon.spriteUrl;
    final removing = _removingIds.contains(pokemon.id);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        onTap: () => _openDetail(pokemon),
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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('#${pokemon.nationalDexNumber.toString().padLeft(3, '0')}'),
            const SizedBox(width: 8),
            IconButton(
              key: ValueKey('remove-favorite-${pokemon.id}'),
              tooltip: 'Quitar de favoritos',
              onPressed: removing ? null : () => _removeFavorite(pokemon),
              icon: removing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.favorite, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<Favorite>>(
        stream: _favoritesStream,
        builder: (context, favoritesSnapshot) {
          if (favoritesSnapshot.hasError) {
            return const Center(
              child: Text('No se pudieron consultar los favoritos locales.'),
            );
          }

          if (!favoritesSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final favorites = favoritesSnapshot.data!;

          if (favorites.isEmpty) {
            return _buildEmptyState();
          }

          return StreamBuilder<List<Pokemon>>(
            stream: _catalogStream,
            builder: (context, catalogSnapshot) {
              if (catalogSnapshot.hasError) {
                return const Center(
                  child: Text('No se pudo consultar el catálogo local.'),
                );
              }

              if (!catalogSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final pokemonById = {
                for (final pokemon in catalogSnapshot.data!)
                  pokemon.id: pokemon,
              };

              // Más recientes primero, sin modificar
              // la lista que devuelve el repositorio.
              final orderedFavorites = [...favorites]
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

              final visiblePokemons = orderedFavorites
                  .map((favorite) => pokemonById[favorite.pokemonId])
                  .whereType<Pokemon>()
                  .toList();

              if (visiblePokemons.isEmpty) {
                return const Center(
                  child: Text(
                    'No se encontraron los Pokémon favoritos '
                    'en el catálogo local.',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.favorite),
                        const SizedBox(width: 8),
                        Text(
                          '${visiblePokemons.length} Pokémon favoritos',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      key: const ValueKey('favorites-list'),
                      itemCount: visiblePokemons.length,
                      itemBuilder: (context, index) {
                        return _buildPokemonCard(visiblePokemons[index]);
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
