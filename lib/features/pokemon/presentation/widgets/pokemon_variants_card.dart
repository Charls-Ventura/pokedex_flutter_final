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
  static const _red = Color(0xFFE53935);
  static const _gold = Color(0xFFF2C94C);
  static const _purple = Color(0xFFB88CFF);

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

  // --------------------------------------------------
  // CLASIFICACIÓN DE FORMAS ESPECIALES
  // --------------------------------------------------

  bool _isMega(PokemonVariant variant) {
    // PokéAPI identifica las Megas con is_mega.
    return variant.forms.any((form) => form.isMega);
  }

  bool _isGigantamaxName(String name) {
    final normalized = name.toLowerCase();

    // Solo reconoce nombres enviados por PokéAPI.
    return normalized.endsWith('-gmax') || normalized.endsWith('-gigantamax');
  }

  bool _isGigantamax(PokemonVariant variant) {
    if (_isGigantamaxName(variant.name)) {
      return true;
    }

    return variant.forms.any(
      (form) =>
          _isGigantamaxName(form.name) ||
          _isGigantamaxName(form.formName ?? ''),
    );
  }

  bool _isSpecial(PokemonVariant variant) {
    return _isMega(variant) || _isGigantamax(variant);
  }

  String _specialLabel(PokemonVariant variant) {
    if (_isMega(variant)) {
      return 'MEGA EVOLUCIÓN';
    }

    if (_isGigantamax(variant)) {
      return 'GIGAMAX';
    }

    return 'FORMA ESPECIAL';
  }

  String _displayName(PokemonVariant variant) {
    return formatPokemonName(variant.name);
  }

  // --------------------------------------------------
  // IMÁGENES
  // --------------------------------------------------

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

  Widget _buildNetworkImage(String? url) {
    if (url == null || url.trim().isEmpty) {
      return _placeholder();
    }

    return CachedNetworkImage(
      key: ValueKey(url),
      imageUrl: url,
      fit: BoxFit.contain,
      placeholder: (context, imageUrl) =>
          const Center(child: CircularProgressIndicator()),
      errorWidget: (context, imageUrl, error) => _placeholder(),
    );
  }

  Widget _buildFormImage(PokemonFormInfo form) {
    final url = _shiny && form.hasShiny ? form.shinySpriteUrl : form.spriteUrl;

    return _buildNetworkImage(url);
  }

  // --------------------------------------------------
  // ACCESO RÁPIDO A FORMAS ESPECIALES
  // --------------------------------------------------

  Widget _buildSpecialVariants(
    List<PokemonVariant> variants,
    int selectedPokemonId,
  ) {
    final specialVariants = variants.where(_isSpecial).toList();

    if (specialVariants.isEmpty) {
      return const SizedBox.shrink();
    }

    final megas = specialVariants.where(_isMega).toList();

    final gigantamax = specialVariants
        .where((variant) => _isGigantamax(variant) && !_isMega(variant))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 30),

        const Row(
          children: [
            Icon(Icons.auto_awesome_rounded, color: _gold, size: 22),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'TRANSFORMACIONES ESPECIALES',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  color: _gold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        const Text(
          'Selecciona una transformación para consultar '
          'sus datos disponibles en PokéAPI.',
          style: TextStyle(fontSize: 12),
        ),

        if (megas.isNotEmpty) ...[
          const SizedBox(height: 15),

          const Text(
            'MEGA EVOLUCIONES',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: _purple,
            ),
          ),

          const SizedBox(height: 9),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final variant in megas)
                ChoiceChip(
                  key: ValueKey('special-mega-${variant.pokemonId}'),
                  avatar: const Icon(
                    Icons.auto_awesome,
                    size: 16,
                    color: _purple,
                  ),
                  label: Text(_displayName(variant)),
                  selected: variant.pokemonId == selectedPokemonId,
                  onSelected: (selected) {
                    if (selected && variant.pokemonId != selectedPokemonId) {
                      widget.onVariantSelected(variant);
                    }
                  },
                ),
            ],
          ),
        ],

        if (gigantamax.isNotEmpty) ...[
          const SizedBox(height: 15),

          const Text(
            'GIGAMAX',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: _red,
            ),
          ),

          const SizedBox(height: 9),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final variant in gigantamax)
                ChoiceChip(
                  key: ValueKey('special-gmax-${variant.pokemonId}'),
                  avatar: const Icon(Icons.bolt_rounded, size: 16, color: _red),
                  label: Text(_displayName(variant)),
                  selected: variant.pokemonId == selectedPokemonId,
                  onSelected: (selected) {
                    if (selected && variant.pokemonId != selectedPokemonId) {
                      widget.onVariantSelected(variant);
                    }
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }

  // --------------------------------------------------
  // INFORMACIÓN DE LA FORMA SELECCIONADA
  // --------------------------------------------------

  Widget _buildSelectedForm({
    required PokemonFormInfo form,
    required List<PokemonFormInfo> forms,
    required PokemonVariant variant,
    required ThemeData theme,
  }) {
    final canChangeForm = forms.length > 1;

    final isGigantamax =
        _isGigantamaxName(form.name) ||
        _isGigantamaxName(form.formName ?? '') ||
        _isGigantamax(variant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 32),

        Text('Detalle de la forma', style: theme.textTheme.titleMedium),

        const SizedBox(height: 10),

        if (canChangeForm) ...[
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
        ],

        if (form.isMega || isGigantamax) ...[
          Row(
            children: [
              Icon(
                form.isMega ? Icons.auto_awesome : Icons.bolt_rounded,
                color: form.isMega ? _purple : _red,
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _specialLabel(variant),
                  style: TextStyle(
                    color: form.isMega ? _purple : _red,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
        ],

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

        if (form.types.isNotEmpty) ...[
          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in form.types)
                Chip(label: Text(pokemonTypeLabel(type.name))),
            ],
          ),
        ],

        const SizedBox(height: 8),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (form.isMega) const Chip(label: Text('Mega')),

            if (isGigantamax) const Chip(label: Text('Gigamax')),

            if (form.isBattleOnly) const Chip(label: Text('Solo combate')),

            if (form.isDefault) const Chip(label: Text('Predeterminada')),
          ],
        ),

        const SizedBox(height: 8),

        const Text(
          'Las estadísticas y movimientos corresponden '
          'a la variante Pokémon seleccionada.',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // COMPONENTE PRINCIPAL
  // --------------------------------------------------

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

    final forms = current?.forms ?? <PokemonFormInfo>[];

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

    final showSelectedForm =
        current != null &&
        selectedForm != null &&
        (forms.length > 1 || _isSpecial(current));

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
                      label: Text(_displayName(variant)),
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
                style: TextStyle(fontSize: 12),
              ),
            ],

            _buildSpecialVariants(variants, detail.id),

            if (showSelectedForm)
              _buildSelectedForm(
                form: selectedForm,
                forms: forms,
                variant: current,
                theme: theme,
              ),
          ],
        ),
      ),
    );
  }
}
