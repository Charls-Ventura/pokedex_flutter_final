import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';
import 'pokemon_identity_card.dart';

String formatEvolutionTrigger(String trigger) {
  return switch (trigger) {
    'level-up' => 'Subir de nivel',
    'use-item' => 'Usar objeto',
    'trade' => 'Intercambio',
    'shed' => 'Evolucion especial',
    'spin' => 'Girar',
    'tower-of-darkness' => 'Torre de las Sombras',
    'tower-of-waters' => 'Torre de las Aguas',
    'three-critical-hits' => 'Tres golpes criticos',
    'take-damage' => 'Recibir dano',
    _ => formatPokemonName(trigger),
  };
}

String formatEvolutionConditions(PokemonEvolution evolution) {
  final conditions = <String>[];

  void addText(String label, String? value) {
    if (value != null && value.trim().isNotEmpty) {
      conditions.add('$label: ${formatPokemonName(value)}');
    }
  }

  void addNumber(String label, int? value) {
    if (value != null) {
      conditions.add('$label: $value');
    }
  }

  if (evolution.minimumLevel != null) {
    conditions.add('Nivel ${evolution.minimumLevel}');
  }

  addText('Objeto', evolution.item);

  addText('Objeto equipado', evolution.heldItem);

  if (evolution.trigger == 'trade') {
    conditions.add('Intercambio');
  }

  addNumber('Amistad minima', evolution.minimumHappiness);

  addNumber('Afecto minimo', evolution.minimumAffection);

  addNumber('Belleza minima', evolution.minimumBeauty);

  final time = evolution.timeOfDay;

  if (time != null && time.trim().isNotEmpty) {
    conditions.add(switch (time) {
      'day' => 'Durante el dia',
      'night' => 'Durante la noche',
      _ => 'Hora: ${formatPokemonName(time)}',
    });
  }

  addText('Movimiento conocido', evolution.knownMove);

  addText('Tipo de movimiento', evolution.knownMoveType);

  addText('Lugar', evolution.location);
  addText('Genero', evolution.gender);

  addText('Intercambiar con', evolution.tradeSpecies);

  addText('Pokemon en el equipo', evolution.partySpecies);

  addText('Tipo en el equipo', evolution.partyType);

  switch (evolution.relativePhysicalStats) {
    case 1:
      conditions.add('Ataque mayor que defensa');
    case 0:
      conditions.add('Ataque igual a defensa');
    case -1:
      conditions.add('Ataque menor que defensa');
    default:
      break;
  }

  if (evolution.needsOverworldRain) {
    conditions.add('Mientras llueve');
  }

  if (evolution.turnUpsideDown) {
    conditions.add('Dispositivo invertido');
  }

  if (conditions.isEmpty) {
    conditions.add(formatEvolutionTrigger(evolution.trigger));
  } else if (evolution.trigger != 'level-up' &&
      evolution.trigger != 'use-item' &&
      evolution.trigger != 'trade') {
    conditions.insert(0, formatEvolutionTrigger(evolution.trigger));
  }

  return conditions.join(' \u2022 ');
}

typedef EvolutionImageBuilder = Widget Function(
  BuildContext context,
  SpeciesReference species,
);

String evolutionArtworkUrl(int speciesId) {
  return 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$speciesId.png';
}

String evolutionSpriteUrl(int speciesId) {
  return 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$speciesId.png';
}

class PokemonEvolutionCard extends StatelessWidget {
  final PokemonSpeciesInfo species;
  final List<PokemonEvolution> evolutions;
  final EvolutionImageBuilder? imageBuilder;

