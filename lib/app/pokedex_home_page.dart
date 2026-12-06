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

  static const _background = Color(0xFF090B10);
  static const _surface = Color(0xFF151820);
  static const _red = Color(0xFFE53935);
  static const _muted = Color(0xFFAFB6C5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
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
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: _surface,
          border: Border(top: BorderSide(color: _red, width: 2)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: states.contains(WidgetState.selected) ? _red : _muted,
              ),
            ),
          ),
          child: NavigationBar(
            backgroundColor: _surface,
            surfaceTintColor: Colors.transparent,
            indicatorColor: _red.withValues(alpha: 0.16),
            height: 67,
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.catching_pokemon_outlined, color: _muted),
                selectedIcon: Icon(Icons.catching_pokemon, color: _red),
                label: 'Pokédex',
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_border, color: _muted),
                selectedIcon: Icon(Icons.favorite, color: _red),
                label: 'Favoritos',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
