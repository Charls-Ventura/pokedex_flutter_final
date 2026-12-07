import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pokedex_flutter/core/sync/automatic_sync_service.dart';
import 'package:pokedex_flutter/core/sync/sync_metadata.dart';

import 'package:pokedex_flutter/features/favorites/domain/repositories/favorite_repository.dart';
import 'package:pokedex_flutter/features/favorites/presentation/pages/favorites_page.dart';

import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_detail_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_search_repository.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_filter_repository.dart';
import 'package:pokedex_flutter/features/pokemon/presentation/pages/catalog_page.dart';

import 'package:pokedex_flutter/features/trivia/presentation/pages/trivia_page.dart';
import 'package:pokedex_flutter/features/trivia/presentation/pages/trivia_achievements_page.dart';
import 'package:pokedex_flutter/features/trivia/data/repositories/trivia_history_repository.dart';

class PokedexHomePage extends StatefulWidget {
  final PokemonRepository pokemonRepository;
  final PokemonSearchRepository searchRepository;
  final PokemonFilterRepository filterRepository;
  final PokemonDetailRepository detailRepository;
  final FavoriteRepository favoriteRepository;
  final TriviaHistoryRepository? triviaHistoryRepository;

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
    this.triviaHistoryRepository,
    required this.automaticSync,
    required this.paginationStream,
    required this.refreshStream,
  });

  @override
  State<PokedexHomePage> createState() => _PokedexHomePageState();
}

class _PokedexHomePageState extends State<PokedexHomePage> {
  // --------------------------------------------------
  // NAVEGACIÓN PRINCIPAL
  // --------------------------------------------------

  int _selectedIndex = 0;

  // --------------------------------------------------
  // IDIOMA DE TRIVIA
  // --------------------------------------------------

  TriviaLanguage _triviaLanguage = TriviaLanguage.spanish;

  bool _savingLanguage = false;

  final _preferences = SharedPreferencesAsync();

  static const _triviaLanguageKey = 'trivia_language';

  @override
  void initState() {
    super.initState();

    _restoreTriviaLanguage();
  }

  // Recupera el idioma guardado cuando se inicia
  // la aplicación.
  Future<void> _restoreTriviaLanguage() async {
    try {
      final saved = await _preferences.getString(_triviaLanguageKey);

      if (mounted && !_savingLanguage && saved == TriviaLanguage.english.name) {
        setState(() {
          _triviaLanguage = TriviaLanguage.english;
        });
      }
    } catch (error) {
      debugPrint('No se pudo leer el idioma de la trivia: $error');
    }
  }

  // Guarda el idioma seleccionado desde Trivia.
  //
  // Aunque eliminamos Ajustes, conservamos
  // completamente esta funcionalidad.
  Future<void> _changeTriviaLanguage(TriviaLanguage language) async {
    if (_savingLanguage || language == _triviaLanguage) {
      return;
    }

    setState(() {
      _savingLanguage = true;
    });

    try {
      await _preferences.setString(_triviaLanguageKey, language.name);

      if (mounted) {
        setState(() {
          _triviaLanguage = language;
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _triviaLanguage.translate(
                'No se pudo guardar el idioma.',
                'Could not save the language.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _savingLanguage = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // COLORES
  // --------------------------------------------------

  static const _background = Color(0xFF090B10);

  static const _surface = Color(0xFF151820);

  static const _red = Color(0xFFFF6B64);

  static const _muted = Color(0xFFAFB6C5);

  // --------------------------------------------------
  // CAMBIO DE PESTAÑA
  // --------------------------------------------------

  void _selectTab(int index) {
    if (_selectedIndex == index) {
      return;
    }

    setState(() {
      _selectedIndex = index;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  // --------------------------------------------------
  // INTERFAZ PRINCIPAL
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,

      // Conservamos IndexedStack para mantener
      // el estado de las pestañas al navegar.
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // ==========================================
          // 1. ÍNDICE
          // ==========================================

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

          // ==========================================
          // 2. FAVORITOS
          // ==========================================
          FavoritesPage(
            favoriteRepository: widget.favoriteRepository,
            pokemonRepository: widget.pokemonRepository,
            detailRepository: widget.detailRepository,
          ),

          // ==========================================
          // 3. TRIVIA
          // ==========================================
          TriviaPage(
            pokemonRepository: widget.pokemonRepository,
            historyRepository: widget.triviaHistoryRepository,

            // El idioma se sigue controlando
            // desde la propia Trivia.
            language: _triviaLanguage,

            onLanguageChanged: _savingLanguage ? null : _changeTriviaLanguage,
          ),

          // ==========================================
          // 4. LOGROS
          // ==========================================
          TriviaAchievementsPage(
            repository: widget.triviaHistoryRepository,
            language: _triviaLanguage,
          ),
        ],
      ),

      // ==========================================
      // BARRA INFERIOR: CUATRO PESTAÑAS
      // ==========================================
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
                // ÍNDICE
                _buildNavigationItem(
                  index: 0,
                  icon: Icons.catching_pokemon,
                  label: 'Índice',
                ),

                // FAVORITOS
                _buildNavigationItem(
                  index: 1,
                  icon: Icons.star_border_rounded,
                  selectedIcon: Icons.star_rounded,
                  label: 'Favoritos',
                ),

                // TRIVIA
                _buildNavigationItem(
                  index: 2,
                  icon: Icons.emoji_events_outlined,
                  selectedIcon: Icons.emoji_events,
                  label: 'Trivia',
                ),

                // LOGROS
                _buildNavigationItem(
                  index: 3,
                  icon: Icons.military_tech_outlined,
                  selectedIcon: Icons.military_tech,
                  label: 'Logros',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ELEMENTO DE NAVEGACIÓN
  // --------------------------------------------------

  Widget _buildNavigationItem({
    required int index,
    required IconData icon,
    required String label,
    IconData? selectedIcon,
  }) {
    final isSelected = _selectedIndex == index;

    return Expanded(
      child: Semantics(
        selected: isSelected,
        button: true,
        child: InkWell(
          key: ValueKey('main-tab-$index'),
          onTap: () => _selectTab(index),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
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
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w600,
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
      ),
    );
  }
}
