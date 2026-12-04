import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';

const int pokemonStatReference = 255;

double pokemonStatProgress(int value) {
  return (value / pokemonStatReference).clamp(0.0, 1.0).toDouble();
}

int pokemonStatPercentage(int value) {
  return (pokemonStatProgress(value) * 100).round();
}

class PokemonStatsCard extends StatelessWidget {
  final PokemonStats stats;

  const PokemonStatsCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estad\u00edsticas base',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Total: ${stats.total}',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Divider(height: 32),

            _buildStat(
              context,
              label: 'HP',
              description: 'Puntos de salud',
              value: stats.hp,
              color: const Color(0xFF388E3C),
            ),

            _buildStat(
              context,
              label: 'Atk',
              description: 'Ataque',
              value: stats.attack,
              color: const Color(0xFFD66A19),
            ),

            _buildStat(
              context,
              label: 'Def',
              description: 'Defensa',
              value: stats.defense,
              color: const Color(0xFFB38A16),
            ),

            _buildStat(
              context,
              label: 'SpA',
              description: 'Ataque especial',
              value: stats.specialAttack,
              color: const Color(0xFF397CC2),
            ),

            _buildStat(
              context,
              label: 'SpD',
              description: 'Defensa especial',
              value: stats.specialDefense,
              color: const Color(0xFF7951B3),
            ),

            _buildStat(
              context,
              label: 'Spe',
              description: 'Velocidad',
              value: stats.speed,
              color: const Color(0xFFC64B7A),
            ),

            Text(
              'Porcentajes respecto a una escala de 0 a 255.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(
    BuildContext context, {
    required String label,
    required String description,
    required int value,
    required Color color,
  }) {
    final percentage = pokemonStatPercentage(value);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Tooltip(
                  message: description,
                  child: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              Text('$value / $percentage%', style: theme.textTheme.bodyMedium),
            ],
          ),

          const SizedBox(height: 6),

          Semantics(
            label: description,
            value: '$value puntos, $percentage por ciento',
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LinearProgressIndicator(
                value: pokemonStatProgress(value),
                minHeight: 9,
                color: color,
                backgroundColor: color.withValues(alpha: 0.16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
