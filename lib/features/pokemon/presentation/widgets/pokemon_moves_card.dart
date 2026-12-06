import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';
import 'pokemon_identity_card.dart';

class PokemonMovesCard extends StatefulWidget {
  final PokemonDetail detail;

  const PokemonMovesCard({super.key, required this.detail});

  @override
  State<PokemonMovesCard> createState() => _PokemonMovesCardState();
}

class _PokemonMovesCardState extends State<PokemonMovesCard> {
  static const pageSize = 20;

  static const methods = {
    'level-up': 'Level-up',
    'machine': 'TM',
    'tutor': 'Tutor',
    'egg': 'Egg',
  };

  int? _versionId;
  // null = seleccion automatica; un valor = eleccion explicita del usuario.
  String? _method;
  MoveSort _sort = MoveSort.level;
  int _page = 0;

  @override
  void didUpdateWidget(covariant PokemonMovesCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.detail.id != widget.detail.id) {
      _versionId = null;
      _method = null;
      _sort = MoveSort.level;
      _page = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = widget.detail;
    final versions = detail.availableVersionGroups;

    final selectedVersion = versions.any((version) => version.id == _versionId)
        ? _versionId
        : detail.defaultVersionGroup?.id;

    // Metodos que realmente existen en la version elegida.
    final versionMethods = <String>{
      if (selectedVersion != null)
        for (final move in detail.moves)
          if (move.versionGroup.id == selectedVersion) move.learnMethod,
    };

    // Sin eleccion del usuario: level-up si existe; si no, el primer
    // metodo disponible en la version. Una eleccion explicita se respeta.
    final activeMethod =
        _method ??
        (versionMethods.isEmpty || versionMethods.contains('level-up')
            ? 'level-up'
            : versionMethods.first);

    final extraMethods = versionMethods
        .where((method) => !methods.containsKey(method))
        .toList();

    final moves = selectedVersion == null
        ? <PokemonMove>[]
        : detail.filterMoves(
            versionGroupId: selectedVersion,
            method: activeMethod,
            sort: _sort,
          );

    final totalPages = moves.isEmpty ? 1 : (moves.length / pageSize).ceil();

    final currentPage = _page.clamp(0, totalPages - 1).toInt();

    final visibleMoves = moves.skip(currentPage * pageSize).take(pageSize);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Movimientos',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            if (versions.isEmpty)
              const Text('No hay movimientos disponibles.')
            else ...[
              const Text('Version del juego'),

              DropdownButton<int>(
                key: const ValueKey('moves-version'),
                isExpanded: true,
                value: selectedVersion,
                items: [
                  for (final version in versions)
                    DropdownMenuItem<int>(
                      value: version.id,
                      child: Text(
                        formatPokemonName(version.name),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    _versionId = value;
                    _page = 0;
                  });
                },
              ),

              const SizedBox(height: 12),
              const Text('Metodo de aprendizaje'),
              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final method in methods.entries)
                    ChoiceChip(
                      label: Text(method.value),
                      selected: activeMethod == method.key,
                      onSelected: (_) {
                        setState(() {
                          _method = method.key;
                          _page = 0;
                        });
                      },
                    ),

                  for (final method in extraMethods)
                    ChoiceChip(
                      label: Text(formatPokemonName(method)),
                      selected: activeMethod == method,
                      onSelected: (_) {
                        setState(() {
                          _method = method;
                          _page = 0;
                        });
                      },
                    ),
                ],
              ),

              const SizedBox(height: 16),
              const Text('Ordenar por'),
              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Nivel'),
                    selected: _sort == MoveSort.level,
                    onSelected: (_) {
                      setState(() {
                        _sort = MoveSort.level;
                        _page = 0;
                      });
                    },
                  ),

                  ChoiceChip(
                    label: const Text('Nombre'),
                    selected: _sort == MoveSort.name,
                    onSelected: (_) {
                      setState(() {
                        _sort = MoveSort.name;
                        _page = 0;
                      });
                    },
                  ),
                ],
              ),

              const Divider(height: 32),

              Text(
                '${moves.length} movimientos',
                style: theme.textTheme.titleMedium,
              ),

              if (totalPages > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      key: const ValueKey('moves-previous'),
                      tooltip: 'Pagina anterior',
                      onPressed: currentPage == 0
                          ? null
                          : () {
                              setState(() {
                                _page = currentPage - 1;
                              });
                            },
                      icon: const Icon(Icons.chevron_left),
                    ),

                    Expanded(
                      child: Text(
                        'Pagina ${currentPage + 1} de $totalPages',
                        textAlign: TextAlign.center,
                      ),
                    ),

                    IconButton(
                      key: const ValueKey('moves-next'),
                      tooltip: 'Pagina siguiente',
                      onPressed: currentPage + 1 >= totalPages
                          ? null
                          : () {
                              setState(() {
                                _page = currentPage + 1;
                              });
                            },
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),

              if (moves.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('No hay movimientos para estos filtros.'),
                )
              else
                for (final move in visibleMoves) _buildMove(context, move),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMove(BuildContext context, PokemonMove move) {
    final theme = Theme.of(context);
    final type = move.type;

    final learnLabel = move.learnMethod == 'level-up'
        ? 'Nv. ${move.levelLearned}'
        : methods[move.learnMethod] ?? formatPokemonName(move.learnMethod);

    final damageClass = switch (move.damageClass) {
      'physical' => 'Fisico',
      'special' => 'Especial',
      'status' => 'Estado',
      _ => 'Sin clasificar',
    };

    return Container(
      key: ValueKey(
        'move-${move.id}-${move.versionGroup.id}-'
        '${move.learnMethodId}-${move.levelLearned}',
      ),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  formatPokemonName(move.name),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 8),
              Text(learnLabel),
            ],
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (type != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: pokemonTypeColor(type.name),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    pokemonTypeLabel(type.name),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),

              Text(damageClass),
            ],
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              Text('Poder: ${move.power ?? "-"}'),
              Text(
                'Precision: ${move.accuracy == null ? "-" : "${move.accuracy}%"}',
              ),
              Text('PP: ${move.pp ?? "-"}'),
            ],
          ),
        ],
      ),
    );
  }
}
