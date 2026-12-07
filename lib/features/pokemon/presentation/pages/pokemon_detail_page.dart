import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';
import '../../domain/repositories/pokemon_detail_repository.dart';
import '../controllers/pokemon_detail_controller.dart';

import '../widgets/pokemon_identity_card.dart';
import '../widgets/pokemon_stats_card.dart';
import '../widgets/pokemon_abilities_card.dart';
import '../widgets/pokemon_evolution_card.dart';
import '../widgets/pokemon_moves_card.dart';
import '../widgets/pokemon_matchups_card.dart';
import '../widgets/pokemon_variants_card.dart';
import '../widgets/pokemon_actions_card.dart';
import '../widgets/pokemon_transformations_card.dart';

import 'package:pokedex_flutter/features/favorites/domain/repositories/favorite_repository.dart';

class PokemonDetailPage extends StatefulWidget {
  final int pokemonId;
  final String pokemonName;
  final bool animateFromCatalog;
  final PokemonDetailRepository repository;
  final FavoriteRepository? favoriteRepository;

  const PokemonDetailPage({
    super.key,
    required this.pokemonId,
    required this.pokemonName,
    this.animateFromCatalog = false,
    required this.repository,
    this.favoriteRepository,
  });

  @override
  State<PokemonDetailPage> createState() => _PokemonDetailPageState();
}

class _PokemonDetailPageState extends State<PokemonDetailPage> {
  late final PokemonDetailController _controller;

  static const _background = Color(0xFF090B10);
  static const _surface = Color(0xFF181B24);
  static const _border = Color(0xFF343946);
  static const _red = Color(0xFFE53935);
  static const _muted = Color(0xFFADB6C7);

  // Pestaña seleccionada:
  // 0: Descripción
  // 1: Evoluciones
  // 2: Movimientos
  // 3: Crianza
  // 4: Localización
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();

    _controller = PokemonDetailController(
      repository: widget.repository,
      pokemonId: widget.pokemonId,
    );

    _controller.start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // TEMA OSCURO
  // --------------------------------------------------

