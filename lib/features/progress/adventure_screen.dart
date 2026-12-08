import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/mascot.dart';
import '../../shared/soft_card.dart';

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
          SoftCard(
            padding: const EdgeInsets.all(18),
            backgroundColor: const Color(0xFFE5F7F3),
            accentColor: const Color(0xFF52BDAA),
            child: Stack(
              children: [
                const Positioned(right: -10, top: -18, child: _MapBubble(size: 88, color: Color(0x66FFFFFF))),
                const Positioned(right: 56, bottom: -30, child: _MapBubble(size: 54, color: Color(0x55FFD98A))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Путешествие начинается!',
                              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Color(0xFF24445B))),
                        ),
                        const MladshiyMascot(size: 88, mood: MascotMood.happy, animate: false),
                      ],
                    ),
                    const Text('Выполняй маленькие задания каждый день и открывай новые остановки.',
                        style: TextStyle(color: Color(0xFF456579), height: 1.35)),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(value: done / quests.length, minHeight: 13,
                          backgroundColor: Colors.white, color: const Color(0xFF55B98B)),
                    ),
                    const SizedBox(height: 8),
                    Text('Сегодня выполнено: $done из ${quests.length}',
                        style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF24445B))),
                  ],
                ),
              ],
            ),
          ),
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
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: SoftCard(padding: const EdgeInsets.all(14), accentColor: complete ? const Color(0xFF55B98B) : const Color(0xFF8DAFD4), child: Row(children: [
      Text(quest.icon, style: const TextStyle(fontSize: 32)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(quest.title, style: const TextStyle(fontWeight: FontWeight.w800)), Text(quest.hint, style: Theme.of(context).textTheme.bodySmall), const SizedBox(height: 7), LinearProgressIndicator(value: (quest.progress / quest.goal).clamp(0, 1), minHeight: 7)])), const SizedBox(width: 10), Icon(complete ? Icons.check_circle : Icons.radio_button_unchecked, color: complete ? Colors.green : Colors.blueGrey),
    ])));
  }
}

class _TrailStop extends StatelessWidget {
  const _TrailStop({required this.icon, required this.title, required this.subtitle, required this.unlocked});
  final String icon, title, subtitle;
  final bool unlocked;
  @override
  Widget build(BuildContext context) => Opacity(opacity: unlocked ? 1 : .62, child: Padding(padding: const EdgeInsets.only(bottom: 10), child: SoftCard(accentColor: unlocked ? const Color(0xFF69BDA5) : const Color(0xFFB7C4D4), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: ListTile(contentPadding: EdgeInsets.zero, leading: CircleAvatar(radius: 27, backgroundColor: unlocked ? const Color(0xFFDDF5E4) : const Color(0xFFE7EAF0), child: Text(unlocked ? icon : '🔒', style: const TextStyle(fontSize: 25))), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)), subtitle: Text(subtitle), trailing: Icon(unlocked ? Icons.check_circle : Icons.lock_outline, color: unlocked ? Colors.green : Colors.blueGrey)))));
}


class _MapBubble extends StatelessWidget {
  const _MapBubble({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: const [
            BoxShadow(color: Color(0x22FFFFFF), blurRadius: 16, spreadRadius: 4),
          ],
        ),
      );
}
