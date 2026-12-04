import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';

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
    'electric' => 'El\u00e9ctrico',
    'psychic' => 'Ps\u00edquico',
    'ice' => 'Hielo',
    'dragon' => 'Drag\u00f3n',
    'dark' => 'Siniestro',
    'fairy' => 'Hada',
    _ => formatPokemonName(type),
  };
}

Color pokemonTypeColor(String type) {
  return switch (type.toLowerCase()) {
    'normal' => const Color(0xFF66664C),
    'fighting' => const Color(0xFFA52A2A),
    'flying' => const Color(0xFF6455A5),
    'poison' => const Color(0xFF82358D),
    'ground' => const Color(0xFF87601C),
    'rock' => const Color(0xFF776418),
    'bug' => const Color(0xFF596C14),
    'ghost' => const Color(0xFF594075),
    'steel' => const Color(0xFF626773),
    'fire' => const Color(0xFFA94A20),
    'water' => const Color(0xFF285CA8),
    'grass' => const Color(0xFF38752B),
    'electric' => const Color(0xFF795C00),
    'psychic' => const Color(0xFFAA2A59),
    'ice' => const Color(0xFF256F78),
    'dragon' => const Color(0xFF5733A6),
    'dark' => const Color(0xFF524039),
    'fairy' => const Color(0xFFA33F76),
    _ => const Color(0xFF616161),
  };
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
            Icon(Icons.catching_pokemon, size: 64),
            SizedBox(height: 8),
            Text('Imagen no disponible'),
          ],
        ),
      );
    }

    final loader = widget.imageLoader ?? _loadCachedImage;

    return loader(context, urls[index], (context) {
      return _buildArtwork(context, urls, index + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    final pokemon = detail.pokemon;

    final theme = Theme.of(context);

    final primaryType = pokemon.types.isEmpty
        ? 'normal'
        : pokemon.types.first.name;

    final typeColor = pokemonTypeColor(primaryType);

    final name = formatPokemonName(pokemon.name);

    final urls = pokemonArtworkUrls(detail, shiny: _showShiny);

    return Card(
      clipBehavior: Clip.antiAlias,
      color: Color.alphaBlend(
        typeColor.withValues(alpha: 0.10),
        theme.colorScheme.surface,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '#${pokemon.nationalDexNumber.toString().padLeft(4, '0')}',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),

            Text(
              name,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in pokemon.types)
                  Container(
                    decoration: BoxDecoration(
                      color: pokemonTypeColor(type.name),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      pokemonTypeLabel(type.name),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 16),

            Center(
              child: Semantics(
                image: true,
                label: _showShiny ? '$name shiny' : name,
                child: SizedBox(
                  width: double.infinity,
                  height: 200,
                  child: _buildArtwork(context, urls, 0),
                ),
              ),
            ),

            if (_canShowShiny) ...[
              const SizedBox(height: 12),

              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Normal'),
                      selected: !_showShiny,
                      onSelected: (_) {
                        setState(() {
                          _showShiny = false;
                        });
                      },
                    ),
                    ChoiceChip(
                      avatar: const Icon(Icons.auto_awesome, size: 18),
                      label: const Text('Shiny'),
                      selected: _showShiny,
                      onSelected: (_) {
                        setState(() {
                          _showShiny = true;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
