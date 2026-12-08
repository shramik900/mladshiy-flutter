import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _dayStamp([DateTime? value]) {
  final d = value ?? DateTime.now();
  return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Daily goals and the Lumi adventure trail. All progress stays on this device.
class AdventureScreen extends StatefulWidget {
  const AdventureScreen({super.key});
  @override
  State<AdventureScreen> createState() => _AdventureScreenState();
}

class _AdventureScreenState extends State<AdventureScreen> {
  int _lessons = 0, _games = 0, _stars = 0, _dailyStars = 0;
  bool _loaded = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final day = _dayStamp();
    if (!mounted) return;
    setState(() {
      _lessons = p.getInt('daily_${day}_lessons') ?? 0;
      _games = p.getInt('daily_${day}_games') ?? 0;
      _stars = p.getInt('stars') ?? 0;
      _dailyStars = p.getInt('daily_${day}_stars') ?? 0;
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final quests = [
      _Quest('📚', 'Позанимайся один раз', _lessons, 1, 'Реши любое учебное задание'),
      _Quest('🎮', 'Сыграй в одну игру', _games, 1, 'Выбери любую игру Луми'),
      _Quest('⭐', 'Заработай две звёздочки', _dailyStars, 2, 'Звёзды можно получить за занятия и игры'),
    ];
    final done = quests.where((q) => q.progress >= q.goal).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Приключение Луми')),
      body: !_loaded ? const Center(child: CircularProgressIndicator()) : ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE2F7F5), Color(0xFFFFF1D8)]), borderRadius: BorderRadius.circular(26)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('🗺️ Путешествие начинается!', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6), const Text('Выполняй маленькие задания каждый день и открывай новые остановки.'),
            const SizedBox(height: 14), ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: done / quests.length, minHeight: 12, backgroundColor: Colors.white, color: const Color(0xFF55B98B))),
            const SizedBox(height: 7), Text('Сегодня выполнено: $done из ${quests.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ])),
          const SizedBox(height: 22),
          Text('Задания на сегодня', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ...quests.map((q) => _QuestCard(quest: q)),
          const SizedBox(height: 22),
          Text('Тропа приключений', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          _TrailStop(icon: '🏡', title: 'Домик Луми', subtitle: 'Старт путешествия', unlocked: true),
          _TrailStop(icon: '🌳', title: 'Лес загадок', subtitle: 'Открывается после 5 звёзд', unlocked: _stars >= 5),
          _TrailStop(icon: '🏰', title: 'Замок знаний', subtitle: 'Открывается после 10 звёзд', unlocked: _stars >= 10),
          _TrailStop(icon: '🌈', title: 'Радужная долина', subtitle: 'Открывается после 20 звёзд', unlocked: _stars >= 20),
          const SizedBox(height: 10),
          const Text('Задания обновляются каждый день. Общий прогресс и звёзды сохраняются на устройстве.', style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class _Quest {
  const _Quest(this.icon, this.title, this.progress, this.goal, this.hint);
  final String icon, title, hint;
  final int progress, goal;
}

class _QuestCard extends StatelessWidget {
  const _QuestCard({required this.quest});
  final _Quest quest;
  @override
  Widget build(BuildContext context) {
    final complete = quest.progress >= quest.goal;
    return Card(margin: const EdgeInsets.only(bottom: 9), child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
      Text(quest.icon, style: const TextStyle(fontSize: 32)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(quest.title, style: const TextStyle(fontWeight: FontWeight.w800)), Text(quest.hint, style: Theme.of(context).textTheme.bodySmall), const SizedBox(height: 7), LinearProgressIndicator(value: (quest.progress / quest.goal).clamp(0, 1), minHeight: 7)])), const SizedBox(width: 10), Icon(complete ? Icons.check_circle : Icons.radio_button_unchecked, color: complete ? Colors.green : Colors.blueGrey),
    ])));
  }
}

class _TrailStop extends StatelessWidget {
  const _TrailStop({required this.icon, required this.title, required this.subtitle, required this.unlocked});
  final String icon, title, subtitle;
  final bool unlocked;
  @override
  Widget build(BuildContext context) => Opacity(opacity: unlocked ? 1 : .48, child: Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(leading: CircleAvatar(radius: 25, backgroundColor: unlocked ? const Color(0xFFDDF5E4) : const Color(0xFFE7EAF0), child: Text(unlocked ? icon : '🔒', style: const TextStyle(fontSize: 25))), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Text(subtitle), trailing: Icon(unlocked ? Icons.check_circle : Icons.lock_outline, color: unlocked ? Colors.green : Colors.blueGrey))));
}
