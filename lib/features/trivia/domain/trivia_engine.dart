import 'dart:math';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';

/// Una pregunta de la trivia "¿Quién es este Pokémon?".
class TriviaQuestion {
  final int pokemonId;
  final String pokemonName;
  final String imageUrl;
  final List<String> options;
  final int correctAnswerIndex;

  TriviaQuestion({
    required this.pokemonId,
    required this.pokemonName,
    required this.imageUrl,
    required List<String> options,
    required this.correctAnswerIndex,
  }) : options = List.unmodifiable(options);

  String get correctAnswer => options[correctAnswerIndex];

  bool isCorrect(int selectedIndex) {
    return selectedIndex == correctAnswerIndex;
  }
}

/// Resultado en memoria de una partida.
/// En una etapa posterior se guardará en SQLite.
class TriviaGameResult {
  final int correctAnswers;
  final int totalQuestions;
  final int score;

  const TriviaGameResult({
    required this.correctAnswers,
    required this.totalQuestions,
    required this.score,
  });

  double get accuracy {
    if (totalQuestions == 0) return 0;

    return correctAnswers / totalQuestions;
  }
}

/// Genera preguntas usando exclusivamente Pokémon
/// que ya existen en el catálogo local.
class TriviaEngine {
  final Random _random;

  TriviaEngine({Random? random}) : _random = random ?? Random();

  static const int minimumPokemon = 4;
  static const int defaultQuestionCount = 10;
  static const int pointsPerCorrectAnswer = 100;

  /// Devuelve los Pokémon con imagen y nombre
  /// suficientes para construir preguntas.
  List<Pokemon> eligiblePokemon(List<Pokemon> catalog) {
    final unique = <String, Pokemon>{};

    for (final pokemon in catalog) {
      final name = pokemon.name.trim();
      final image = _imageFor(pokemon);

      if (name.isEmpty || image == null) continue;

      final key = name.toLowerCase();

      unique.putIfAbsent(key, () => pokemon);
    }

    return List.unmodifiable(unique.values);
  }

  bool canPlay(List<Pokemon> catalog) {
    return eligiblePokemon(catalog).length >= minimumPokemon;
  }

  /// Construye una partida reproducible cuando
  /// se proporciona un Random con semilla.
  ///
  /// Nunca utiliza servicios remotos.
  List<TriviaQuestion> generateQuestions(
    List<Pokemon> catalog, {
    int questionCount = defaultQuestionCount,
  }) {
    if (questionCount <= 0) {
      throw ArgumentError.value(
        questionCount,
        'questionCount',
        'Debe ser mayor que cero.',
      );
    }

    final available = eligiblePokemon(catalog);

    if (available.length < minimumPokemon) {
      throw StateError(
        'Se necesitan al menos $minimumPokemon '
        'Pokémon locales con imagen para jugar.',
      );
    }

    // Cada Pokémon aparece una sola vez como
    // respuesta correcta dentro de la partida.
    final shuffled = List<Pokemon>.of(available)..shuffle(_random);

    final count = min(questionCount, shuffled.length);
    final questions = <TriviaQuestion>[];

    for (final answer in shuffled.take(count)) {
      final incorrect =
          available
              .where(
                (pokemon) =>
                    pokemon.name.toLowerCase() != answer.name.toLowerCase(),
              )
              .toList()
            ..shuffle(_random);

      final options = <String>[
        answer.name,
        ...incorrect.take(3).map((pokemon) => pokemon.name),
      ]..shuffle(_random);

      questions.add(
        TriviaQuestion(
          pokemonId: answer.id,
          pokemonName: answer.name,
          imageUrl: _imageFor(answer)!,
          options: options,
          correctAnswerIndex: options.indexOf(answer.name),
        ),
      );
    }

    return List.unmodifiable(questions);
  }

  /// Calcula el resultado sin modificar datos
  /// ni guardar información del usuario.
  TriviaGameResult calculateResult({
    required List<TriviaQuestion> questions,
    required List<int?> answers,
  }) {
    if (questions.length != answers.length) {
      throw ArgumentError(
        'Debe existir una respuesta por pregunta. '
        'Utiliza null para preguntas sin responder.',
      );
    }

    var correct = 0;

    for (var i = 0; i < questions.length; i++) {
      final selected = answers[i];

      if (selected != null && questions[i].isCorrect(selected)) {
        correct++;
      }
    }

    return TriviaGameResult(
      correctAnswers: correct,
      totalQuestions: questions.length,
      score: correct * pointsPerCorrectAnswer,
    );
  }

  String? _imageFor(Pokemon pokemon) {
    final candidates = [pokemon.artworkUrl, pokemon.spriteUrl];

    for (final candidate in candidates) {
      final value = candidate?.trim();

      if (value == null || value.isEmpty) continue;

      final uri = Uri.tryParse(value);

      if (uri != null &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.host.isNotEmpty) {
        return value;
      }
    }

    return null;
  }
}
