import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:pokedex_flutter/features/favorites/domain/entities/favorite.dart';
import 'package:pokedex_flutter/features/favorites/domain/repositories/favorite_repository.dart';

import '../../domain/entities/pokemon_detail.dart';
import 'pokemon_identity_card.dart';
import 'pokemon_share_card.dart';

const pokemonShareChannel = MethodChannel('pokedex_flutter/share');

String buildPokemonShareText(PokemonDetail detail) {
  final pokemon = detail.pokemon;
  final name = formatPokemonName(pokemon.name);

  final number = pokemon.nationalDexNumber.toString().padLeft(3, '0');

  final types = pokemon.types
      .map((type) => pokemonTypeLabel(type.name))
      .join(' / ');

  return [
    '$name #$number',
    if (types.isNotEmpty) 'Tipos: $types',
    'Altura: ${detail.heightMeters} m',
    'Peso: ${detail.weightKilograms} kg',
    'Estadisticas base: ${detail.stats.total}',
    'Compartido desde Pokedex Flutter',
  ].join('\n');
}

Future<bool> sharePokemonText(String text) async {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await pokemonShareChannel.invokeMethod<void>('shareText', {'text': text});

    return true;
  }

  await Clipboard.setData(ClipboardData(text: text));

  return false;
}

class PokemonActionsCard extends StatefulWidget {
  final PokemonDetail detail;
  final FavoriteRepository? favoriteRepository;
  final VoidCallback onOpenGames;
  final Future<bool> Function(String)? shareAction;

  const PokemonActionsCard({
    super.key,
    required this.detail,
    this.favoriteRepository,
    required this.onOpenGames,
    this.shareAction,
  });

  @override
  State<PokemonActionsCard> createState() => _PokemonActionsCardState();
}

class _PokemonActionsCardState extends State<PokemonActionsCard> {
  Stream<List<Favorite>>? _favorites;
  bool _saving = false;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();

    _favorites = widget.favoriteRepository?.watchFavorites();
  }

  @override
  void didUpdateWidget(covariant PokemonActionsCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.favoriteRepository != widget.favoriteRepository) {
      _favorites = widget.favoriteRepository?.watchFavorites();
    }
  }

  void _message(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleFavorite(bool favorite) async {
    final repository = widget.favoriteRepository;

    if (_saving || repository == null) return;

    final id = widget.detail.id;

    setState(() => _saving = true);

    try {
      if (favorite) {
        await repository.removeFavorite(id);
        _message('Eliminado de favoritos');
      } else {
        await repository.addFavorite(id);
        _message('Agregado a favoritos');
      }
    } catch (_) {
      _message('No se pudo modificar el favorito.');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _share(BuildContext buttonContext) async {
    if (_sharing) return;

    setState(() => _sharing = true);

    try {
      final detail = widget.detail;
      final shareText =
          widget.shareAction ??
          (!kIsWeb && defaultTargetPlatform == TargetPlatform.linux
              ? sharePokemonText
              : null);
      if (shareText != null) {
        final nativeShare = await shareText(buildPokemonShareText(detail));
        if (!nativeShare) {
          _message('Informacion copiada al portapapeles.');
        }
        return;
      }

      final box = buttonContext.findRenderObject() as RenderBox?;
      final anchor = box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size;
      final png = await renderPokemonShareCard(detail);
      if (!mounted) return;

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(png, mimeType: 'image/png')],
          fileNameOverrides: ['pokemon-${detail.id}.png'],
          sharePositionOrigin: anchor,
        ),
      );
    } catch (_) {
      _message('No se pudo compartir el Pokemon.');
    } finally {
      if (mounted) {
        setState(() => _sharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final versions = widget.detail.availableVersionGroups;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Acciones', style: theme.textTheme.titleLarge),

            const SizedBox(height: 12),

            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (widget.favoriteRepository != null)
                  StreamBuilder<List<Favorite>>(
                    stream: _favorites,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Text('Favoritos no disponibles.');
                      }

                      final favorite =
                          snapshot.data?.any(
                            (item) => item.pokemonId == widget.detail.id,
                          ) ??
                          false;

                      return OutlinedButton.icon(
                        key: const ValueKey('toggle-pokemon-favorite'),
                        onPressed: !snapshot.hasData || _saving
                            ? null
                            : () => _toggleFavorite(favorite),
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (child, animation) {
                            return ScaleTransition(
                              scale: animation,
                              child: child,
                            );
                          },
                          child: Icon(
                            favorite ? Icons.favorite : Icons.favorite_border,
                            key: ValueKey(favorite),
                            color: favorite ? Colors.red : null,
                          ),
                        ),
                        label: Text(favorite ? 'Quitar favorito' : 'Favorito'),
                      );
                    },
                  ),

                Builder(
                  builder: (buttonContext) => OutlinedButton.icon(
                    key: const ValueKey('share-pokemon'),
                    onPressed: _sharing ? null : () => _share(buttonContext),
                    icon: const Icon(Icons.share),
                    label: const Text('Compartir'),
                  ),
                ),
              ],
            ),

            const Divider(height: 28),

            Text('Juegos', style: theme.textTheme.titleMedium),

            const SizedBox(height: 8),

            if (versions.isEmpty)
              const Text('No hay versiones de juegos disponibles.')
            else ...[
              Text('${versions.length} grupos de versiones disponibles.'),

              const SizedBox(height: 8),

              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final version in versions.take(3))
                    Chip(label: Text(formatPokemonName(version.name))),
                ],
              ),

              TextButton.icon(
                key: const ValueKey('open-pokemon-games'),
                onPressed: widget.onOpenGames,
                icon: const Icon(Icons.sports_esports),
                label: const Text('Juegos y movimientos'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
