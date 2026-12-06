import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';

import '../../pokemon/domain/entities/pokemon.dart';
import '../domain/trivia_engine.dart';

/// Uses the same disk cache as the catalog and keeps the selected images in
/// memory for the round, so losing the connection mid-game has no effect.
Future<Map<int, Uint8List>> loadTriviaImages(
  TriviaEngine engine,
  List<Pokemon> candidates,
) async {
  final cache = CachedNetworkImageProvider.defaultCacheManager;
  final images = <int, Uint8List>{};

  Future<void> load(Pokemon pokemon, {required bool allowDownload}) async {
    final url = engine.imageUrlFor(pokemon);
    if (url == null) return;
    try {
      final file = allowDownload
          ? await cache.getSingleFile(url).timeout(const Duration(seconds: 3))
          : (await cache.getFileFromCache(url))?.file;
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.isNotEmpty) images[pokemon.id] = bytes;
    } catch (_) {
      // Missing, expired or unavailable images cannot become questions.
    }
  }

  for (var offset = 0; offset < candidates.length; offset += 10) {
    await Future.wait(
      candidates
          .skip(offset)
          .take(10)
          .map((pokemon) => load(pokemon, allowDownload: false)),
    );
    if (images.length >= TriviaEngine.defaultQuestionCount) break;
  }
  if (images.length < TriviaEngine.minimumPokemon) {
    await Future.wait(
      candidates
          .where((pokemon) => !images.containsKey(pokemon.id))
          .take(TriviaEngine.defaultQuestionCount)
          .map((pokemon) => load(pokemon, allowDownload: true)),
    );
  }

  return images;
}
