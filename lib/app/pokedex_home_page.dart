import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/core/sync/automatic_sync_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';

import 'package:pokedex_flutter/features/favorites/domain/repositories/favorite_repository.dart';
import 'package:pokedex_flutter/features/favorites/presentation/pages/favorites_page.dart';

import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_detail_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_search_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_filter_repository.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/pages/catalog_page.dart';

class PokedexHomePage extends StatefulWidget {
  final PokemonRepository pokemonRepository;
  final PokemonSearchRepository searchRepository;
  final PokemonFilterRepository filterRepository;
  final PokemonDetailRepository detailRepository;
  final FavoriteRepository favoriteRepository;

  final AutomaticSyncService automaticSync;
  final Stream<SyncMetadata?> paginationStream;
  final Stream<SyncMetadata?> refreshStream;

  const PokedexHomePage({
    super.key,
    required this.pokemonRepository,
    required this.searchRepository,
    required this.filterRepository,
    required this.detailRepository,
    required this.favoriteRepository,
    required this.automaticSync,
    required this.paginationStream,
    required this.refreshStream,
  });

  @override
  State<PokedexHomePage> createState() => _PokedexHomePageState();
}

class _PokedexHomePageState extends State<PokedexHomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? 'Pokédex' : 'Mis favoritos'),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          CatalogPage(
            repository: widget.pokemonRepository,
            searchRepository: widget.searchRepository,
            filterRepository: widget.filterRepository,
            detailRepository: widget.detailRepository,
            favoriteRepository: widget.favoriteRepository,
            automaticSync: widget.automaticSync,
            paginationStream: widget.paginationStream,
            refreshStream: widget.refreshStream,
          ),
          FavoritesPage(
            favoriteRepository: widget.favoriteRepository,
            pokemonRepository: widget.pokemonRepository,
            detailRepository: widget.detailRepository,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.catching_pokemon),
            label: 'Pokédex',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}
