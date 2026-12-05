import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';
import 'pokemon_identity_card.dart';

String summarizeAbilityEffect(String? effect) {
  final normalized = effect?.replaceAll(RegExp(r'\s+'), ' ').trim();

  if (normalized == null || normalized.isEmpty) {
    return 'Descripci\u00f3n no disponible.';
  }

  final characters = normalized.runes.toList();

  if (characters.length <= 160) {
    return normalized;
  }

  final shortened = String.fromCharCodes(characters.take(159)).trimRight();

  return '$shortened\u2026';
}

class PokemonAbilitiesCard extends StatelessWidget {
  final List<PokemonAbility> abilities;

  const PokemonAbilitiesCard({super.key, required this.abilities});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final orderedAbilities = [...abilities]
      ..sort((first, second) {
        final hiddenComparison = (first.isHidden ? 1 : 0).compareTo(
          second.isHidden ? 1 : 0,
        );

        if (hiddenComparison != 0) {
          return hiddenComparison;
        }

        return first.slot.compareTo(second.slot);
      });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Habilidades',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            if (orderedAbilities.isEmpty)
              const Text('No hay habilidades disponibles.')
            else
              for (final ability in orderedAbilities)
                _buildAbility(context, ability),
          ],
        ),
      ),
    );
  }

  Widget _buildAbility(BuildContext context, PokemonAbility ability) {
    final theme = Theme.of(context);

    final color = ability.isHidden
        ? theme.colorScheme.tertiary
        : theme.colorScheme.primary;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                ability.isHidden ? Icons.visibility_off_outlined : Icons.bolt,
                color: color,
                size: 22,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  formatPokemonName(ability.name),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          if (ability.isHidden) ...[
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Oculta',
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ),
          ],

          const SizedBox(height: 10),

          Text(
            summarizeAbilityEffect(ability.effectSummary),
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
