import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/parent_gate.dart';
import '../../shared/soft_card.dart';
import '../../shared/app_language.dart';
import '../learning/data/learning_content.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});
  @override
  Widget build(BuildContext context) => const ParentGate(child: _ProgressContent());
}

class _ProgressContent extends StatefulWidget {
  const _ProgressContent();
  @override
  State<_ProgressContent> createState() => _ProgressContentState();
}

class _ProgressContentState extends State<_ProgressContent> {
  int _stars = 0, _gameStars = 0, _gamesCompleted = 0;
  Map<String, int> _counts = {};
  Map<String, int> _gameWins = {};

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final counts = <String, int>{};
    for (final item in learningActivities) {
      if (p.getBool('done_${item.id}') ?? false) counts[item.subject] = (counts[item.subject] ?? 0) + 1;
    }
    if (!mounted) return;
    setState(() {
      _stars = p.getInt('stars') ?? 0;
      _counts = counts;
      _gameStars = (p.getInt('game_stars') ?? 0) + (p.getInt('playground_stars') ?? 0);
      _gamesCompleted = (p.getInt('games_completed') ?? 0) + (p.getInt('playground_completed') ?? 0);
      _gameWins = {
        'Сортировка': p.getInt('game_sorting_wins') ?? 0,
        'Найди пары': p.getInt('game_pairs_wins') ?? 0,
        'Счёт': p.getInt('game_counting_wins') ?? 0,
        'Фигуры': p.getInt('game_shapes_wins') ?? 0,
        'Узоры': p.getInt('game_patterns_wins') ?? 0,
      };
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('Мои достижения'))),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          SoftCard(accentColor: const Color(0xFFE6B84D), child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [const Text('⭐', style: TextStyle(fontSize: 48)), Text('$_stars звёзд', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)), const Text('Каждая новая задача — маленькая победа!')]))),
          const SizedBox(height: 18),
          Text(context.tr('Занятия по направлениям'), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ...['Речь', 'Математика', 'Внимание', 'Логика', 'Окружающий мир'].map((s) => ListTile(leading: const Icon(Icons.auto_awesome_rounded), title: Text(s), trailing: Text('${_counts[s] ?? 0} / 3'))),
          const SizedBox(height: 18),
          Text('Игровые победы', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          SoftCard(accentColor: const Color(0xFF8DAFD4), child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
            Row(children: [const Icon(Icons.stars_rounded, color: Color(0xFFE5A900), size: 32), const SizedBox(width: 10), Expanded(child: Text('$_gameStars игровых звёзд', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))]),
            const SizedBox(height: 6), Align(alignment: Alignment.centerLeft, child: Text('Завершено игр: $_gamesCompleted')),
            const Divider(height: 22),
            ..._gameWins.entries.map((e) => ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: const Icon(Icons.emoji_events_outlined), title: Text(e.key), trailing: Text('${e.value} побед'))),
          ]))),
          const SizedBox(height: 18),
          Text('Награды Луми', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _award('🌱', 'Первый шаг', _stars + _gameStars >= 1),
            _award('⭐', 'Пять звёзд', _stars + _gameStars >= 5),
            _award('🏆', 'Десять звёзд', _stars + _gameStars >= 10),
            _award('🎮', 'Первая игра', _gamesCompleted >= 1),
            _award('🎉', 'Пять игр', _gamesCompleted >= 5),
          ]),
        ]),
      );

  Widget _award(String emoji, String label, bool unlocked) => SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        radius: 18,
        accentColor: unlocked ? const Color(0xFFE6B84D) : const Color(0xFFB7C4D4),
        backgroundColor: unlocked ? const Color(0xFFFFF5D9) : const Color(0xFFF0F3F7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(unlocked ? emoji : '🔒', style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontWeight: FontWeight.w800, color: unlocked ? const Color(0xFF705300) : Colors.black54)),
          ],
        ),
      );
}
