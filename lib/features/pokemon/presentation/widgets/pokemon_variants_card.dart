import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';
import 'pokemon_identity_card.dart';

class PokemonVariantsCard extends StatefulWidget {
  final PokemonDetail detail;
  final ValueChanged<PokemonVariant> onVariantSelected;

  const PokemonVariantsCard({
    super.key,
    required this.detail,
    required this.onVariantSelected,
  });

  @override
  State<PokemonVariantsCard> createState() => _PokemonVariantsCardState();
}

class _PokemonVariantsCardState extends State<PokemonVariantsCard> {
  int? _formId;
  bool _shiny = false;

  @override
  void didUpdateWidget(covariant PokemonVariantsCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.detail.id != widget.detail.id) {
      _formId = null;
      _shiny = false;
    }
  }

  Widget _placeholder() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.catching_pokemon, size: 48),
          SizedBox(height: 8),
          Text('Imagen no disponible'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    final theme = Theme.of(context);

    final variants = [...detail.variants]
      ..sort((a, b) {
        if (a.isDefault != b.isDefault) {
          return a.isDefault ? -1 : 1;
        }

        return a.name.compareTo(b.name);
      });

    PokemonVariant? current;

    for (final variant in variants) {
      if (variant.pokemonId == detail.id) {
        current = variant;
        break;
      }
    }

    final forms = current?.forms ?? [];

    PokemonFormInfo? selectedForm;

    for (final form in forms) {
      if (form.id == _formId) {
        selectedForm = form;
        break;
      }
    }

    if (selectedForm == null && forms.isNotEmpty) {
      for (final form in forms) {
        if (form.isDefault) {
          selectedForm = form;
          break;
        }
      }

      selectedForm ??= forms.first;
    }

    final form = selectedForm;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Variantes y formas', style: theme.textTheme.titleLarge),

            const SizedBox(height: 8),

            if (variants.length <= 1)
              const Text('No hay otras variantes registradas.')
            else ...[
              const Text('Selecciona una variante:'),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final variant in variants)
                    ChoiceChip(
                      key: ValueKey('variant-${variant.pokemonId}'),
                      label: Text(formatPokemonName(variant.name)),
                      selected: variant.pokemonId == detail.id,
                      onSelected: (selected) {
                        if (selected && variant.pokemonId != detail.id) {
                          widget.onVariantSelected(variant);
                        }
                      },
                    ),
                ],
              ),

              const SizedBox(height: 8),

              const Text(
                'Cada variante consulta su propio detalle '
                'y los datos guardados localmente.',
              ),
            ],

            if (forms.length > 1 && form != null) ...[
              const Divider(height: 32),

              Text('Formas visuales', style: theme.textTheme.titleMedium),

              const SizedBox(height: 8),

              DropdownButton<int>(
                key: const ValueKey('pokemon-form-selector'),
                isExpanded: true,
                value: form.id,
                items: [
                  for (final item in forms)
                    DropdownMenuItem<int>(
                      value: item.id,
                      child: Text(
                        formatPokemonName(
                          item.formName?.isNotEmpty == true
                              ? item.formName!
                              : item.name,
                        ),
                      ),
                    ),
                ],
                onChanged: (id) {
                  setState(() {
                    _formId = id;
                    _shiny = false;
                  });
                },
              ),

              const SizedBox(height: 12),

              SizedBox(
                height: 150,
                width: double.infinity,
                child: _buildFormImage(form),
              ),

              if (form.hasShiny)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Forma shiny'),
                  value: _shiny,
                  onChanged: (value) {
                    setState(() {
                      _shiny = value;
                    });
                  },
                ),

              if (form.types.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in form.types)
                      Chip(label: Text(pokemonTypeLabel(type.name))),
                  ],
                ),

              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (form.isMega) const Chip(label: Text('Mega')),

                  if (form.isBattleOnly)
                    const Chip(label: Text('Solo combate')),

                  if (form.isDefault) const Chip(label: Text('Predeterminada')),
                ],
              ),

              const SizedBox(height: 8),

              const Text(
                'Las estadisticas y movimientos corresponden '
                'a la variante Pokemon seleccionada.',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFormImage(PokemonFormInfo form) {
    final url = _shiny && form.hasShiny ? form.shinySpriteUrl : form.spriteUrl;

    if (url == null || url.trim().isEmpty) {
      return _placeholder();
    }

    return CachedNetworkImage(
      key: ValueKey(url),
      imageUrl: url,
      fit: BoxFit.contain,
      placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator()),
      errorWidget: (context, url, error) => _placeholder(),
    );
  }
}
