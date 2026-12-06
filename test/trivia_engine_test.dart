import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/trivia/domain/trivia_engine.dart';

Pokemon pokemon(int id, String name) {
  return Pokemon(
    id: id,
    nationalDexNumber: id,
    name: name,
    artworkUrl: 'https://example.com/$id.png',
    types: const [],
  );
}

void main() {
  late TriviaEngine engine;
  late List<Pokemon> catalog;

  setUp(() {
    engine = TriviaEngine(random: Random(42));

    catalog = [
      pokemon(1, 'bulbasaur'),
      pokemon(2, 'ivysaur'),
      pokemon(3, 'venusaur'),
      pokemon(4, 'charmander'),
      pokemon(5, 'charmeleon'),
      pokemon(6, 'charizard'),
      pokemon(7, 'squirtle'),
      pokemon(8, 'wartortle'),
      pokemon(9, 'blastoise'),
      pokemon(25, 'pikachu'),
    ];
  });

  test('Requiere al menos cuatro Pokémon locales', () {
    expect(engine.canPlay(catalog.take(3).toList()), isFalse);

    expect(engine.canPlay(catalog), isTrue);
  });

  test('Genera diez preguntas diferentes', () {
    final questions = engine.generateQuestions(catalog);

    expect(questions.length, 10);

    final ids = questions.map((question) => question.pokemonId).toSet();

    expect(ids.length, 10);
  });

  test('Cada pregunta contiene cuatro opciones únicas', () {
    final questions = engine.generateQuestions(catalog);

    for (final question in questions) {
      expect(question.options.length, 4);
      expect(question.options.toSet().length, 4);

      expect(question.options, contains(question.pokemonName));

      expect(question.correctAnswer, question.pokemonName);
    }
  });

  test('Identifica correctamente las respuestas', () {
    final question = engine.generateQuestions(catalog).first;

    expect(question.isCorrect(question.correctAnswerIndex), isTrue);

    final wrongIndex = (question.correctAnswerIndex + 1) % 4;

    expect(question.isCorrect(wrongIndex), isFalse);
  });

  test('Calcula puntuación y porcentaje de aciertos', () {
    final questions = engine.generateQuestions(catalog);

    final answers = List<int?>.generate(questions.length, (index) {
      if (index < 7) {
        return questions[index].correctAnswerIndex;
      }

      return null;
    });

    final result = engine.calculateResult(
      questions: questions,
      answers: answers,
    );

    expect(result.correctAnswers, 7);
    expect(result.totalQuestions, 10);
    expect(result.score, 700);
    expect(result.accuracy, 0.7);
  });

  test('No permite jugar sin imágenes suficientes', () {
    final withoutImages = [
      Pokemon(
        id: 100,
        nationalDexNumber: 100,
        name: 'pokemon-sin-imagen',
        types: const [],
      ),
      ...catalog.take(3),
    ];

    expect(engine.canPlay(withoutImages), isFalse);

    expect(() => engine.generateQuestions(withoutImages), throwsStateError);
  });

  test('La generación es reproducible con una semilla', () {
    final first = TriviaEngine(random: Random(123)).generateQuestions(catalog);

    final second = TriviaEngine(random: Random(123)).generateQuestions(catalog);

    expect(
      first.map((question) => question.pokemonId).toList(),
      second.map((question) => question.pokemonId).toList(),
    );

    expect(
      first.map((question) => question.options).toList(),
      second.map((question) => question.options).toList(),
    );
  });
}
