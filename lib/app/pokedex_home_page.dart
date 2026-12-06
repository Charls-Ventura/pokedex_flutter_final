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

  static const _red = Color(0xFFD83333);
  static const _ink = Color(0xFF243042);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      // El título general ya existe en AppShell.
      // No colocamos otro AppBar aquí.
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
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: _red.withValues(alpha: 0.12),
        height: 70,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: states.contains(WidgetState.selected) ? _red : _ink,
          ),
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.catching_pokemon_outlined),
            selectedIcon: Icon(Icons.catching_pokemon, color: _red),
            label: 'Pokédex',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite, color: _red),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}
