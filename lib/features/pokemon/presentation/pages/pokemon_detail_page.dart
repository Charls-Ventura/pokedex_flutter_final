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

import 'package:pokedex_flutter/features/favorites/domain/repositories/favorite_repository.dart';

class PokemonDetailPage extends StatefulWidget {
  final int pokemonId;
  final String pokemonName;
  final PokemonDetailRepository repository;
  final FavoriteRepository? favoriteRepository;

  const PokemonDetailPage({
    super.key,
    required this.pokemonId,
    required this.pokemonName,
    required this.repository,
    this.favoriteRepository,
  });

  @override
  State<PokemonDetailPage> createState() => _PokemonDetailPageState();
}

class _PokemonDetailPageState extends State<PokemonDetailPage> {
  late final PokemonDetailController _controller;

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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.pokemonName.toUpperCase()),
            actions: [
              TextButton(
                key: const ValueKey('open-pokemon-moves'),
                onPressed: _controller.detail == null
                    ? null
                    : () => _openMoves(context),
                child: const Text('Ataques'),
              ),
              IconButton(
                tooltip: 'Actualizar detalle',
                onPressed: _controller.isRefreshing
                    ? null
                    : _controller.refresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: SafeArea(child: _buildBody(context)),
        );
      },
    );
  }

  void _openMoves(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final detail = _controller.detail;

              return Scaffold(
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
          );
        },
      ),
    );
  }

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
        return _buildContent(context, _controller.detail!);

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
            Icon(icon, size: 56),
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

  Widget _buildContent(BuildContext context, PokemonDetail detail) {
    final updated = detail.updatedAt.toLocal();
    final localizations = MaterialLocalizations.of(context);

    final date = localizations.formatCompactDate(updated);

    final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(updated));

    return RefreshIndicator(
      onRefresh: _controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (_controller.isRefreshing) ...[
            const LinearProgressIndicator(),
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('Actualizando detalle...'),
            ),
          ],

          if (_controller.hasRemoteError)
            MaterialBanner(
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

          const SizedBox(height: 12),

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

          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.storage, size: 18),
                      SizedBox(width: 8),
                      Expanded(child: Text('Datos almacenados localmente')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ultima actualizacion: $date $time',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          PokemonStatsCard(stats: detail.stats),

          const SizedBox(height: 12),

          PokemonMatchupsCard(detail: detail),

          const SizedBox(height: 12),

          PokemonMetadataCard(detail: detail),

          const SizedBox(height: 12),

          PokemonAbilitiesCard(abilities: detail.abilities),

          const SizedBox(height: 12),

          PokemonMovesCard(key: ValueKey('moves-${detail.id}'), detail: detail),

          const SizedBox(height: 12),

          PokemonEvolutionCard(
            species: detail.species,
            evolutions: detail.evolutions,
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
