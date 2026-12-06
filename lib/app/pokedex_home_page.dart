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

  void _selectTab(int index) {
    if (_selectedIndex == index) return;

    setState(() {
      _selectedIndex = index;
    });

    if (index >= 2) {
      final name = switch (index) {
        2 => 'Trivia',
        3 => 'Logros',
        4 => 'Ajustes',
        _ => '',
      };

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$name: sección en progreso'),
          duration: const Duration(seconds: 2),
          backgroundColor: const Color(0xFF30343E),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // 0 - Índice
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

          // 1 - Favoritos
          FavoritesPage(
            favoriteRepository: widget.favoriteRepository,
            pokemonRepository: widget.pokemonRepository,
            detailRepository: widget.detailRepository,
          ),

          // 2 - Trivia
          const _ComingSoonPage(
            title: 'TRIVIA POKÉMON',
            description:
                'Aquí podrás poner a prueba tus conocimientos '
                'sobre Pokémon, responder preguntas y '
                'conseguir puntuaciones.',
            icon: Icons.emoji_events_outlined,
          ),

          // 3 - Logros
          const _ComingSoonPage(
            title: 'LOGROS',
            description:
                'Aquí podrás consultar tus insignias, '
                'recompensas y progreso dentro de la Pokédex.',
            icon: Icons.military_tech_outlined,
          ),

          // 4 - Ajustes
          const _ComingSoonPage(
            title: 'AJUSTES',
            description:
                'Aquí podrás administrar las preferencias '
                'y opciones de configuración de tu Pokédex.',
            icon: Icons.settings_outlined,
          ),
        ],
      ),

      // ---------------------------------------------
      // NAVEGACIÓN INFERIOR ESTILO POKÉDEX
      // ---------------------------------------------
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            color: _surface,
            border: Border(top: BorderSide(color: _red, width: 2)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(5, 8, 5, 5),
            child: Row(
              children: [
                _buildNavigationItem(
                  index: 0,
                  icon: Icons.catching_pokemon,
                  label: 'Índice',
                ),
                _buildNavigationItem(
                  index: 1,
                  icon: Icons.star_border_rounded,
                  selectedIcon: Icons.star_rounded,
                  label: 'Favoritos',
                ),
                _buildNavigationItem(
                  index: 2,
                  icon: Icons.emoji_events_outlined,
                  selectedIcon: Icons.emoji_events,
                  label: 'Trivia',
                ),
                _buildNavigationItem(
                  index: 3,
                  icon: Icons.military_tech_outlined,
                  selectedIcon: Icons.military_tech,
                  label: 'Logros',
                ),
                _buildNavigationItem(
                  index: 4,
                  icon: Icons.settings_outlined,
                  selectedIcon: Icons.settings,
                  label: 'Ajustes',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationItem({
    required int index,
    required IconData icon,
    required String label,
    IconData? selectedIcon,
  }) {
    final isSelected = _selectedIndex == index;

    return Expanded(
      child: InkWell(
        key: ValueKey('main-tab-$index'),
        onTap: () => _selectTab(index),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? (selectedIcon ?? icon) : icon,
                color: isSelected ? _red : Colors.white,
                size: 23,
              ),

              const SizedBox(height: 6),

              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: isSelected ? _red : _muted,
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: isSelected ? 36 : 0,
                height: 3,
                decoration: BoxDecoration(
                  color: isSelected ? _red : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------
// PÁGINAS TEMPORALES PARA FUNCIONES FUTURAS
// --------------------------------------------------

class _ComingSoonPage extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const _ComingSoonPage({
    required this.title,
    required this.description,
    required this.icon,
  });

  static const _background = Color(0xFF090B10);
  static const _surface = Color(0xFF181B24);
  static const _border = Color(0xFF343946);
  static const _red = Color(0xFFE53935);
  static const _muted = Color(0xFFAFB6C5);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _background,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: _red.withValues(alpha: 0.13),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _red.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: Icon(icon, color: _red, size: 48),
                ),

                const SizedBox(height: 22),

                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _red.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: _red.withValues(alpha: 0.5)),
                  ),
                  child: const Text(
                    'EN PROGRESO',
                    style: TextStyle(
                      color: _red,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 24),

                const Divider(color: _border),

                const SizedBox(height: 12),

                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.construction_rounded, size: 17, color: _muted),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Próximamente en la Pokédex',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