  ThemeData _detailTheme(BuildContext context) {
    final base = Theme.of(context);

    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _background,
      canvasColor: _background,
      cardColor: _surface,
      dividerColor: _border,
      colorScheme: const ColorScheme.dark(
        primary: _red,
        secondary: Color(0xFF61B8FF),
        tertiary: Color(0xFFC38BF1),
        surface: _surface,
        onSurface: Colors.white,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: _surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: _border),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: const Color(0xFF252A35),
        selectedColor: const Color(0xFF70252A),
        labelStyle: const TextStyle(color: Colors.white),
      ),
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _detailTheme(context),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Scaffold(
            backgroundColor: _background,
            appBar: _buildAppBar(),
            body: SafeArea(child: _buildBody(context)),

            // La barra aparece solamente cuando
            // hay un detalle disponible.
            bottomNavigationBar: _controller.phase == PokemonDetailPhase.ready
                ? _buildBottomNavigation()
                : null,
          );
        },
      ),
    );
  }

  // --------------------------------------------------
  // ENCABEZADO
  // --------------------------------------------------

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _background,
      toolbarHeight: 76,
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'REGISTRO POKÉMON',
            style: TextStyle(
              color: _muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          PokemonNameHero(
            pokemonId: widget.pokemonId,
            name: widget.pokemonName,
            enabled: widget.animateFromCatalog,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
      actions: [
        // Se conserva por compatibilidad con
        // la navegación y las pruebas actuales.
        TextButton(
          key: const ValueKey('open-pokemon-moves'),
          onPressed: _controller.detail == null
              ? null
              : () => _openMoves(context),
          child: const Text(
            'Ataques',
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        IconButton(
          tooltip: 'Actualizar detalle',
          onPressed: _controller.isRefreshing ? null : _controller.refresh,
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
        ),
        const SizedBox(width: 4),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(4),
        child: Container(
          height: 4,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF8F1721), _red, Color(0xFF8F1721)],
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // BARRA INFERIOR ESTILO POKÉDEX
  // --------------------------------------------------

  Widget _buildBottomNavigation() {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: _background,
          border: Border(top: BorderSide(color: _red, width: 3)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 7, 4, 5),
          child: Row(
            children: [
              _buildTab(
                index: 0,
                label: 'Descripción',
                icon: Icons.menu_book_outlined,
              ),
              _buildTab(
                index: 1,
                label: 'Evoluciones',
                icon: Icons.account_tree_outlined,
              ),
              _buildTab(
                index: 2,
                label: 'Movimientos',
                icon: Icons.catching_pokemon,
              ),
              _buildTab(index: 3, label: 'Crianza', icon: Icons.egg_outlined),
              _buildTab(
                index: 4,
                label: 'Localización',
                icon: Icons.location_on_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final selected = _selectedTab == index;

    return Expanded(
      child: InkWell(
        key: ValueKey('detail-tab-$index'),
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          if (_selectedTab == index) return;

          setState(() {
            _selectedTab = index;
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: selected ? _red : Colors.white),

              const SizedBox(height: 6),

              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: selected ? _red : Colors.white,
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 9),

              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 3,
                width: selected ? 35 : 0,
                decoration: BoxDecoration(
                  color: selected ? _red : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // PANTALLA DEDICADA DE ATAQUES
  // --------------------------------------------------

  void _openMoves(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) {
          return Theme(
            data: _detailTheme(context),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final detail = _controller.detail;

                return Scaffold(
                  backgroundColor: _background,
                  appBar: AppBar(
                    title: Text(
                      'Ataques de ${formatPokemonName(widget.pokemonName)}',
                    ),
                  ),
                  body: SafeArea(
                    child: detail == null
                        ? const Center(
                            child: Text('No hay datos locales disponibles.'),
                          )
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              PokemonMovesCard(
                                key: ValueKey('dedicated-moves-${detail.id}'),
                                detail: detail,
                              ),
                            ],
                          ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  // --------------------------------------------------
  // ESTADOS DEL DETALLE
  // --------------------------------------------------

  Widget _buildBody(BuildContext context) {
    switch (_controller.phase) {
      case PokemonDetailPhase.loading:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Cargando detalle Pokemon...'),
            ],
          ),
        );

      case PokemonDetailPhase.ready:
        return _buildSelectedContent(context, _controller.detail!);

      case PokemonDetailPhase.empty:
        return _buildMessage(
          icon: Icons.catching_pokemon,
          title: 'Detalle no disponible',
          message: 'Todavia no hay datos locales de este Pokemon.',
        );

      case PokemonDetailPhase.error:
        return _buildMessage(
          icon: Icons.error_outline,
          title: 'No se pudo cargar el detalle',
          message: _controller.hasLocalError
              ? 'Error de lectura local. Regresa al catalogo '
                    'y vuelve a abrir el Pokemon.'
              : 'Comprueba tu conexion e intenta nuevamente.',
          allowRetry: !_controller.hasLocalError,
        );
    }
  }

  Widget _buildSelectedContent(BuildContext context, PokemonDetail detail) {
    switch (_selectedTab) {
      case 1:
        return _buildEvolutionsContent(detail);
      case 2:
        return _buildMovesContent(detail);
      case 3:
        return _buildBreedingContent(detail);
      case 4:
        return _buildLocationContent();
      default:
        return _buildDescriptionContent(context, detail);
    }
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String message,
    bool allowRetry = true,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: _red),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (allowRetry) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _controller.isRefreshing
                    ? null
                    : _controller.refresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // COMPONENTES VISUALES COMPARTIDOS
  // --------------------------------------------------

  Widget _buildSectionLabel(String title, {required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 12),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: _red.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: _red),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription(PokemonDetail detail) {
    final description = detail.species.description?.trim();

    if (description == null || description.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.menu_book_outlined, color: _red, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(
                color: Colors.white,
                height: 1.5,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurement(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border),
        ),
        child: Column(
          children: [
            Icon(icon, color: _muted, size: 20),
            const SizedBox(height: 7),
            Text(label, style: const TextStyle(color: _muted, fontSize: 11)),
            const SizedBox(height: 4),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurements(PokemonDetail detail) {
    return Row(
      children: [
        _buildMeasurement(
          'Peso',
          '${detail.weightKilograms} kg',
          Icons.scale_outlined,
        ),
        const SizedBox(width: 10),
        _buildMeasurement('Altura', '${detail.heightMeters} m', Icons.height),
      ],
    );
  }

  Widget _buildTabIntroduction({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _red, size: 28),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabList(List<Widget> children) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 26),
      children: children,
    );
  }

  // --------------------------------------------------
  // PESTAÑA 1: DESCRIPCIÓN
  // --------------------------------------------------

  Widget _buildDescriptionContent(BuildContext context, PokemonDetail detail) {
    final updated = detail.updatedAt.toLocal();
    final localizations = MaterialLocalizations.of(context);

    final date = localizations.formatCompactDate(updated);

    final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(updated));

    return RefreshIndicator(
      onRefresh: _controller.refresh,
      child: _buildTabList([
        if (_controller.isRefreshing) ...[
          const LinearProgressIndicator(),
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('Actualizando detalle...'),
          ),
        ],

        if (_controller.hasRemoteError)
          MaterialBanner(
            backgroundColor: const Color(0xFF35231F),
            content: const Text(
              'No se pudo actualizar. '
              'Se muestran los datos guardados.',
            ),
            leading: const Icon(Icons.cloud_off),
            actions: [
              TextButton(
                onPressed: _controller.refresh,
                child: const Text('Reintentar'),
              ),
            ],
          ),

        if (_controller.hasLocalError)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Error de lectura local. '
              'Se conserva el ultimo detalle disponible.',
            ),
          ),

        PokemonIdentityCard(key: ValueKey(detail.id), detail: detail),

        const SizedBox(height: 12),

        PokemonActionsCard(
          key: ValueKey('actions-${detail.id}'),
          detail: detail,
          favoriteRepository: widget.favoriteRepository,
          onOpenGames: () => _openMoves(context),
        ),

        _buildSectionLabel('Descripción', icon: Icons.menu_book_outlined),

        _buildDescription(detail),

        const SizedBox(height: 12),

        _buildMeasurements(detail),

        _buildSectionLabel('Estadísticas', icon: Icons.bar_chart_rounded),

        PokemonStatsCard(stats: detail.stats),

        _buildSectionLabel('Habilidades', icon: Icons.auto_awesome_outlined),

        PokemonAbilitiesCard(abilities: detail.abilities),

        _buildSectionLabel(
          'Debilidades y resistencias',
          icon: Icons.shield_outlined,
        ),

        PokemonMatchupsCard(detail: detail),

        _buildSectionLabel(
          'Información de la especie',
          icon: Icons.info_outline,
        ),

        PokemonMetadataCard(detail: detail),

        _buildSectionLabel('Formas y variantes', icon: Icons.layers_outlined),

        PokemonVariantsCard(
          key: ValueKey('variants-${detail.id}'),
          detail: detail,
          onVariantSelected: (variant) {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (context) => PokemonDetailPage(
                  pokemonId: variant.pokemonId,
                  pokemonName: variant.name,
                  repository: widget.repository,
                  favoriteRepository: widget.favoriteRepository,
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.storage_outlined, size: 18, color: _muted),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Datos almacenados localmente',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Última actualización: $date $time',
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  // --------------------------------------------------
  // PESTAÑA 2: EVOLUCIONES
  // --------------------------------------------------

  Widget _buildEvolutionsContent(PokemonDetail detail) {
    return _buildTabList([
      _buildTabIntroduction(
        icon: Icons.account_tree_outlined,
        title: 'Evoluciones',
        subtitle:
            'Consulta la cadena evolutiva y las '
            'transformaciones especiales disponibles.',
      ),

      const SizedBox(height: 18),

      // Cadena evolutiva normal.
      PokemonEvolutionCard(
        species: detail.species,
        evolutions: detail.evolutions,
      ),

      const SizedBox(height: 16),

      // Mega Evolución y Dinamax / Gigamax.
      PokemonTransformationsCard(
        variants: detail.variants,
        onVariantSelected: (variant) {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (context) => PokemonDetailPage(
                pokemonId: variant.pokemonId,
                pokemonName: variant.name,
                repository: widget.repository,
                favoriteRepository: widget.favoriteRepository,
              ),
            ),
          );
        },
      ),
    ]);
  }

  // --------------------------------------------------
  // PESTAÑA 3: MOVIMIENTOS
  // --------------------------------------------------

  Widget _buildMovesContent(PokemonDetail detail) {
    return _buildTabList([
      _buildTabIntroduction(
        icon: Icons.catching_pokemon,
        title: 'Movimientos',
        subtitle:
            'Consulta los ataques, métodos '
            'de aprendizaje y datos disponibles.',
      ),

      const SizedBox(height: 18),

      PokemonMovesCard(key: ValueKey('tab-moves-${detail.id}'), detail: detail),
    ]);
  }

  // --------------------------------------------------
  // PESTAÑA 4: CRIANZA
  // --------------------------------------------------

  Widget _buildBreedingContent(PokemonDetail detail) {
    return _buildTabList([
      _buildTabIntroduction(
        icon: Icons.egg_outlined,
        title: 'Crianza',
        subtitle:
            'Información de especie, '
            'grupos huevo y características '
            'relacionadas con la crianza.',
      ),

      const SizedBox(height: 18),

      PokemonMetadataCard(detail: detail),
    ]);
  }

  // --------------------------------------------------
  // PESTAÑA 5: LOCALIZACIÓN
  // --------------------------------------------------

  Widget _buildLocationContent() {
    return _buildTabList([
      _buildTabIntroduction(
        icon: Icons.location_on_outlined,
        title: 'Localización',
        subtitle:
            'Las ubicaciones de aparición '
            'dependen de la versión del juego.',
      ),

      const SizedBox(height: 18),

      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map_outlined, size: 52, color: _red),

            SizedBox(height: 17),

            Text(
              'Ubicaciones no disponibles',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),

            SizedBox(height: 10),

            Text(
              'Todavía no tenemos guardadas '
              'las ubicaciones por videojuego '
              'para esta especie.\n\n'
              'Esta sección se completará cuando '
              'integremos esos datos reales '
              'con la Pokédex.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 12, height: 1.6),
            ),
          ],
        ),
      ),
    ]);
  }
}
