import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/features/trivia/data/repositories/trivia_history_repository.dart';
import 'package:pokedex_flutter/features/trivia/domain/trivia_engine.dart';

void main() {
  group('Historial local de Trivia', () {
    test('Guarda una partida y recupera su resultado', () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(database.close);

      final repository = TriviaHistoryRepository(database);

      const result = TriviaGameResult(
        correctAnswers: 7,
        totalQuestions: 10,
        score: 700,
      );

      final gameId = await repository.saveResult(
        result: result,
        playedAt: DateTime.utc(2026, 12, 6, 10, 30),
        durationSeconds: 120,
      );

      expect(gameId, greaterThan(0));

      final games = await repository.getRecentGames();

      expect(games, hasLength(1));

      final game = games.single;

      expect(game.id, gameId);
      expect(game.score, 700);
      expect(game.correctAnswers, 7);
      expect(game.totalQuestions, 10);
      expect(game.durationSeconds, 120);
      expect(game.playedAt.toUtc(), DateTime.utc(2026, 12, 6, 10, 30));
    });

    test('Ordena el ranking por mejor puntuación', () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(database.close);

      final repository = TriviaHistoryRepository(database);

      for (final score in [300, 900, 500, 700]) {
        await repository.saveResult(
          result: TriviaGameResult(
            correctAnswers: score ~/ 100,
            totalQuestions: 10,
            score: score,
          ),
        );
      }

      final ranking = await repository.getBestGames(limit: 3);

      expect(ranking.map((game) => game.score).toList(), [900, 700, 500]);
    });

    test('Calcula estadísticas acumuladas correctamente', () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(database.close);

      final repository = TriviaHistoryRepository(database);

      final initiallyEmpty = await repository.getStats();

      expect(initiallyEmpty.gamesPlayed, 0);
      expect(initiallyEmpty.bestScore, 0);
      expect(initiallyEmpty.accuracyPercentage, 0);

      await repository.saveResult(
        result: const TriviaGameResult(
          correctAnswers: 8,
          totalQuestions: 10,
          score: 800,
        ),
      );

      await repository.saveResult(
        result: const TriviaGameResult(
          correctAnswers: 6,
          totalQuestions: 10,
          score: 600,
        ),
      );

      final stats = await repository.getStats();

      expect(stats.gamesPlayed, 2);
      expect(stats.bestScore, 800);
      expect(stats.totalScore, 1400);
      expect(stats.totalCorrectAnswers, 14);
      expect(stats.totalQuestions, 20);
      expect(stats.averageScore, 700);
      expect(stats.accuracyPercentage, 70);
      expect(stats.hasPerfectGame, isFalse);
    });

    test('Rechaza resultados inválidos', () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());

      addTearDown(database.close);

      final repository = TriviaHistoryRepository(database);

      await expectLater(
        repository.saveResult(
          result: const TriviaGameResult(
            correctAnswers: 11,
            totalQuestions: 10,
            score: 1100,
          ),
        ),
        throwsArgumentError,
      );

      await expectLater(
        repository.saveResult(
          result: const TriviaGameResult(
            correctAnswers: 5,
            totalQuestions: 10,
            score: 500,
          ),
          durationSeconds: -1,
        ),
        throwsArgumentError,
      );

      expect(await repository.getRecentGames(), isEmpty);
    });

    test('Conserva partidas al cerrar y reabrir SQLite', () async {
      final directory = await Directory.systemTemp.createTemp(
        'pokedex_trivia_history_',
      );

      final file = File(
        '${directory.path}'
        '${Platform.pathSeparator}'
        'pokedex.sqlite',
      );

      addTearDown(() async {
        await directory.delete(recursive: true);
      });

      final firstDatabase = AppDatabase.forTesting(NativeDatabase(file));

      try {
        final repository = TriviaHistoryRepository(firstDatabase);

        await repository.saveResult(
          result: const TriviaGameResult(
            correctAnswers: 4,
            totalQuestions: 4,
            score: 400,
          ),
          durationSeconds: 94,
        );
      } finally {
        await firstDatabase.close();
      }

      final reopenedDatabase = AppDatabase.forTesting(NativeDatabase(file));

      try {
        final repository = TriviaHistoryRepository(reopenedDatabase);

        final games = await repository.getRecentGames();
        final stats = await repository.getStats();

        expect(games, hasLength(1));
        expect(games.single.score, 400);
        expect(games.single.durationSeconds, 94);

        expect(stats.gamesPlayed, 1);
        expect(stats.bestScore, 400);
        expect(stats.accuracyPercentage, 100);
        expect(stats.hasPerfectGame, isTrue);
      } finally {
        await reopenedDatabase.close();
      }
    });
  });
}
