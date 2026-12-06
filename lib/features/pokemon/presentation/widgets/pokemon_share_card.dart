import 'dart:async';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pokemon_detail.dart';
import 'pokemon_identity_card.dart';

/// Renders an independent PNG. A missing image never prevents sharing.
Future<Uint8List> renderPokemonShareCard(
  PokemonDetail detail, {
  ImageProvider? artwork,
}) async {
  final pokemon = detail.pokemon;
  final urls = pokemonArtworkUrls(detail, shiny: false);
  final photo = await _loadArtwork(
    artwork ?? (urls.isEmpty ? null : CachedNetworkImageProvider(urls.first)),
  );
  final type = pokemon.types.firstOrNull;
  final accent = pokemonTypeColor(type?.name ?? 'normal');
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const bounds = Rect.fromLTWH(0, 0, 600, 720);
  canvas.drawRect(
    bounds,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF101218),
          Color.lerp(Colors.black, accent, 0.40)!,
        ],
      ).createShader(bounds),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(bounds.deflate(15), const Radius.circular(28)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = accent,
  );

  final number = pokemon.nationalDexNumber.toString().padLeft(3, '0');
  _drawText(canvas, 'POKÉDEX  /  #$number', 45, 42, 24, color: Colors.white70);
  _drawText(canvas, formatPokemonName(pokemon.name), 45, 83, 49);

  final imageRect = const Rect.fromLTWH(130, 158, 340, 340);
  canvas.drawCircle(
    imageRect.center,
    145,
    Paint()..color = accent.withValues(alpha: 0.22),
  );
  if (photo != null) {
    final source = Size(photo.width.toDouble(), photo.height.toDouble());
    final fitted = applyBoxFit(BoxFit.contain, source, imageRect.size);
    canvas.drawImageRect(
      photo,
      Offset.zero & source,
      Alignment.center.inscribe(fitted.destination, imageRect),
      Paint()..filterQuality = FilterQuality.medium,
    );
  } else {
    final center = imageRect.center;
    final outline = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7;
    canvas.drawCircle(center, 62, outline);
    canvas.drawLine(
      center.translate(-62, 0),
      center.translate(-18, 0),
      outline,
    );
    canvas.drawLine(center.translate(18, 0), center.translate(62, 0), outline);
    canvas.drawCircle(center, 18, outline);
  }

  final types = pokemon.types.map((type) => pokemonTypeLabel(type.name));
  _drawText(canvas, types.join('  /  '), 45, 527, 32);
  _drawText(
    canvas,
    'Altura ${detail.heightMeters} m  ·  Peso ${detail.weightKilograms} kg',
    45,
    594,
    26,
    color: Colors.white70,
  );
  _drawText(
    canvas,
    'Estadísticas base · ${detail.stats.total}',
    45,
    641,
    25,
    color: Colors.white70,
  );

  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(600, 720);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('No se pudo generar la tarjeta PNG.');
      return Uint8List.sublistView(data);
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
    photo?.dispose();
  }
}

void _drawText(
  Canvas canvas,
  String text,
  double x,
  double y,
  double size, {
  Color color = Colors.white,
}) {
  final label = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w700,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: 600 - x - 45);
  label.paint(canvas, Offset(x, y));
  label.dispose();
}

Future<ui.Image?> _loadArtwork(ImageProvider? artwork) async {
  if (artwork == null) return null;

  final stream = artwork.resolve(ImageConfiguration.empty);
  final result = Completer<ui.Image?>();
  final listener = ImageStreamListener(
    (info, _) {
      try {
        if (!result.isCompleted) result.complete(info.image.clone());
      } finally {
        info.dispose();
      }
    },
    onError: (error, stackTrace) {
      if (!result.isCompleted) result.complete(null);
    },
  );
  stream.addListener(listener);
  try {
    return await result.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () => null,
    );
  } finally {
    stream.removeListener(listener);
  }
}
