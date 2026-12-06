import 'package:material_ui/material_ui.dart';

String pokemonTypeLabel(String type) {
  return switch (type.toLowerCase()) {
    'normal' => 'Normal',
    'fighting' => 'Lucha',
    'flying' => 'Volador',
    'poison' => 'Veneno',
    'ground' => 'Tierra',
    'rock' => 'Roca',
    'bug' => 'Bicho',
    'ghost' => 'Fantasma',
    'steel' => 'Acero',
    'fire' => 'Fuego',
    'water' => 'Agua',
    'grass' => 'Planta',
    'electric' => 'Eléctrico',
    'psychic' => 'Psíquico',
    'ice' => 'Hielo',
    'dragon' => 'Dragón',
    'dark' => 'Siniestro',
    'fairy' => 'Hada',
    _ => type,
  };
}

Color pokemonTypeColor(String type) {
  return switch (type.toLowerCase()) {
    'normal' => const Color(0xFFA8A77A),
    'fighting' => const Color(0xFFC22E28),
    'flying' => const Color(0xFFA98FF3),
    'poison' => const Color(0xFFA33EA1),
    'ground' => const Color(0xFFE2BF65),
    'rock' => const Color(0xFFB6A136),
    'bug' => const Color(0xFFA6B91A),
    'ghost' => const Color(0xFF735797),
    'steel' => const Color(0xFFB7B7CE),
    'fire' => const Color(0xFFEE8130),
    'water' => const Color(0xFF6390F0),
    'grass' => const Color(0xFF7AC74C),
    'electric' => const Color(0xFFF7D02C),
    'psychic' => const Color(0xFFF95587),
    'ice' => const Color(0xFF96D9D6),
    'dragon' => const Color(0xFF6F35FC),
    'dark' => const Color(0xFF705746),
    'fairy' => const Color(0xFFD685AD),
    _ => const Color(0xFF6B7280),
  };
}

Color pokemonTypeTextColor(String type) {
  return switch (type.toLowerCase()) {
    'electric' ||
    'ice' ||
    'normal' ||
    'ground' ||
    'rock' ||
    'steel' ||
    'flying' => const Color(0xFF111827),
    _ => Colors.white,
  };
}

class PokemonTypeBadge extends StatelessWidget {
  final String type;
  final EdgeInsetsGeometry? padding;
  final double fontSize;

  const PokemonTypeBadge({
    super.key,
    required this.type,
    this.padding,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final background = pokemonTypeColor(type);
    final foreground = pokemonTypeTextColor(type);

    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: background.withValues(alpha: 0.22),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        pokemonTypeLabel(type),
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          color: foreground,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          height: 1.05,
        ),
      ),
    );
  }
}
