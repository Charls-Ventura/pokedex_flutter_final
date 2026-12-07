import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';
import 'pokemon_matchups_card.dart';

class PokemonBreedingCard extends StatelessWidget {
  final PokemonSpeciesInfo species;

  const PokemonBreedingCard({super.key, required this.species});

  static const _surface = Color(0xFF181B24);
  static const _border = Color(0xFF343946);
  static const _muted = Color(0xFFADB6C7);
  static const _maleColor = Color(0xFF579FE9);
  static const _femaleColor = Color(0xFFEC80AF);

  bool get _hasGenderRate =>
      species.genderRate != null &&
      species.genderRate! >= -1 &&
      species.genderRate! <= 8;

  double get _femalePercentage => (species.genderRate ?? 0) * 12.5;

  double get _malePercentage => 100 - _femalePercentage;

  Widget _sectionTitle(String value) {
    return Text(
      value,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _buildEggGroups() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Grupos huevo'),

        const SizedBox(height: 12),

        if (species.eggGroups.isEmpty)
          const Text(
            'No hay grupos huevo disponibles.',
            style: TextStyle(color: _muted),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final group in species.eggGroups)
                Chip(label: Text(pokemonEggGroupLabel(group.name))),
            ],
          ),
      ],
    );
  }

  Widget _buildGender() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Distribución por sexo'),

        const SizedBox(height: 12),

        if (!_hasGenderRate)
          const Text(
            'Dato no disponible. Actualiza los detalles '
            'del Pokémon para consultarlo.',
            style: TextStyle(color: _muted),
          )
        else if (species.genderRate == -1)
          const Text(
            'Pokémon sin género.',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          )
        else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 13,
              child: Row(
                children: [
                  if (species.genderRate! < 8)
                    Expanded(
                      flex: 8 - species.genderRate!,
                      child: const ColoredBox(color: _maleColor),
                    ),
                  if (species.genderRate! > 0)
                    Expanded(
                      flex: species.genderRate!,
                      child: const ColoredBox(color: _femaleColor),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: Text(
                  '♂ Macho: ${_malePercentage.toStringAsFixed(1)} %',
                  style: const TextStyle(
                    color: _maleColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '♀ Hembra: ${_femalePercentage.toStringAsFixed(1)} %',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: _femaleColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildHatching() {
    final counter = species.hatchCounter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Eclosión de huevos'),

        const SizedBox(height: 10),

        if (counter == null || counter < 0)
          const Text(
            'Dato no disponible. Actualiza los detalles '
            'del Pokémon para consultarlo.',
            style: TextStyle(color: _muted),
          )
        else ...[
          Text(
            '$counter',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 3),

          const Text(
            'Contador inicial de eclosión',
            style: TextStyle(color: _muted, fontSize: 12),
          ),

          const SizedBox(height: 8),

          const Text(
            'El número de pasos necesario para '
            'eclosionar depende de la versión del '
            'videojuego y de sus bonificaciones.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.5),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEggGroups(),

          const SizedBox(height: 20),
          const Divider(color: _border),
          const SizedBox(height: 15),

          _buildGender(),

          const SizedBox(height: 20),
          const Divider(color: _border),
          const SizedBox(height: 15),

          _buildHatching(),
        ],
      ),
    );
  }
}
