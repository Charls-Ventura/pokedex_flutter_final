import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';
import 'pokemon_type_badge.dart' as type_badge;

typedef PokemonImageLoader = Widget Function(
  BuildContext context,
  String url,
  WidgetBuilder onError,
);

String formatPokemonName(String value) {
  return value
      .split(RegExp(r'[-_\s]+'))
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
      .join(' ');
}

// Mantenemos estas funciones públicas por compatibilidad
// con otros componentes que ya puedan utilizarlas.
String pokemonTypeLabel(String type) {
  return type_badge.pokemonTypeLabel(type);
}

Color pokemonTypeColor(String type) {
  return type_badge.pokemonTypeColor(type);
}

List<String> pokemonArtworkUrls(PokemonDetail detail, {required bool shiny}) {
  final candidates = shiny
      ? [detail.shinyArtworkUrl, detail.shinySpriteUrl]
      : [detail.pokemon.artworkUrl, detail.pokemon.spriteUrl];

  return List.unmodifiable(
    candidates
        .whereType<String>()
        .map((url) => url.trim())
        .where((url) => url.isNotEmpty)
        .toSet(),
  );
}

Widget _loadCachedImage(
  BuildContext context,
  String url,
  WidgetBuilder onError,
) {
  return CachedNetworkImage(
    key: ValueKey(url),
    imageUrl: url,
    fit: BoxFit.contain,
    placeholder: (context, url) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    },
    errorWidget: (context, url, error) {
      return onError(context);
    },
  );
}

class PokemonIdentityCard extends StatefulWidget {
  final PokemonDetail detail;
  final PokemonImageLoader? imageLoader;

  const PokemonIdentityCard({
    super.key,
    required this.detail,
    this.imageLoader,
  });

  @override
  State<PokemonIdentityCard> createState() => _PokemonIdentityCardState();
}

class _PokemonIdentityCardState extends State<PokemonIdentityCard> {
  static const _surface = Color(0xFF161921);
  static const _border = Color(0xFF343946);
  static const _muted = Color(0xFFB4BDCA);
  static const _red = Color(0xFFE53935);

  bool _showShiny = false;

  bool get _canShowShiny =>
      pokemonArtworkUrls(widget.detail, shiny: true).isNotEmpty;

  @override
  void didUpdateWidget(covariant PokemonIdentityCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.detail.id != widget.detail.id || !_canShowShiny) {
      _showShiny = false;
    }
  }

  Widget _buildArtwork(BuildContext context, List<String> urls, int index) {
    if (index >= urls.length) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.catching_pokemon, size: 64, color: Colors.white54),
            SizedBox(height: 8),
            Text(
              'Imagen no disponible',
              style: TextStyle(color: _muted, fontSize: 12),
            ),
          ],
        ),
      );
    }

    final loader = widget.imageLoader ?? _loadCachedImage;

    return loader(context, urls[index], (context) {
      return _buildArtwork(context, urls, index + 1);
    });
  }

  Widget _buildArtworkPanel(
    BuildContext context,
    List<String> urls,
    Color typeColor,
    String name,
  ) {
    return Container(
      width: double.infinity,
      height: 278,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: typeColor.withValues(alpha: 0.38)),
        gradient: RadialGradient(
          center: const Alignment(0, -0.10),
          radius: 0.85,
          colors: [typeColor.withValues(alpha: 0.35), const Color(0xFF101218)],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.catching_pokemon,
            size: 235,
            color: Colors.white.withValues(alpha: 0.055),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Center(
              child: Semantics(
                image: true,
                label: _showShiny ? '$name shiny' : name,
                child: SizedBox(
                  width: double.infinity,
                  height: 250,
                  child: _buildArtwork(context, urls, 0),
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'ARTWORK OFICIAL',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          if (_showShiny)
            const Positioned(
              top: 12,
              right: 12,
              child: Icon(
                Icons.auto_awesome,
                color: Color(0xFFF2C94C),
                size: 24,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildShinySelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ChoiceChip(
          label: const Text('Normal'),
          selected: !_showShiny,
          showCheckmark: false,
          selectedColor: _red,
          backgroundColor: const Color(0xFF252A35),
          side: BorderSide(color: !_showShiny ? _red : _border),
          labelStyle: TextStyle(
            color: !_showShiny ? Colors.white : _muted,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
          onSelected: (_) {
            setState(() {
              _showShiny = false;
            });
          },
        ),
        const SizedBox(width: 12),
        ChoiceChip(
          avatar: const Icon(
            Icons.auto_awesome,
            size: 17,
            color: Color(0xFFF2C94C),
          ),
          label: const Text('Shiny'),
          selected: _showShiny,
          showCheckmark: false,
          selectedColor: const Color(0xFF624E19),
          backgroundColor: const Color(0xFF252A35),
          side: BorderSide(
            color: _showShiny ? const Color(0xFFF2C94C) : _border,
          ),
          labelStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
          onSelected: _canShowShiny
              ? (_) {
                  setState(() {
                    _showShiny = true;
                  });
                }
              : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    final pokemon = detail.pokemon;

    final primaryType = pokemon.types.isEmpty
        ? 'normal'
        : pokemon.types.first.name;

    final typeColor = pokemonTypeColor(primaryType);
    final name = formatPokemonName(pokemon.name);

    final urls = pokemonArtworkUrls(detail, shiny: _showShiny);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: _surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: _border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _red.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _red.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    '#${pokemon.nationalDexNumber.toString().padLeft(4, '0')}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.catching_pokemon, color: _red, size: 22),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 12),

            // Ahora todos los tipos utilizan
            // los mismos colores sólidos.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in pokemon.types)
                  type_badge.PokemonTypeBadge(
                    type: type.name,
                    fontSize: 13,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 9,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 18),
            _buildArtworkPanel(context, urls, typeColor, name),
            if (_canShowShiny) ...[
              const SizedBox(height: 16),
              _buildShinySelector(),
            ],
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

/// Shared element available even before the full detail is loaded.
class PokemonNameHero extends StatelessWidget {
  final int pokemonId;
  final String name;
  final TextStyle style;
  final bool enabled;

  const PokemonNameHero({
    super.key,
    required this.pokemonId,
    required this.name,
    required this.style,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final label = Text(
      name.toUpperCase(),
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );

    if (!enabled) return label;

    return Hero(
      tag: 'catalog-pokemon-name-$pokemonId',
      child: Material(type: MaterialType.transparency, child: label),
    );
  }
}
