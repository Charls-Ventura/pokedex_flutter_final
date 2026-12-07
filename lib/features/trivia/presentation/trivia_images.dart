import 'dart:math';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';

import '../../pokemon/domain/entities/pokemon.dart';
import '../domain/trivia_engine.dart';

/// Prepara imágenes de Pokémon para una partida de Trivia.
///
/// - Selecciona candidatos aleatoriamente.
/// - Reutiliza imágenes guardadas en caché.
/// - Intenta ampliar el grupo cuando hay conexión.
/// - Mantiene las imágenes en memoria durante la partida.
/// - Permite jugar sin Internet si existen suficientes
///   imágenes almacenadas.
Future<Map<int, Uint8List>> loadTriviaImages(
  TriviaEngine engine,
  List<Pokemon> candidates,
) async {
  final cache = CachedNetworkImageProvider.defaultCacheManager;

  final images = <int, Uint8List>{};

  const maximumImages = 30;
  const targetImages = 20;
  const batchSize = 10;
  const maximumDownloadAttempts = 30;

  // Cada partida explora Pokémon diferentes.
  final shuffled = List<Pokemon>.of(candidates)..shuffle(Random());

  // ==================================================
  // 1. BUSCAR IMÁGENES YA GUARDADAS
  // ==================================================

  Future<void> loadCached(Pokemon pokemon) async {
    if (images.containsKey(pokemon.id)) return;

    final url = engine.imageUrlFor(pokemon);
    if (url == null) return;

    try {
      final cached = await cache.getFileFromCache(url);

      if (cached == null) return;

      final bytes = await cached.file.readAsBytes();

      if (bytes.isNotEmpty) {
        images[pokemon.id] = bytes;
      }
    } catch (_) {
      // Una imagen dañada o ausente no impide
      // continuar buscando otras.
    }
  }

  for (
    var offset = 0;
    offset < shuffled.length && images.length < maximumImages;
    offset += batchSize
  ) {
    await Future.wait(shuffled.skip(offset).take(batchSize).map(loadCached));
  }

  // ==================================================
  // 2. AMPLIAR EL GRUPO CON NUEVAS IMÁGENES
  // ==================================================

  Future<void> downloadImage(Pokemon pokemon) async {
    if (images.containsKey(pokemon.id)) return;

    final url = engine.imageUrlFor(pokemon);
    if (url == null) return;

    try {
      final file = await cache
          .getSingleFile(url)
          .timeout(const Duration(seconds: 3));

      final bytes = await file.readAsBytes();

      if (bytes.isNotEmpty) {
        images[pokemon.id] = bytes;
      }
    } catch (_) {
      // Si estamos offline o falla una descarga,
      // seguimos usando las imágenes disponibles.
    }
  }

  if (images.length < targetImages) {
    final missing = shuffled
        .where((pokemon) => !images.containsKey(pokemon.id))
        .take(maximumDownloadAttempts)
        .toList();

    for (
      var offset = 0;
      offset < missing.length && images.length < targetImages;
      offset += batchSize
    ) {
      await Future.wait(
        missing.skip(offset).take(batchSize).map(downloadImage),
      );
    }
  }

  // ==================================================
  // 3. ENTREGAR LAS IMÁGENES PARA LA PARTIDA
  // ==================================================

  return images;
}
