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
      backgroundColor: const Color(0xFFF0F7FA),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEAF7FF), Color(0xFFF6F8F3), Color(0xFFFFF8EE)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 34),
            children: [
              Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: const Color(0xFF6EAFC0).withValues(alpha: .2), blurRadius: 16, offset: const Offset(0, 5))],
                    ),
                    child: const MladshiyMascot(size: 52, mood: MascotMood.happy),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${context.tr(_timeGreeting)}, $_childName!', maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: const Color(0xFF24445B), fontWeight: FontWeight.w900)),
                        Text(context.tr(_ageBand.label), style: const TextStyle(color: Color(0xFF668195), fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x14718B9B), blurRadius: 12, offset: Offset(0, 4))]),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.star_rounded, color: Color(0xFFFFB52E), size: 23),
                      const SizedBox(width: 4),
                      Text('$_stars', style: const TextStyle(color: Color(0xFF34546A), fontWeight: FontWeight.w900)),
                    ]),
                  ),
                  const SizedBox(width: 7),
                  IconButton.filledTonal(
                    tooltip: context.tr('Настройки для родителей'),
                    onPressed: () => _open(const ParentsScreen()),
                    icon: const Icon(Icons.settings_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _LumiHero(
                motion: _heroMotion,
                enable3D: widget.enable3D,
                onStart: () => _open(LearningScreen(ageBand: _ageBand)),
                onWorld: () => _open(LumiWorldScreen(ageBand: _ageBand, enable3D: widget.enable3D)),
              ),
              const SizedBox(height: 26),
              _HomeSectionTitle(title: context.tr('Исследуй мир Луми'), subtitle: context.tr('Выбери место для нового приключения')),
              const SizedBox(height: 12),
              SizedBox(
                height: 154,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  children: [
                    _WorldPortal(title: context.tr('Большой мир'), subtitle: context.tr('Остров и открытия'), icon: Icons.public_rounded, color: const Color(0xFF56AFC4),
                      onTap: () => _open(LumiWorldScreen(ageBand: _ageBand, enable3D: widget.enable3D))),
                    const SizedBox(width: 12),
                    _WorldPortal(title: context.tr('Животные'), subtitle: context.tr('Лесные друзья'), icon: Icons.pets_rounded, color: const Color(0xFF64B989),
                      onTap: () => _open(AnimalWorldScreen(ageBand: _ageBand, enable3D: widget.enable3D))),
                    const SizedBox(width: 12),
                    _WorldPortal(title: context.tr('Приключения'), subtitle: context.tr('Квесты и карта'), icon: Icons.explore_rounded, color: const Color(0xFF987FD5),
                      onTap: () => _open(AdventureScreen(enable3D: widget.enable3D))),
                  ],
                ),
              ),
              const SizedBox(height: 27),
              _HomeSectionTitle(title: context.tr('Мастерская знаний'), subtitle: context.tr('Короткие занятия для любознательных исследователей')),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 540 ? 3 : 2;
                  const gap = 12.0;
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
              if (!_hideGames) ...[
                const SizedBox(height: 27),
                _HomeSectionTitle(title: context.tr('Игровая вселенная'), subtitle: context.tr('Много разных способов играть и учиться')),
                const SizedBox(height: 12),
                _GamesFeatureCard(
                  onTap: () => _open(GamesScreen(ageBand: _ageBand.storageValue)),
                  onWorkshop: () => _open(const PreschoolPlaygroundScreen()),
                ),
              ],
              const SizedBox(height: 22),
              _HomeSectionTitle(title: context.tr('Твои успехи'), subtitle: context.tr('Каждая попытка помогает расти')),
              const SizedBox(height: 12),
              _HomeAction(
                title: context.tr('Мои звёзды и достижения'),
                subtitle: context.tr('Собирай добрые награды'),
                icon: Icons.emoji_events_rounded,
                color: const Color(0xFFE5A94A),
                onTap: () => _open(const ProgressScreen()),
                onLongPress: () => _read('Мои звёзды и достижения. Посмотрим, сколько наград ты собрал.'),
              ),
            ],
          ),
        ),
      ),
    );
  }

}

class _HomeSectionTitle extends StatelessWidget {
  const _HomeSectionTitle({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(color: Color(0xFF24445B), fontSize: 21, fontWeight: FontWeight.w900)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: Color(0xFF6D8494), fontSize: 13, fontWeight: FontWeight.w600)),
    ],
  );
}

