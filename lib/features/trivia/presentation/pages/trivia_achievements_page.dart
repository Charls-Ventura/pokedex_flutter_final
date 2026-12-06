import 'package:material_ui/material_ui.dart';

import '../../data/repositories/trivia_history_repository.dart';
import 'trivia_page.dart';

class TriviaAchievementsPage extends StatefulWidget {
  final TriviaHistoryRepository? repository;
  final TriviaLanguage language;

  const TriviaAchievementsPage({
    super.key,
    required this.repository,
    required this.language,
  });

  @override
  State<TriviaAchievementsPage> createState() => _TriviaAchievementsPageState();
}

class _TriviaAchievementsPageState extends State<TriviaAchievementsPage> {
  Stream<TriviaHistoryStats>? _stats;

  @override
  void initState() {
    super.initState();
    _stats = widget.repository?.watchStats();
  }

  @override
  void didUpdateWidget(covariant TriviaAchievementsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _stats = widget.repository?.watchStats();
    }
  }

  String _t(String spanish, String english) =>
      widget.language.translate(spanish, english);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<TriviaHistoryStats>(
      stream: _stats,
      builder: (context, snapshot) {
        final stats = snapshot.data ?? TriviaHistoryStats.empty;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              _t('Logros de la trivia', 'Trivia achievements'),
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 12),
            if (snapshot.hasError || _stats == null)
              Text(
                _t(
                  'Historial local no disponible.',
                  'Local history unavailable.',
                ),
                style: const TextStyle(color: Colors.white),
              )
            else if (!snapshot.hasData)
              const Center(child: CircularProgressIndicator())
            else ...[
              _badge(
                icon: Icons.flag_outlined,
                title: _t('Primer paso', 'First step'),
                requirement: _t('Completa una partida.', 'Finish one game.'),
                unlocked: stats.gamesPlayed >= 1,
              ),
              _badge(
                icon: Icons.stars_outlined,
                title: _t('Entrenador constante', 'Dedicated trainer'),
                requirement: _t(
                  'Completa cinco partidas.',
                  'Finish five games.',
                ),
                unlocked: stats.gamesPlayed >= 5,
              ),
              _badge(
                icon: Icons.emoji_events_outlined,
                title: _t('Partida perfecta', 'Perfect game'),
                requirement: _t(
                  'Acierta todas las preguntas de una partida.',
                  'Answer every question correctly in one game.',
                ),
                unlocked: stats.hasPerfectGame,
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _badge({
    required IconData icon,
    required String title,
    required String requirement,
    required bool unlocked,
  }) {
    final status = unlocked
        ? _t('Desbloqueado', 'Unlocked')
        : _t('Bloqueado', 'Locked');
    return Card(
      color: const Color(0xFF181B24),
      child: ListTile(
        leading: Icon(
          unlocked ? icon : Icons.lock_outline,
          color: unlocked ? const Color(0xFFF2C94C) : Colors.white70,
        ),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: Text(
          '$requirement\n$status',
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}
