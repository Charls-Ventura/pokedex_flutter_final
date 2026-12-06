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

  static const _surface = Color(0xFF181B24);
  static const _border = Color(0xFF343946);
  static const _muted = Color(0xFFADB6C7);
  static const _red = Color(0xFFE53935);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: _surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 17, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Estadísticas base',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _red.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: _red.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    'Total: ${stats.total}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            const Text(
              'Valores individuales del Pokémon',
              style: TextStyle(color: _muted, fontSize: 11),
            ),

            const SizedBox(height: 18),

            _buildStat(
              context,
              label: 'HP',
              description: 'Puntos de salud',
              value: stats.hp,
              color: const Color(0xFF49C66A),
            ),

            _buildStat(
              context,
              label: 'Atk',
              description: 'Ataque',
              value: stats.attack,
              color: const Color(0xFFFF914D),
            ),

            _buildStat(
              context,
              label: 'Def',
              description: 'Defensa',
              value: stats.defense,
              color: const Color(0xFFF1CA51),
            ),

            _buildStat(
              context,
              label: 'SpA',
              description: 'Ataque especial',
              value: stats.specialAttack,
              color: const Color(0xFF54A9F5),
            ),

            _buildStat(
              context,
              label: 'SpD',
              description: 'Defensa especial',
              value: stats.specialDefense,
              color: const Color(0xFFB18BEF),
            ),

            _buildStat(
              context,
              label: 'Spe',
              description: 'Velocidad',
              value: stats.speed,
              color: const Color(0xFFED6FA7),
            ),

            const SizedBox(height: 3),

            const Text(
              'Porcentajes respecto a una escala de 0 a 255.',
              style: TextStyle(color: _muted, fontSize: 10),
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

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 40,
                child: Tooltip(
                  message: description,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),

              Expanded(
                child: Text(
                  description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ),

              const SizedBox(width: 8),

              Text(
                '$value / $percentage%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Semantics(
            label: description,
            value: '$value puntos, $percentage por ciento',
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LinearProgressIndicator(
                value: pokemonStatProgress(value),
                minHeight: 11,
                color: color,
                backgroundColor: color.withValues(alpha: 0.13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
