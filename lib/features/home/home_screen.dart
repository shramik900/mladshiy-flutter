import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../learning/data/learning_content.dart';
import '../learning/learning_screen.dart';
import '../parents/parents_screen.dart';
import '../progress/progress_screen.dart';
import '../progress/adventure_screen.dart';
import '../games/games_screen.dart';
import '../../shared/soft_card.dart';
import '../../shared/mascot.dart';
import '../../shared/illustration_fallback.dart';
import '../../shared/sound_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AgeBand _ageBand = AgeBand.threeToFour;
  String _childName = 'Малыш';
  int _stars = 0;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _ageBand = AgeBandLabel.fromStorage(p.getString('age_band'));
      _childName = p.getString('child_name') ?? 'Малыш';
      _stars = p.getInt('stars') ?? 0;
    });
  }
  String get _timeGreeting {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Доброе утро';
    if (hour < 18) return 'Добрый день';
    return 'Добрый вечер';
  }
  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    await _load();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      Row(children: [const MladshiyMascot(size: 58), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$_timeGreeting, $_childName!', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), Text(_ageBand.label, style: Theme.of(context).textTheme.bodyMedium)])), IconButton(onPressed: () => _open(const ParentsScreen()), icon: const Icon(Icons.settings_rounded))]),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 16, 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFE2F7F5), Color(0xFFEAF0FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFFD4EAEF)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          LayoutBuilder(builder: (context, constraints) {
            const greeting = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Привет, я Луми!', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Color(0xFF24445B))),
              SizedBox(height: 6),
              Text('Давай узнавать новое вместе!', style: TextStyle(fontSize: 14, color: Color(0xFF456579))),
            ]);
            if (constraints.maxWidth < 360) {
              return const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                greeting,
                SizedBox(height: 8),
                Align(alignment: Alignment.centerRight, child: LottieIllustration(assetPath: 'assets/animations/lumi_wave.json', width: 82, height: 82, fallback: const MladshiyMascot(size: 82))),
              ]);
            }
            return const Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(child: greeting),
              LottieIllustration(assetPath: 'assets/animations/lumi_wave.json', width: 112, height: 112, fallback: MladshiyMascot(size: 112)),
            ]);
          }),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, constraints) {
            final stars = Row(mainAxisSize: MainAxisSize.min, children: [
              const Text('⭐', style: TextStyle(fontSize: 25)),
              const SizedBox(width: 8),
              Text('$_stars звёзд', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF24445B))),
            ]);
            final start = FilledButton.icon(
              onPressed: () => _open(LearningScreen(ageBand: _ageBand)),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Начать'),
            );
            if (constraints.maxWidth < 330) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [stars, const SizedBox(height: 10), start],
              );
            }
            return Row(children: [stars, const Spacer(), start]);
          }),
        ]),
      ),
      const SizedBox(height: 18), Text('Выбери занятие', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 10),
      ...const [('🗣️','Буквы и звуки','Речь'),('🔢','Счёт вокруг нас','Математика'),('🎨','Формы и цвета','Внимание'),('🧩','Умные задачки','Логика'),('🌿','Мир вокруг','Окружающий мир')].map((item) => Padding(padding: const EdgeInsets.only(bottom: 9), child: SoftCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13), child: Row(children: [Text(item.$1, style: const TextStyle(fontSize: 28)), const SizedBox(width: 14), Expanded(child: Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w600))), IconButton(onPressed: () => _open(LearningScreen(ageBand: _ageBand, subject: item.$3)), icon: const Icon(Icons.arrow_forward_rounded))])))),
      const SizedBox(height: 8), OutlinedButton.icon(onPressed: () => _open(GamesScreen(ageBand: _ageBand.storageValue)), icon: const Icon(Icons.sports_esports_rounded), label: const Text('Игры Луми')), const SizedBox(height: 8), OutlinedButton.icon(onPressed: () => _open(const AdventureScreen()), icon: const Icon(Icons.map_rounded), label: const Text('Приключение Луми')), const SizedBox(height: 8), OutlinedButton.icon(onPressed: () => _open(const ProgressScreen()), icon: const Icon(Icons.emoji_events_outlined), label: const Text('Мои звёзды и достижения')),
    ])),
  );
}