class _LumiHero extends StatelessWidget {
  const _LumiHero({required this.motion, required this.enable3D, required this.onStart, required this.onWorld});
  final Animation<double> motion;
  final bool enable3D;
  final VoidCallback onStart;
  final VoidCallback onWorld;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 224),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFBDEDE5), Color(0xFF9ED7E9), Color(0xFFB6D7F2)]),
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: const [BoxShadow(color: Color(0x28639EAF), blurRadius: 0, offset: Offset(0, 7)), BoxShadow(color: Color(0x1C456F87), blurRadius: 22, offset: Offset(0, 12))],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Stack(
        children: [
          const Positioned(right: -28, top: -38, child: _GlowBubble(size: 150, color: Color(0x66FFFFFF))),
          const Positioned(left: 120, bottom: -54, child: _GlowBubble(size: 118, color: Color(0x44FFF1C5))),
          Positioned(right: 0, bottom: 0, top: 0, width: 176,
            child: AnimatedBuilder(
              animation: motion,
              builder: (context, child) => Transform.translate(offset: Offset(0, -5 * Curves.easeInOut.transform(motion.value)), child: child),
              child: Stack(alignment: Alignment.center, children: [
                Container(width: 142, height: 142, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .34), boxShadow: [BoxShadow(color: Colors.white.withValues(alpha: .45), blurRadius: 28, spreadRadius: 8)])),
                if (enable3D)
                  Local3DModel(assetPath: 'assets/models/character-male-a.glb', enabled: true, rotationSpeed: 4,
                    fallback: const MladshiyMascot(size: 124, mood: MascotMood.happy))
                else
                  const MladshiyMascot(size: 124, mood: MascotMood.happy),
                Positioned.fill(child: IgnorePointer(child: Lottie.asset('assets/animations/lumi_sparkles.json', repeat: true))),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 154, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .68), borderRadius: BorderRadius.circular(20)),
                child: Text(context.tr('МИР ЛУМИ'), style: const TextStyle(color: Color(0xFF347A7A), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.1))),
              const SizedBox(height: 10),
              Text(context.tr('Привет, я Луми!'), style: const TextStyle(color: Color(0xFF21475B), fontSize: 24, height: 1.05, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(context.tr('Давай играть, учиться и открывать удивительный мир!'), style: const TextStyle(color: Color(0xFF3D6578), fontSize: 13, height: 1.3, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _HeroPill(label: context.tr('Начать'), icon: Icons.play_arrow_rounded, onTap: onStart),
                _HeroPill(label: context.tr('Исследовать'), icon: Icons.explore_rounded, onTap: onWorld, light: true),
              ]),
            ]),
          ),
        ],
      ),
    ),
  );
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label, required this.icon, required this.onTap, this.light = false});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool light;

  @override
  Widget build(BuildContext context) => Material(
    color: light ? Colors.white.withValues(alpha: .72) : const Color(0xFF238F8D),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 18, color: light ? const Color(0xFF2D6874) : Colors.white),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: light ? const Color(0xFF2D6874) : Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
        ]),
      ),
    ),
  );
}

class _WorldPortal extends StatelessWidget {
  const _WorldPortal({required this.title, required this.subtitle, required this.icon, required this.color, required this.onTap});
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 190,
    child: Clay3DCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      radius: 25,
      accentColor: color,
      backgroundColor: Color.lerp(color, Colors.white, .82)!,
      child: Stack(children: [
        Positioned(right: -7, bottom: -13, child: Icon(icon, size: 86, color: color.withValues(alpha: .15))),
        Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(gradient: LinearGradient(colors: [Color.lerp(color, Colors.white, .35)!, color]), borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: color.withValues(alpha: .28), blurRadius: 0, offset: const Offset(0, 4))]), child: Icon(icon, color: Colors.white, size: 27)),
          const SizedBox(height: 8),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF29465C), fontSize: 16, fontWeight: FontWeight.w900)),
          Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF6A8090), fontSize: 11, fontWeight: FontWeight.w700)),
        ]),
      ]),
    ),
  );
}

class _GamesFeatureCard extends StatelessWidget {
  const _GamesFeatureCard({required this.onTap, required this.onWorkshop});
  final VoidCallback onTap, onWorkshop;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE7DFFF), Color(0xFFF5E5FF), Color(0xFFFFEBD9)]), border: Border.all(color: Colors.white, width: 2), boxShadow: const [BoxShadow(color: Color(0x22927BC2), blurRadius: 0, offset: Offset(0, 6)), BoxShadow(color: Color(0x16465F77), blurRadius: 16, offset: Offset(0, 8))]),
    padding: const EdgeInsets.all(16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 58, height: 58, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .78), borderRadius: BorderRadius.circular(19)), child: const Icon(Icons.sports_esports_rounded, size: 34, color: Color(0xFF8B79CC))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.tr('Играй по-своему!'), style: const TextStyle(color: Color(0xFF443B68), fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(context.tr('Головоломки, счёт, узоры, маршруты и открытия'), style: const TextStyle(color: Color(0xFF756A91), fontSize: 12, fontWeight: FontWeight.w600)),
        ])),
      ]),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: _HeroPill(label: context.tr('Все игры'), icon: Icons.grid_view_rounded, onTap: onTap)),
        const SizedBox(width: 9),
        Expanded(child: _HeroPill(label: context.tr('Мастерская'), icon: Icons.toys_rounded, onTap: onWorkshop, light: true)),
      ]),
    ]),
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
