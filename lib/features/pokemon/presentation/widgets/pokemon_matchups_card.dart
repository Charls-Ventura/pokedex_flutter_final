import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';
import '../../domain/entities/type_matchup.dart';
import 'pokemon_identity_card.dart';

String formatDamageMultiplier(double value) {
  final number = value == value.truncateToDouble()
      ? value.toInt().toString()
      : value.toString();

  return '\u00d7$number';
}

String pokemonEggGroupLabel(String name) {
  return switch (name) {
    'monster' => 'Monstruo',
    'water1' => 'Agua 1',
    'water2' => 'Agua 2',
    'water3' => 'Agua 3',
    'bug' => 'Bicho',
    'flying' => 'Volador',
    'ground' => 'Campo',
    'fairy' => 'Hada',
    'plant' => 'Planta',
    'humanshape' => 'Humanoide',
    'mineral' => 'Mineral',
    'indeterminate' => 'Amorfo',
    'ditto' => 'Ditto',
    'dragon' => 'Dragon',
    'no-eggs' => 'Sin descubiertos',
    _ => formatPokemonName(name),
  };
}

class PokemonMatchupsCard extends StatelessWidget {
  final PokemonDetail detail;

  const PokemonMatchupsCard({super.key, required this.detail});

  Widget _buildGroup(
    BuildContext context, {
    required String title,
    required List<TypeMatchup> matchups,
    required IconData icon,
    required Color color,
  }) {
    final sorted = [...matchups]
      ..sort((a, b) {
        final byMultiplier = b.multiplier.compareTo(a.multiplier);

        if (byMultiplier != 0) {
          return byMultiplier;
        }

        return a.attackingType.name.compareTo(b.attackingType.name);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.titleSmall),
            ),
          ],
        ),

        const SizedBox(height: 10),

        if (sorted.isEmpty)
          const Text('Ninguna')
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final matchup in sorted)
                Container(
                  key: ValueKey('matchup-${matchup.attackingType.id}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: pokemonTypeColor(matchup.attackingType.name),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${pokemonTypeLabel(matchup.attackingType.name)} '
                    '${formatDamageMultiplier(matchup.multiplier)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Efectividad de tipos', style: theme.textTheme.titleLarge),

            const SizedBox(height: 6),

            const Text('Dano recibido segun los tipos del Pokemon.'),

            const SizedBox(height: 16),

            if (detail.matchups.isEmpty)
              const Text('No hay datos de efectividad disponibles.')
            else ...[
              _buildGroup(
                context,
                title: 'Debilidades',
                matchups: detail.weaknesses,
                icon: Icons.warning_amber,
                color: const Color(0xFFB3261E),
              ),

              const Divider(height: 28),

              _buildGroup(
                context,
                title: 'Resistencias',
                matchups: detail.resistances,
                icon: Icons.shield,
                color: const Color(0xFF38752B),
              ),

              const Divider(height: 28),

              _buildGroup(
                context,
                title: 'Inmunidades',
                matchups: detail.immunities,
                icon: Icons.block,
                color: const Color(0xFF285CA8),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class PokemonMetadataCard extends StatelessWidget {
  final PokemonDetail detail;

  const PokemonMetadataCard({super.key, required this.detail});

  Widget _metric(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, size: 26),

          const SizedBox(height: 8),

          Text(label),

          const SizedBox(height: 4),

          Text(
            value,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final species = detail.species;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informacion de la especie',
              style: theme.textTheme.titleLarge,
            ),

            if (species.genus?.trim().isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              Text(species.genus!),
            ],

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _metric(
                    context,
                    icon: Icons.straighten,
                    label: 'Altura',
                    value: '${detail.heightMeters.toStringAsFixed(1)} m',
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _metric(
                    context,
                    icon: Icons.monitor_weight,
                    label: 'Peso',
                    value: '${detail.weightKilograms.toStringAsFixed(1)} kg',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Text('Grupos huevo', style: theme.textTheme.titleMedium),

            const SizedBox(height: 8),

            if (species.eggGroups.isEmpty)
              const Text('No hay grupos huevo disponibles.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final group in species.eggGroups)
                    Chip(label: Text(pokemonEggGroupLabel(group.name))),
                ],
              ),

            if (species.description?.trim().isNotEmpty ?? false) ...[
              const SizedBox(height: 16),

              Text('Descripcion', style: theme.textTheme.titleMedium),

              const SizedBox(height: 8),

              Text(species.description!.replaceAll(RegExp(r'\s+'), ' ').trim()),
            ],
          ],
        ),
      ),
    );
  }
}
