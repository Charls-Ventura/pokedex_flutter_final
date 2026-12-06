import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pokedex_flutter/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_flutter/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_flutter/features/trivia/domain/trivia_engine.dart';
import 'package:pokedex_flutter/features/trivia/data/repositories/trivia_history_repository.dart';
import 'package:pokedex_flutter/core/database/app_database.dart';

enum _TriviaScreen { home, playing, results }

class TriviaPage extends StatefulWidget {
  final PokemonRepository pokemonRepository;
  final TriviaHistoryRepository? historyRepository;

  const TriviaPage({
    super.key,
    required this.pokemonRepository,
    this.historyRepository,
  });

  @override
  State<TriviaPage> createState() => _TriviaPageState();
}

class _TriviaPageState extends State<TriviaPage> {
  static const _background = Color(0xFF090B10);
  static const _surface = Color(0xFF181B24);
  static const _border = Color(0xFF343946);
  static const _red = Color(0xFFE53935);
  static const _muted = Color(0xFFADB6C7);
  static const _green = Color(0xFF43C979);
  static const _gold = Color(0xFFF2C94C);

  static const int _secondsPerQuestion = 15;

  late final TriviaEngine _engine;
  late final Stream<List<Pokemon>> _catalogStream;

  _TriviaScreen _screen = _TriviaScreen.home;

  List<TriviaQuestion> _questions = [];
  final List<int?> _answers = [];

  int _questionIndex = 0;
  int _secondsRemaining = _secondsPerQuestion;

  bool _answered = false;
  int? _selectedAnswer;

  Timer? _questionTimer;
  Timer? _feedbackTimer;

  TriviaGameResult? _result;

  final Stopwatch _gameClock = Stopwatch();

  bool _savingResult = false;
  bool _resultSaved = false;
  bool _saveFailed = false;

  Stream<TriviaHistoryStats>? _statsStream;
  Stream<List<TriviaGameRow>>? _rankingStream;

  TriviaQuestion get _currentQuestion => _questions[_questionIndex];

  int get _correctAnswers {
    var correct = 0;

    for (var index = 0; index < _answers.length; index++) {
      final answer = _answers[index];

      if (answer != null && _questions[index].isCorrect(answer)) {
        correct++;
      }
    }

    return correct;
  }

  int get _score => _correctAnswers * TriviaEngine.pointsPerCorrectAnswer;

  int get _maximumScore =>
      _questions.length * TriviaEngine.pointsPerCorrectAnswer;

  @override
  void initState() {
    super.initState();

    _engine = TriviaEngine();

    _statsStream = widget.historyRepository?.watchStats();

    _rankingStream = widget.historyRepository?.watchBestGames(limit: 5);

    _catalogStream = widget.pokemonRepository.watchCatalog(
      limit: 10000,
      offset: 0,
    );
  }

  @override
  void dispose() {
    _cancelTimers();
    _gameClock.stop();
    super.dispose();
  }

  void _cancelTimers() {
    _questionTimer?.cancel();
    _feedbackTimer?.cancel();

    _questionTimer = null;
    _feedbackTimer = null;
  }

  // ==================================================
  // CONTROL DE LA PARTIDA
  // ==================================================

  void _startGame(List<Pokemon> catalog) {
    if (!_engine.canPlay(catalog)) return;

    final questions = _engine.generateQuestions(catalog);

    _cancelTimers();

    _gameClock
      ..reset()
      ..start();

    setState(() {
      _questions = questions;
      _answers.clear();

      _questionIndex = 0;
      _secondsRemaining = _secondsPerQuestion;

      _answered = false;
      _selectedAnswer = null;

      _result = null;

      _savingResult = false;
      _resultSaved = false;
      _saveFailed = false;

      _screen = _TriviaScreen.playing;
    });

    _startQuestionTimer();
  }

  void _startQuestionTimer() {
    _questionTimer?.cancel();

    _questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _screen != _TriviaScreen.playing || _answered) {
        timer.cancel();
        return;
      }