  const PokemonEvolutionCard({
    super.key,
    required this.species,
    required this.evolutions,
    this.imageBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final nodes = <int, SpeciesReference>{
      species.id: SpeciesReference(id: species.id, name: species.name),
    };

    final incoming = <int>{};

    final outgoing = <int, Map<int, List<PokemonEvolution>>>{};

    for (final evolution in evolutions) {
      nodes[evolution.from.id] = evolution.from;
      nodes[evolution.to.id] = evolution.to;

      incoming.add(evolution.to.id);

      final branches = outgoing.putIfAbsent(evolution.from.id, () => {});

      branches.putIfAbsent(evolution.to.id, () => []).add(evolution);
    }

    final roots =
        nodes.values.where((node) => !incoming.contains(node.id)).toList()
          ..sort((a, b) => a.id.compareTo(b.id));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Evoluciones',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            if (evolutions.isEmpty) ...[
              Center(child: _buildNode(context, nodes[species.id]!, 112)),

              const SizedBox(height: 12),

              const Center(child: Text('No evoluciona')),
            ] else if (roots.isEmpty) ...[
              Center(child: _buildNode(context, nodes[species.id]!, 112)),

              const SizedBox(height: 12),

              const Text('Cadena de evolucion no disponible.'),
            ] else
              LayoutBuilder(
                builder: (context, constraints) {
                  var levels = 1;

                  for (final root in roots) {
                    final depth = _depth(root.id, outgoing, const <int>{});

                    if (depth > levels) {
                      levels = depth;
                    }
                  }

                  final availableWidth = constraints.maxWidth;

                  final edgeWidth = (availableWidth / (levels * 2))
                      .clamp(56.0, 100.0)
                      .toDouble();

                  final nodeWidth =
                      ((availableWidth - (levels - 1) * edgeWidth) / levels)
                          .clamp(64.0, 112.0)
                          .toDouble();

                  final treeWidth =
                      levels * nodeWidth + (levels - 1) * edgeWidth;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final root in roots)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _buildBranch(
                                  context,
                                  node: root,
                                  nodes: nodes,
                                  outgoing: outgoing,
                                  ancestors: const <int>{},
                                  nodeWidth: nodeWidth,
                                  edgeWidth: edgeWidth,
                                ),
                              ),
                          ],
                        ),
                      ),

                      if (treeWidth > availableWidth)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.swipe, size: 18),

                              const SizedBox(width: 8),

                              Expanded(
                                child: Text(
                                  'Desliza para ver toda la cadena.',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  int _depth(
    int nodeId,
    Map<int, Map<int, List<PokemonEvolution>>> outgoing,
    Set<int> ancestors,
  ) {
    if (ancestors.contains(nodeId)) {
      return 1;
    }

    final nextAncestors = {...ancestors, nodeId};

    var maximum = 0;

    final branches = outgoing[nodeId];

    if (branches != null) {
      for (final childId in branches.keys) {
        final childDepth = _depth(childId, outgoing, nextAncestors);

        if (childDepth > maximum) {
          maximum = childDepth;
        }
      }
    }

    return 1 + maximum;
  }

  Widget _buildBranch(
    BuildContext context, {
    required SpeciesReference node,
    required Map<int, SpeciesReference> nodes,
    required Map<int, Map<int, List<PokemonEvolution>>> outgoing,
    required Set<int> ancestors,
    required double nodeWidth,
    required double edgeWidth,
  }) {
    if (ancestors.contains(node.id)) {
      return const SizedBox(
        width: 100,
        child: Text('Cadena de evolucion no disponible.'),
      );
    }

    final nextAncestors = {...ancestors, node.id};

    final branches = outgoing[node.id];

    final targetIds = branches?.keys.toList()?..sort();

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildNode(context, node, nodeWidth),

        if (branches != null && targetIds != null)
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final targetId in targetIds)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildArrow(context, branches[targetId]!, edgeWidth),

                      _buildBranch(
                        context,
                        node: nodes[targetId]!,
                        nodes: nodes,
                        outgoing: outgoing,
                        ancestors: nextAncestors,
                        nodeWidth: nodeWidth,
                        edgeWidth: edgeWidth,
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildNode(BuildContext context, SpeciesReference node, double width) {
    final theme = Theme.of(context);

    final isCurrent = node.id == species.id;

    final color = theme.colorScheme.primary;

    final name = formatPokemonName(node.name);

    return Semantics(
      selected: isCurrent,
      child: Container(
        key: ValueKey('evolution-node-${node.id}'),
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: isCurrent ? color.withValues(alpha: 0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isCurrent
                ? color.withValues(alpha: 0.60)
                : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              key: ValueKey('evolution-image-${node.id}'),
              width: width - 8,
              height: 76,
              child: Semantics(
                image: true,
                label: name,
                child: _buildImage(context, node),
              ),
            ),

            const SizedBox(height: 6),

            Text(
              name,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              '#${node.id.toString().padLeft(4, '0')}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),

            if (isCurrent) ...[
              const SizedBox(height: 6),

              Text(
                'Actual',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context, SpeciesReference node) {
    final customBuilder = imageBuilder;

    if (customBuilder != null) {
      return customBuilder(context, node);
    }

    return CachedNetworkImage(
      imageUrl: evolutionArtworkUrl(node.id),
      fit: BoxFit.contain,
      placeholder: (context, url) {
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      },
      errorWidget: (context, url, error) {
        return CachedNetworkImage(
          imageUrl: evolutionSpriteUrl(node.id),
          fit: BoxFit.contain,
          errorWidget: (context, url, error) {
            return const Center(child: Icon(Icons.catching_pokemon, size: 36));
          },
        );
      },
    );
  }

  Widget _buildArrow(
    BuildContext context,
    List<PokemonEvolution> alternatives,
    double width,
  ) {
    final theme = Theme.of(context);

    final conditions = alternatives
        .map(formatEvolutionConditions)
        .toSet()
        .toList();

    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.arrow_forward,
              size: 26,
              color: theme.colorScheme.primary,
            ),

            const SizedBox(height: 5),

            for (var index = 0; index < conditions.length; index++) ...[
              if (index > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'O bien:',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10),
                  ),
                ),

              Text(
                conditions[index],
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
