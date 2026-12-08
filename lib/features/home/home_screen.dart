import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../games/games_screen.dart';
import '../animals/animal_world_screen.dart';
import '../games/preschool_playground_screen.dart';
import '../learning/data/learning_content.dart';
import '../learning/learning_screen.dart';
import '../parents/parents_screen.dart';
import '../progress/adventure_screen.dart';
import '../progress/progress_screen.dart';
import '../../shared/mascot.dart';
import '../../shared/local_3d_model.dart';
import '../../shared/remote_3d_art.dart';
import '../../shared/soft_card.dart';
import '../../shared/sound_service.dart';
import '../../shared/app_language.dart';
import '../world/lumi_world_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.enable3D = false});

  final bool enable3D;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  AgeBand _ageBand = AgeBand.threeToFour;
  String _childName = 'Малыш';
  int _stars = 0;
  bool _hideGames = false;
  late final AnimationController _heroMotion;

  @override
  void initState() {
    super.initState();
    _heroMotion = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..repeat(reverse: true);
    _load();
  }

  @override
  void dispose() {
    _heroMotion.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _ageBand = AgeBandLabel.fromStorage(preferences.getString('age_band'));
        _childName = preferences.getString('child_name') ?? 'Малыш';
        _stars = preferences.getInt('stars') ?? 0;
        _hideGames = preferences.getBool('hide_games') ?? false;
      });
    } catch (_) {
      // Keep the home screen usable if local preferences are unavailable.
    }
  }

  String get _timeGreeting {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Доброе утро';
    if (hour < 18) return 'Добрый день';
    return 'Добрый вечер';
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
    await _load();
  }

  Future<void> _read(String text) => SoundService.speak(text);

  @override
  Widget build(BuildContext context) {
    final subjects = <_SubjectShortcut>[
      const _SubjectShortcut('Буквы и звуки', 'Слушаем и повторяем', Icons.record_voice_over_rounded, Color(0xFF55B8AD), 'Речь', 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/b81ead-headphone/dynamic/400/color.webp', 'assets/images/headphone.webp'),
      const _SubjectShortcut('Счёт вокруг нас', 'Учимся считать', Icons.calculate_rounded, Color(0xFF7E8DE0), 'Математика', 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/dd7474-calculator/dynamic/400/color.webp', 'assets/images/calculator.webp'),
      const _SubjectShortcut('Формы и цвета', 'Ищем и сравниваем', Icons.palette_rounded, Color(0xFFFFA66F), 'Внимание', 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/19312f-picture/dynamic/400/color.webp', 'assets/images/picture.webp'),
      const _SubjectShortcut('Умные задачки', 'Думаем и решаем', Icons.extension_rounded, Color(0xFF9A82D8), 'Логика', 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/a68576-puzzle/dynamic/400/color.webp', 'assets/images/puzzle.webp'),
      const _SubjectShortcut('Мир вокруг', 'Узнаём природу', Icons.eco_rounded, Color(0xFF69B987), 'Окружающий мир', 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/2c84d9-leaf/dynamic/400/color.webp', 'assets/images/leaf.webp'),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
          children: [
            Row(
              children: [
                const MladshiyMascot(size: 58, mood: MascotMood.happy),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${context.tr(_timeGreeting)}, $_childName!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      Text(context.tr(_ageBand.label), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFF627B8D), fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: context.tr('Настройки для родителей'),
                  onPressed: () => _open(const ParentsScreen()),
                  icon: const Icon(Icons.settings_rounded),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Clay3DCard(
              padding: const EdgeInsets.all(18),
              radius: 30,
              backgroundColor: const Color(0xFFE4F7F4),
              accentColor: const Color(0xFF51B9AC),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(right: 12, top: -34, child: _GlowBubble(size: 94, color: Color(0x55FFFFFF))),
                  const Positioned(right: 100, bottom: -34, child: _GlowBubble(size: 54, color: Color(0x44FFD58B))),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(context.tr('Привет, я Луми!'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: const Color(0xFF24445B), fontWeight: FontWeight.w900)),
                                const SizedBox(height: 7),
                                Text(context.tr('Давай играть, учиться и открывать удивительный мир!'), style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: const Color(0xFF456579), fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          AnimatedBuilder(
                            animation: _heroMotion,
                            builder: (context, child) => Transform.translate(
                              offset: Offset(0, -4 * Curves.easeInOut.transform(_heroMotion.value)),
                              child: child,
                            ),
                            child: SizedBox(
                              width: 116,
                              height: 116,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (widget.enable3D)
                                    Local3DModel(
                                      assetPath: 'assets/models/character-male-a.glb',
                                      enabled: widget.enable3D,
                                      rotationSpeed: 5,
                                      fallback: const MladshiyMascot(size: 96, mood: MascotMood.happy),
                                    )
                                  else
                                    const MladshiyMascot(size: 96, mood: MascotMood.happy),
                                  Lottie.asset('assets/animations/lumi_sparkles.json', repeat: true),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .78), borderRadius: BorderRadius.circular(18)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded, color: Color(0xFFE7AC2C), size: 25),
                                const SizedBox(width: 6),
                                Text('$_stars звёзд', style: const TextStyle(color: Color(0xFF38556A), fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                          const Spacer(),
                          ClayButton(
                            label: context.tr('Начать'),
                            icon: Icons.play_arrow_rounded,
                            onPressed: () => _open(LearningScreen(ageBand: _ageBand)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(context.tr('Выбери занятие'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 540 ? 3 : 2;
                final gap = 12.0;
                final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: subjects.map((subject) => SizedBox(
                    width: width,
                    child: _SubjectCard(
                      subject: subject,
                      onTap: () => _open(LearningScreen(ageBand: _ageBand, subject: subject.subject)),
                      onLongPress: () => _read('${subject.title}. ${subject.subtitle}. Нажми, чтобы начать занятие.'),
                    ),
                  )).toList(),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(context.tr('Мир Луми'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            _HomeAction(
              title: context.tr('Большой мир Луми'),
              subtitle: context.tr('Свободно исследуй остров, встречай друзей и открывай новые места'),
              icon: Icons.explore_rounded,
              color: const Color(0xFF5CA8C5),
              onTap: () => _open(LumiWorldScreen(ageBand: _ageBand, enable3D: widget.enable3D)),
              onLongPress: () => _read(context.tr('Большой мир Луми')),
            ),
            const SizedBox(height: 10),
            if (!_hideGames) ...[
            _HomeAction(
              title: context.tr('Игры Луми'),
              subtitle: context.tr('Пять весёлых мини-игр'),
              icon: Icons.sports_esports_rounded,
              color: const Color(0xFF8A83D8),
              onTap: () => _open(GamesScreen(ageBand: _ageBand.storageValue)),
              onLongPress: () => _read('Игры Луми. Пять весёлых мини-игр.'),
            ),
            const SizedBox(height: 10),
            _HomeAction(
              title: context.tr('Мастерская игр'),
              subtitle: context.tr('Ферма, слова, музыка, лаборатория и пазлы'),
              icon: Icons.toys_rounded,
              color: const Color(0xFFEE9B68),
              onTap: () => _open(const PreschoolPlaygroundScreen()),
              onLongPress: () => _read('Мастерская игр. Выбирай, что будем исследовать сегодня!'),
            ),
            ],
            const SizedBox(height: 10),
            _HomeAction(
              title: context.tr('Животные Луми'),
              subtitle: context.tr('Знакомимся с животными и их домами'),
              icon: Icons.pets_rounded,
              color: const Color(0xFF67B88D),
              onTap: () => _open(AnimalWorldScreen(
                ageBand: _ageBand,
                enable3D: widget.enable3D,
              )),
              onLongPress: () => _read('Животные Луми. Выбери животное и узнай о нём интересный факт.'),
            ),
            _HomeAction(
              title: 'Приключение Луми',
              subtitle: 'Квесты и новые места на карте',
              icon: Icons.map_rounded,
              color: const Color(0xFF54B89D),
              onTap: () => _open(AdventureScreen(enable3D: widget.enable3D)),
              onLongPress: () => _read('Приключение Луми. Выполняй квесты и открывай новые места.'),
            ),
            const SizedBox(height: 10),
            _HomeAction(
              title: 'Мои звёзды и достижения',
              subtitle: 'Собирай добрые награды',
              icon: Icons.emoji_events_rounded,
              color: const Color(0xFFE5A94A),
              onTap: () => _open(const ProgressScreen()),
              onLongPress: () => _read('Мои звёзды и достижения. Посмотрим, сколько наград ты собрал.'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectShortcut {
  const _SubjectShortcut(this.title, this.subtitle, this.icon, this.color, this.subject, this.imageUrl, this.imageAsset);
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String subject;
  final String imageUrl;
  final String imageAsset;
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({required this.subject, required this.onTap, required this.onLongPress});
  final _SubjectShortcut subject;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) => Clay3DCard(
        onTap: onTap,
        onLongPress: onLongPress,
        semanticLabel: '${subject.title}. ${subject.subtitle}',
        padding: const EdgeInsets.all(14),
        radius: 24,
        accentColor: subject.color,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Remote3DArt(
              url: subject.imageUrl,
              assetPath: subject.imageAsset,
              size: 82,
              fallbackIcon: subject.icon,
              accentColor: subject.color,
            ),
            const SizedBox(height: 12),
            Text(context.tr(subject.title), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF29465C), fontSize: 16, fontWeight: FontWeight.w900, height: 1.15)),
            const SizedBox(height: 4),
            Text(context.tr(subject.subtitle), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF6A8090), fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class _HomeAction extends StatelessWidget {
  const _HomeAction({required this.title, required this.subtitle, required this.icon, required this.color, required this.onTap, required this.onLongPress});
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) => Clay3DCard(
        onTap: onTap,
        onLongPress: onLongPress,
        semanticLabel: '$title. $subtitle',
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        radius: 22,
        accentColor: color,
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Color.lerp(color, Colors.white, .3)!, color]),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(icon, color: Colors.white, size: 27),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF6A8090), fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_rounded, color: color, size: 26),
          ],
        ),
      );
}

class _GlowBubble extends StatelessWidget {
  const _GlowBubble({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [BoxShadow(color: color.withValues(alpha: .35), blurRadius: 22, spreadRadius: 5)],
            ),
          ),
        ),
      );
}
