import 'package:drift/drift.dart';

import 'package:pokedex_flutter/core/database/app_database.dart';
import 'package:pokedex_flutter/features/trivia/domain/trivia_engine.dart';

/// Estadísticas acumuladas de todas las partidas finalizadas.
class TriviaHistoryStats {
  final int gamesPlayed;
  final int bestScore;
  final int totalScore;
  final int totalCorrectAnswers;
  final int totalQuestions;
  final bool hasPerfectGame;

  const TriviaHistoryStats({
    required this.gamesPlayed,
    required this.bestScore,
    required this.totalScore,
    required this.totalCorrectAnswers,
    required this.totalQuestions,
    this.hasPerfectGame = false,
  });

  double get averageScore {
    if (gamesPlayed == 0) return 0;

    return totalScore / gamesPlayed;
  }

  double get accuracy {
    if (totalQuestions == 0) return 0;

    return totalCorrectAnswers / totalQuestions;
  }

  int get accuracyPercentage {
    return (accuracy * 100).round();
  }

  bool get hasGames => gamesPlayed > 0;

  static const empty = TriviaHistoryStats(
    gamesPlayed: 0,
    bestScore: 0,
    totalScore: 0,
    totalCorrectAnswers: 0,
    totalQuestions: 0,
  );
}

/// Almacenamiento offline-first del historial de Trivia.
///
/// Utiliza la misma instancia de SQLite que el resto
/// de la Pokédex. No requiere servicios remotos.
class TriviaHistoryRepository {
  final AppDatabase _database;

  const TriviaHistoryRepository(this._database);

  // --------------------------------------------------
  // GUARDAR UNA PARTIDA
  // --------------------------------------------------

  Future<int> saveResult({
    required TriviaGameResult result,
    DateTime? playedAt,
    int? durationSeconds,
  }) async {
    if (result.totalQuestions <= 0) {
      throw ArgumentError.value(
        result.totalQuestions,
        'totalQuestions',
        'Una partida finalizada debe tener preguntas.',
      );
    }

    if (result.correctAnswers < 0 ||
        result.correctAnswers > result.totalQuestions) {
      throw ArgumentError.value(
        result.correctAnswers,
        'correctAnswers',
        'La cantidad de aciertos no es válida.',
      );
    }

    if (result.score < 0) {
      throw ArgumentError.value(
        result.score,
        'score',
        'La puntuación no puede ser negativa.',
      );
    }

    if (durationSeconds != null && durationSeconds < 0) {
      throw ArgumentError.value(
        durationSeconds,
        'durationSeconds',
        'La duración no puede ser negativa.',
      );
    }

    final companion = TriviaGamesCompanion.insert(
      playedAt: playedAt ?? DateTime.now(),
      score: result.score,
      correctAnswers: result.correctAnswers,
      totalQuestions: result.totalQuestions,
      durationSeconds: Value(durationSeconds),
    );

    return _database.into(_database.triviaGames).insert(companion);
  }

  // --------------------------------------------------
  // HISTORIAL CRONOLÓGICO
  // --------------------------------------------------

  Future<List<TriviaGameRow>> getRecentGames({int limit = 20}) async {
    if (limit <= 0) return [];

    final query = _database.select(_database.triviaGames)
      ..orderBy([
        (table) => OrderingTerm.desc(table.playedAt),
        (table) => OrderingTerm.desc(table.id),
      ])
      ..limit(limit);

    return query.get();
  }

  Stream<List<TriviaGameRow>> watchRecentGames({int limit = 20}) {
    if (limit <= 0) {
      return Stream.value(const <TriviaGameRow>[]);
    }

    final query = _database.select(_database.triviaGames)
      ..orderBy([
        (table) => OrderingTerm.desc(table.playedAt),
        (table) => OrderingTerm.desc(table.id),
      ])
      ..limit(limit);

    return query.watch();
  }

  // --------------------------------------------------
  // RANKING LOCAL
  // --------------------------------------------------

  Future<List<TriviaGameRow>> getBestGames({int limit = 10}) async {
    if (limit <= 0) return [];

    final query = _database.select(_database.triviaGames)
      ..orderBy([
        (table) => OrderingTerm.desc(table.score),
        (table) => OrderingTerm.desc(table.correctAnswers),
        (table) => OrderingTerm.asc(table.durationSeconds),
        (table) => OrderingTerm.desc(table.playedAt),
        (table) => OrderingTerm.desc(table.id),
      ])
      ..limit(limit);

    return query.get();
  }

  Stream<List<TriviaGameRow>> watchBestGames({int limit = 10}) {
    if (limit <= 0) {
      return Stream.value(const <TriviaGameRow>[]);
    }

    final query = _database.select(_database.triviaGames)
      ..orderBy([
        (table) => OrderingTerm.desc(table.score),
        (table) => OrderingTerm.desc(table.correctAnswers),
        (table) => OrderingTerm.asc(table.durationSeconds),
        (table) => OrderingTerm.desc(table.playedAt),
        (table) => OrderingTerm.desc(table.id),
      ])
      ..limit(limit);

    return query.watch();
  }

  // --------------------------------------------------
  // ESTADÍSTICAS GENERALES
  // --------------------------------------------------

  Future<TriviaHistoryStats> getStats() async {
    final games = await _database.select(_database.triviaGames).get();

    return _calculateStats(games);
  }

  Stream<TriviaHistoryStats> watchStats() {
    return _database.select(_database.triviaGames).watch().map(_calculateStats);
  }

  TriviaHistoryStats _calculateStats(List<TriviaGameRow> games) {
    if (games.isEmpty) {
      return TriviaHistoryStats.empty;
    }

    var bestScore = 0;
    var totalScore = 0;
    var totalCorrectAnswers = 0;
    var totalQuestions = 0;
    var hasPerfectGame = false;

    for (final game in games) {
      if (game.score > bestScore) {
        bestScore = game.score;
      }

      totalScore += game.score;
      totalCorrectAnswers += game.correctAnswers;
      totalQuestions += game.totalQuestions;
      hasPerfectGame |= game.correctAnswers == game.totalQuestions;
    }

    return TriviaHistoryStats(
      gamesPlayed: games.length,
      bestScore: bestScore,
      totalScore: totalScore,
      totalCorrectAnswers: totalCorrectAnswers,
      totalQuestions: totalQuestions,
      hasPerfectGame: hasPerfectGame,
    );
  }
}