      if (_secondsRemaining <= 1) {
        timer.cancel();
        _submitAnswer(null);
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  void _submitAnswer(int? answerIndex) {
    if (_screen != _TriviaScreen.playing || _answered) {
      return;
    }

    _questionTimer?.cancel();

    setState(() {
      _answered = true;
      _selectedAnswer = answerIndex;

      if (answerIndex == null) {
        _secondsRemaining = 0;
      }

      _answers.add(answerIndex);
    });

    _feedbackTimer?.cancel();

    _feedbackTimer = Timer(
      const Duration(milliseconds: 1100),
      _advanceQuestion,
    );
  }

  void _advanceQuestion() {
    if (!mounted || _screen != _TriviaScreen.playing) {
      return;
    }

    if (_questionIndex + 1 >= _questions.length) {
      final result = _engine.calculateResult(
        questions: _questions,
        answers: _answers,
      );

      _cancelTimers();
      _gameClock.stop();

      final elapsedSeconds = _gameClock.elapsed.inSeconds;

      setState(() {
        _result = result;

        _savingResult = widget.historyRepository != null;
        _resultSaved = false;
        _saveFailed = false;

        _screen = _TriviaScreen.results;
      });

      if (widget.historyRepository != null) {
        unawaited(_saveCompletedGame(result, elapsedSeconds));
      }

      return;
    }

    setState(() {
      _questionIndex++;
      _secondsRemaining = _secondsPerQuestion;

      _selectedAnswer = null;
      _answered = false;
    });

    _startQuestionTimer();
  }

  // ==================================================
  // GUARDADO AUTOMÁTICO EN SQLITE
  // ==================================================

  Future<void> _saveCompletedGame(
    TriviaGameResult result,
    int elapsedSeconds,
  ) async {
    try {
      await widget.historyRepository!.saveResult(
        result: result,
        durationSeconds: elapsedSeconds,
      );

      if (!mounted || !identical(_result, result)) {
        return;
      }

      setState(() {
        _savingResult = false;
        _resultSaved = true;
      });
    } catch (error) {
      debugPrint('[TRIVIA] Error guardando partida: $error');

      if (!mounted || !identical(_result, result)) {
        return;
      }

      setState(() {
        _savingResult = false;
        _saveFailed = true;
      });
    }
  }

  void _goHome() {
    _cancelTimers();
    _gameClock.stop();

    setState(() {
      _screen = _TriviaScreen.home;

      _questions = [];
      _answers.clear();

      _questionIndex = 0;
      _secondsRemaining = _secondsPerQuestion;

      _selectedAnswer = null;
      _answered = false;

      _result = null;

      _savingResult = false;
      _resultSaved = false;
      _saveFailed = false;
    });
  }

  // ==================================================
  // COMPONENTES COMPARTIDOS
  // ==================================================

  Widget _panel({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  Widget _statBox(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 12),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: _border),
        ),
        child: Column(
          children: [
            Icon(icon, color: _red, size: 19),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  String _formatName(String value) {
    return value
        .split('-')
        .map(
          (part) => part.isEmpty
              ? ''
              : '${part[0].toUpperCase()}${part.substring(1)}',
        )
        .join(' ');
  }

  // ==================================================
  // PANTALLA INICIAL
  // ==================================================

  Widget _buildHome() {
    return StreamBuilder<List<Pokemon>>(
      stream: _catalogStream,
      builder: (context, snapshot) {
        final catalog = snapshot.data ?? <Pokemon>[];

        final eligible = _engine.eligiblePokemon(catalog);

        final canPlay = eligible.length >= TriviaEngine.minimumPokemon;

        final numberOfQuestions =
            eligible.length < TriviaEngine.defaultQuestionCount
            ? eligible.length
            : TriviaEngine.defaultQuestionCount;

        return ListView(
          padding: const EdgeInsets.fromLTRB(17, 18, 17, 26),
          children: [
            const Text(
              'TRIVIA POKÉMON',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Demuestra cuánto conoces a las '
              'criaturas de tu Pokédex.',
              style: TextStyle(color: _muted, fontSize: 12),
            ),

            const SizedBox(height: 18),

            _panel(
              child: Column(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _red.withValues(alpha: 0.12),
                      border: Border.all(color: _red, width: 2),
                    ),
                    child: const Icon(
                      Icons.help_outline_rounded,
                      color: _red,
                      size: 56,
                    ),
                  ),

                  const SizedBox(height: 17),

                  const Text(
                    '¿QUIÉN ES ESTE POKÉMON?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Identifica al Pokémon por su silueta '
                    'antes de que se acabe el tiempo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, fontSize: 12, height: 1.5),
                  ),

                  const SizedBox(height: 19),

                  Row(
                    children: [
                      _statBox(
                        'Preguntas',
                        '$numberOfQuestions',
                        Icons.quiz_outlined,
                      ),
                      const SizedBox(width: 8),
                      _statBox('Segundos', '15', Icons.timer_outlined),
                      const SizedBox(width: 8),
                      _statBox('Puntos/acierto', '100', Icons.stars_outlined),
                    ],
                  ),

                  const SizedBox(height: 17),

                  if (snapshot.hasError)
                    const Text(
                      'No se pudo consultar el catálogo local.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.orangeAccent),
                    )
                  else if (!snapshot.hasData)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(),
                    )
                  else if (!canPlay)
                    Text(
                      'Necesitas al menos cuatro Pokémon '
                      'descargados con imagen. '
                      'Disponibles: ${eligible.length}.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _muted, height: 1.5),
                    ),

                  const SizedBox(height: 11),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('trivia-start'),
                      onPressed: canPlay ? () => _startGame(catalog) : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: _red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text(
                        'COMENZAR PARTIDA',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (widget.historyRepository != null) ...[
              const SizedBox(height: 13),
              _buildHistoryPanel(),
            ],

            const SizedBox(height: 13),

            const Text(
              'Se utilizan Pokémon guardados localmente. '
              'Las siluetas estarán disponibles sin conexión '
              'cuando sus imágenes estén en caché.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 11, height: 1.5),
            ),
          ],
        );
      },
    );
  }

  // ==================================================
  // FECHAS DEL HISTORIAL
  // ==================================================

  String _formatGameDate(DateTime value) {
    final local = value.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day/$month/${local.year}  $hour:$minute';
  }

  // ==================================================
  // PANEL DE RÉCORD, ESTADÍSTICAS Y RANKING
  // ==================================================

  Widget _buildHistoryPanel() {
    return StreamBuilder<TriviaHistoryStats>(
      stream: _statsStream,
      builder: (context, snapshot) {
        final stats = snapshot.data ?? TriviaHistoryStats.empty;

        return _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TU PROGRESO',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  _statBox('Récord', '${stats.bestScore}', Icons.stars_rounded),
                  const SizedBox(width: 8),
                  _statBox(
                    'Partidas',
                    '${stats.gamesPlayed}',
                    Icons.sports_esports,
                  ),
                  const SizedBox(width: 8),
                  _statBox(
                    'Precisión',
                    '${stats.accuracyPercentage}%',
                    Icons.track_changes,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              const Text(
                'MEJORES PARTIDAS',
                style: TextStyle(color: _muted, fontWeight: FontWeight.w800),
              ),

              const SizedBox(height: 8),

              StreamBuilder<List<TriviaGameRow>>(
                stream: _rankingStream,
                builder: (context, rankingSnapshot) {
                  if (rankingSnapshot.hasError || snapshot.hasError) {
                    return const Text(
                      'No fue posible consultar el historial local.',
                      style: TextStyle(color: Colors.orangeAccent),
                    );
                  }

                  final games = rankingSnapshot.data ?? <TriviaGameRow>[];

                  if (games.isEmpty) {
                    return const Text(
                      'Termina una partida para aparecer '
                      'en el ranking.',
                      style: TextStyle(color: _muted, fontSize: 12),
                    );
                  }

                  return Column(
                    children: [
                      for (var index = 0; index < games.length; index++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 28,
                                child: Text(
                                  '#${index + 1}',
                                  style: const TextStyle(
                                    color: _gold,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${games[index].correctAnswers}/'
                                      '${games[index].totalQuestions} '
                                      'aciertos',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),

                                    Text(
                                      _formatGameDate(games[index].playedAt),
                                      style: const TextStyle(
                                        color: _muted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Text(
                                '${games[index].score} pts',
                                style: const TextStyle(
                                  color: _gold,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ==================================================
  // ENCABEZADO COMPACTO DE LA PARTIDA
  // ==================================================

  Widget _buildCompactHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildHeaderMetric(
              label: 'PREGUNTA',
              value: '${_questionIndex + 1}/${_questions.length}',
              alignment: CrossAxisAlignment.start,
              color: Colors.white,
            ),
          ),

          Container(width: 1, height: 37, color: _border),

          Expanded(
            child: _buildHeaderMetric(
              label: 'TIEMPO',
              value: '${_secondsRemaining}s',
              alignment: CrossAxisAlignment.center,
              color: _secondsRemaining <= 5 ? _red : Colors.white,
              valueKey: const ValueKey('trivia-timer'),
            ),
          ),

          Container(width: 1, height: 37, color: _border),

          Expanded(
            child: _buildHeaderMetric(
              label: 'PUNTUACIÓN',
              value: '$_score/$_maximumScore',
              alignment: CrossAxisAlignment.end,
              color: _gold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderMetric({
    required String label,
    required String value,
    required CrossAxisAlignment alignment,
    required Color color,
    Key? valueKey,
  }) {
    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          style: const TextStyle(
            color: _muted,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),

        const SizedBox(height: 5),

        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            key: valueKey,
            maxLines: 1,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  // ==================================================
  // SILUETA
  // ==================================================

  Widget _buildPokemonImage(TriviaQuestion question) {
    return Container(
      width: double.infinity,
      height: 188,
      decoration: BoxDecoration(
        gradient: const RadialGradient(
          colors: [Color(0xFF343B4A), _background],
          radius: 0.9,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.catching_pokemon,
            size: 170,
            color: Colors.white.withValues(alpha: 0.045),
          ),

          Padding(
            padding: const EdgeInsets.all(13),
            child: CachedNetworkImage(
              key: ValueKey('trivia-image-${question.pokemonId}'),
              imageUrl: question.imageUrl,
              fit: BoxFit.contain,
              imageBuilder: (context, imageProvider) {
                final image = Image(image: imageProvider, fit: BoxFit.contain);

                if (_answered) return image;

                return ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF05070B),
                    BlendMode.srcIn,
                  ),
                  child: image,
                );
              },
              placeholder: (context, url) => const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              errorWidget: (context, url, error) => const Center(
                child: Icon(Icons.catching_pokemon, color: _muted, size: 65),
              ),
            ),
          ),

          const Positioned(
            top: 10,
            left: 12,
            child: Text(
              'IDENTIFICA LA SILUETA',
              style: TextStyle(
                color: _muted,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // RESPUESTAS EN CUADRÍCULA 2×2
  // ==================================================

  Widget _buildAnswerButton(TriviaQuestion question, int index) {
    final correct = index == question.correctAnswerIndex;
    final chosen = index == _selectedAnswer;

    var background = _surface;
    var outline = _border;
    var foreground = Colors.white;

    if (_answered) {
      if (correct) {
        background = _green.withValues(alpha: 0.20);
        outline = _green;
        foreground = _green;
      } else if (chosen) {
        background = _red.withValues(alpha: 0.20);
        outline = _red;
        foreground = const Color(0xFFFF8484);
      }
    }

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('trivia-answer-$index'),
        onTap: _answered ? null : () => _submitAnswer(index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: outline),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: outline),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  String.fromCharCode(65 + index),
                  style: TextStyle(
                    color: foreground,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),

              const SizedBox(width: 7),

              Expanded(
                child: Text(
                  _formatName(question.options[index]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),

              if (_answered && correct)
                const Icon(Icons.check_circle, color: _green, size: 17)
              else if (_answered && chosen)
                const Icon(Icons.cancel, color: _red, size: 17),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerGrid(TriviaQuestion question) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildAnswerButton(question, 0)),
            const SizedBox(width: 9),
            Expanded(child: _buildAnswerButton(question, 1)),
          ],
        ),

        const SizedBox(height: 9),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildAnswerButton(question, 2)),
            const SizedBox(width: 9),
            Expanded(child: _buildAnswerButton(question, 3)),
          ],
        ),
      ],
    );
  }

  // ==================================================
  // PANTALLA DE JUEGO
  // ==================================================

  Widget _buildGame() {
    final question = _currentQuestion;

    final isCorrect =
        _selectedAnswer != null && question.isCorrect(_selectedAnswer!);

    final feedback = !_answered
        ? '¿Quién es este Pokémon?'
        : _selectedAnswer == null
        ? '¡Se acabó el tiempo!'
        : isCorrect
        ? '¡Respuesta correcta!'
        : 'Respuesta incorrecta';

    return ListView(
      key: const ValueKey('trivia-game'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      children: [
        _buildCompactHeader(),

        const SizedBox(height: 11),

        _buildPokemonImage(question),

        const SizedBox(height: 11),

        Text(
          feedback,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: !_answered
                ? Colors.white
                : isCorrect
                ? _green
                : _red,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),

        if (_answered) ...[
          const SizedBox(height: 3),
          Text(
            'Era ${_formatName(question.correctAnswer)}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
        ],

        const SizedBox(height: 11),

        _buildAnswerGrid(question),

        const SizedBox(height: 5),

        TextButton.icon(
          onPressed: _goHome,
          style: TextButton.styleFrom(
            foregroundColor: _muted,
            visualDensity: VisualDensity.compact,
          ),
          icon: const Icon(Icons.close_rounded, size: 17),
          label: const Text(
            'Salir de la partida',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }

  // ==================================================
  // PANTALLA DE RESULTADOS
  // ==================================================

  Widget _buildResults() {
    final result = _result!;
    final percentage = (result.accuracy * 100).round();

    final message = percentage == 100
        ? '¡Maestro Pokémon!'
        : percentage >= 70
        ? '¡Muy buen trabajo!'
        : percentage >= 40
        ? '¡Vas por buen camino!'
        : '¡Sigue entrenando!';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        _panel(
          child: Column(
            children: [
              Container(
                width: 95,
                height: 95,
                decoration: BoxDecoration(
                  color: _red.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: _red, width: 2),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  size: 51,
                  color: _gold,
                ),
              ),

              const SizedBox(height: 17),

              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 7),

              const Text(
                'PARTIDA FINALIZADA',
                style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 18),

              Text(
                '${result.score}',
                key: const ValueKey('trivia-final-score'),
                style: const TextStyle(
                  color: _red,
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const Text(
                'PUNTOS',
                style: TextStyle(color: _muted, fontWeight: FontWeight.w800),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  _statBox(
                    'Aciertos',
                    '${result.correctAnswers}',
                    Icons.check_circle_outline,
                  ),
                  const SizedBox(width: 8),
                  _statBox(
                    'Preguntas',
                    '${result.totalQuestions}',
                    Icons.quiz_outlined,
                  ),
                  const SizedBox(width: 8),
                  _statBox('Precisión', '$percentage%', Icons.track_changes),
                ],
              ),

              const SizedBox(height: 19),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('trivia-play-again'),
                  onPressed: _goHome,
                  style: FilledButton.styleFrom(
                    backgroundColor: _red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('JUGAR NUEVAMENTE'),
                ),
              ),

              const SizedBox(height: 10),

              if (widget.historyRepository != null)
                Text(
                  _savingResult
                      ? 'Guardando partida en este dispositivo...'
                      : _saveFailed
                      ? 'No se pudo guardar la partida. '
                            'El resultado sigue visible.'
                      : _resultSaved
                      ? 'Partida guardada. Consulta '
                            'tu récord y ranking al volver.'
                      : 'Historial local disponible.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _saveFailed ? Colors.orangeAccent : _muted,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================================================
  // PANTALLA PRINCIPAL DE TRIVIA
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _background,
      child: SafeArea(
        child: switch (_screen) {
          _TriviaScreen.home => _buildHome(),
          _TriviaScreen.playing => _buildGame(),
          _TriviaScreen.results => _buildResults(),
        },
      ),
    );
  }
}
