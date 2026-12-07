import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';
import 'pokemon_identity_card.dart';

enum _TransformationType { mega, gigantamax, dynamax }

class PokemonTransformationsCard extends StatelessWidget {
  final List<PokemonVariant> variants;
  final ValueChanged<PokemonVariant> onVariantSelected;

  const PokemonTransformationsCard({
    super.key,
    required this.variants,
    required this.onVariantSelected,
  });

  static const _surface = Color(0xFF181B24);
  static const _cardSurface = Color(0xFF20242F);
  static const _border = Color(0xFF343946);
  static const _red = Color(0xFFE53935);
  static const _gold = Color(0xFFF2C94C);
  static const _purple = Color(0xFFB88CFF);
  static const _muted = Color(0xFFADB6C7);

  // --------------------------------------------------
  // IDENTIFICAR TRANSFORMACIONES
  // --------------------------------------------------

  _TransformationType? _typeOf(PokemonVariant variant) {
    final name = variant.name.toLowerCase();

    if (variant.forms.any((form) => form.isMega) || name.contains('-mega')) {
      return _TransformationType.mega;
    }

    if (_hasSuffix(name, 'gmax') ||
        _hasSuffix(name, 'gigantamax') ||
        variant.forms.any(
          (form) =>
              _hasSuffix(form.name.toLowerCase(), 'gmax') ||
              _hasSuffix((form.formName ?? '').toLowerCase(), 'gmax') ||
              _hasSuffix(form.name.toLowerCase(), 'gigantamax'),
        )) {
      return _TransformationType.gigantamax;
    }

    if (_hasSuffix(name, 'dynamax') ||
        variant.forms.any(
          (form) =>
              _hasSuffix(form.name.toLowerCase(), 'dynamax') ||
              _hasSuffix((form.formName ?? '').toLowerCase(), 'dynamax'),
        )) {
      return _TransformationType.dynamax;
    }

    return null;
  }

  bool _hasSuffix(String name, String suffix) {
    return name == suffix || name.endsWith('-$suffix');
  }

  // --------------------------------------------------
  // IMÁGENES DE LAS TRANSFORMACIONES
  // --------------------------------------------------

  String? _imageUrl(PokemonVariant variant) {
    final urls = [
      variant.artworkUrl,
      variant.spriteUrl,
      for (final form in variant.forms) form.spriteUrl,
    ];

    for (final url in urls) {
      if (url != null && url.trim().isNotEmpty) {
        return url;
      }
    }

    return null;
  }

  Widget _image(PokemonVariant variant) {
    final url = _imageUrl(variant);

    if (url == null) {
      return const Center(
        child: Icon(Icons.catching_pokemon, size: 58, color: _muted),
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      errorWidget: (context, url, error) => const Center(
        child: Icon(Icons.catching_pokemon, size: 58, color: _muted),
      ),
    );
  }

  // --------------------------------------------------
  // TARJETA CON IMAGEN Y BOTÓN VER
  // --------------------------------------------------

  Widget _transformationTile(
    PokemonVariant variant, {
    required Color accent,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 128,
            width: double.infinity,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: _image(variant),
          ),

          const SizedBox(height: 10),

          Text(
            formatPokemonName(variant.name),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: ValueKey('transformation-view-${variant.pokemonId}'),
              onPressed: () => onVariantSelected(variant),
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 11),
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: const Text(
                'Ver',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SECCIONES SIN ICONOS DECORATIVOS
  // --------------------------------------------------

  Widget _section({
    required String title,
    required Color color,
    required List<PokemonVariant> items,
  }) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),

        Text(
          title,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
          ),
        ),

        const SizedBox(height: 12),

        LayoutBuilder(
          builder: (context, constraints) {
            final available = constraints.maxWidth;
            final columns = available < 280 ? 1 : 2;
            const spacing = 10.0;

            final width = (available - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final variant in items)
                  _transformationTile(variant, accent: color, width: width),
              ],
            );
          },
        ),
      ],
    );
  }

  // --------------------------------------------------
  // COMPONENTE PRINCIPAL
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final megas = <PokemonVariant>[];
    final gigantamax = <PokemonVariant>[];
    final dynamax = <PokemonVariant>[];

    final seen = <int>{};

    for (final variant in variants) {
      if (!seen.add(variant.pokemonId)) {
        continue;
      }

      switch (_typeOf(variant)) {
        case _TransformationType.mega:
          megas.add(variant);

        case _TransformationType.gigantamax:
          gigantamax.add(variant);

        case _TransformationType.dynamax:
          dynamax.add(variant);

        case null:
          break;
      }
    }

    if (megas.isEmpty && gigantamax.isEmpty && dynamax.isEmpty) {
      return const SizedBox.shrink();
    }

    megas.sort((a, b) => a.name.compareTo(b.name));
    gigantamax.sort((a, b) => a.name.compareTo(b.name));
    dynamax.sort((a, b) => a.name.compareTo(b.name));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TÍTULO PRINCIPAL SIN BRILLITOS
          const Text(
            'TRANSFORMACIONES ESPECIALES',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Selecciona Ver para abrir la ficha de '
            'la transformación disponible.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
          ),

          // MEGA EVOLUCIONES
          _section(title: 'MEGA EVOLUCIÓN', color: _purple, items: megas),

          // GIGAMAX
          _section(title: 'DINAMAX / GIGAMAX', color: _red, items: gigantamax),

          // DINAMAX
          _section(title: 'DINAMAX', color: _gold, items: dynamax),
        ],
      ),
    );
  }
}
