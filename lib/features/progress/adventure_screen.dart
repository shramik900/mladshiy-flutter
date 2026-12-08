import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/mascot.dart';
import '../../shared/local_3d_model.dart';
import '../../shared/remote_3d_art.dart';
import '../../shared/soft_card.dart';
import '../../shared/app_language.dart';

String _dayStamp([DateTime? value]) {
  final d = value ?? DateTime.now();
  return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Daily goals and the Lumi adventure trail. All progress stays on this device.
class AdventureScreen extends StatefulWidget {
  const AdventureScreen({super.key, this.enable3D = false});

  final bool enable3D;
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
      _Quest(Icons.menu_book_rounded, context.tr('Позанимайся один раз'), _lessons, 1, 'Реши любое учебное задание'),
      _Quest(Icons.sports_esports_rounded, context.tr('Сыграй в одну игру'), _games, 1, 'Выбери любую игру Луми'),
      _Quest(Icons.star_rounded, context.tr('Заработай две звёздочки'), _dailyStars, 2, 'Звёзды можно получить за занятия и игры'),
    ];
    final done = quests.where((q) => q.progress >= q.goal).length;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Приключение Луми'))),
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
                          child: Text(context.tr('Тропа приключений'),
                              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Color(0xFF24445B))),
                        ),
                        const MladshiyMascot(size: 88, mood: MascotMood.happy, animate: false),
                      ],
                    ),
                    const Text('Путешествие начинается! Выполняй маленькие задания каждый день и открывай новые остановки.',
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
          Text(context.tr('Задания на сегодня'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ...quests.map((q) => _QuestCard(quest: q)),
          const SizedBox(height: 22),
          _AdventureWorldMap(stars: _stars, enable3D: widget.enable3D),
          const SizedBox(height: 20),
          _TrailStop(imageUrl: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/fa6099-travel/dynamic/400/color.webp', assetPath: 'assets/images/travel.webp', fallbackIcon: Icons.home_rounded, title: 'Домик Луми', subtitle: 'Старт путешествия', unlocked: true),
          _TrailStop(imageUrl: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/2c84d9-leaf/dynamic/400/color.webp', assetPath: 'assets/images/leaf.webp', fallbackIcon: Icons.park_rounded, title: 'Лес загадок', subtitle: 'Открывается после 5 звёзд', unlocked: _stars >= 5),
          _TrailStop(imageUrl: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/628100-notebook/dynamic/400/color.webp', assetPath: 'assets/images/notebook.webp', fallbackIcon: Icons.castle_rounded, title: 'Замок знаний', subtitle: 'Открывается после 10 звёзд', unlocked: _stars >= 10),
          _TrailStop(imageUrl: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/744cc0-rocket/dynamic/400/color.webp', assetPath: 'assets/images/rocket.webp', fallbackIcon: Icons.terrain_rounded, title: 'Радужная долина', subtitle: 'Открывается после 20 звёзд', unlocked: _stars >= 20),
          const SizedBox(height: 10),
          const Text('Задания обновляются каждый день. Общий прогресс и звёзды сохраняются на устройстве.', style: TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class _Quest {
  const _Quest(this.icon, this.title, this.progress, this.goal, this.hint);
  final IconData icon;
  final String title, hint;
  final int progress, goal;
}

class _QuestCard extends StatelessWidget {
  const _QuestCard({required this.quest});
  final _Quest quest;
  @override
  Widget build(BuildContext context) {
    final complete = quest.progress >= quest.goal;
    return Padding(padding: const EdgeInsets.only(bottom: 10), child: SoftCard(padding: const EdgeInsets.all(14), accentColor: complete ? const Color(0xFF55B98B) : const Color(0xFF8DAFD4), child: Row(children: [
      Container(width: 48, height: 48, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .78), borderRadius: BorderRadius.circular(16)), child: Icon(quest.icon, size: 28, color: const Color(0xFF4E8791))), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(quest.title, style: const TextStyle(fontWeight: FontWeight.w800)), Text(quest.hint, style: Theme.of(context).textTheme.bodySmall), const SizedBox(height: 7), LinearProgressIndicator(value: (quest.progress / quest.goal).clamp(0, 1), minHeight: 7)])), const SizedBox(width: 10), Icon(complete ? Icons.check_circle : Icons.radio_button_unchecked, color: complete ? Colors.green : Colors.blueGrey),
    ])));
  }
}

class _TrailStop extends StatelessWidget {
  const _TrailStop({required this.imageUrl, required this.assetPath, required this.fallbackIcon, required this.title, required this.subtitle, required this.unlocked});
  final String imageUrl, assetPath, title, subtitle;
  final IconData fallbackIcon;
  final bool unlocked;
  @override
  Widget build(BuildContext context) => Opacity(opacity: unlocked ? 1 : .62, child: Padding(padding: const EdgeInsets.only(bottom: 10), child: SoftCard(accentColor: unlocked ? const Color(0xFF69BDA5) : const Color(0xFFB7C4D4), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: ListTile(contentPadding: EdgeInsets.zero, leading: CircleAvatar(radius: 27, backgroundColor: unlocked ? const Color(0xFFDDF5E4) : const Color(0xFFE7EAF0), child: unlocked ? Remote3DArt(url: imageUrl, assetPath: assetPath, fallbackIcon: fallbackIcon, size: 48) : const Icon(Icons.lock_rounded, size: 25, color: Color(0xFF607D8B))), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)), subtitle: Text(subtitle), trailing: Icon(unlocked ? Icons.check_circle : Icons.lock_outline, color: unlocked ? Colors.green : Colors.blueGrey)))));
}



class _AdventureWorldMap extends StatelessWidget {
  const _AdventureWorldMap({required this.stars, required this.enable3D});
  final int stars;
  final bool enable3D;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Container(
        height: 356,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFBDE9F6), Color(0xFFDDF5E8), Color(0xFF9CD7B8)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(left: -35, top: 42, child: _MapIsland(width: 210, height: 118, color: Color(0xFF86CFA8))),
            const Positioned(right: -24, top: 110, child: _MapIsland(width: 190, height: 130, color: Color(0xFF78C49A))),
            const Positioned(left: 64, bottom: -34, child: _MapIsland(width: 245, height: 120, color: Color(0xFF70BE91))),
            Positioned(left: 38, right: 38, bottom: -22, child: SizedBox(height: 190, child: Local3DModel(assetPath: 'assets/models/water-island.glb', enabled: enable3D, rotationSpeed: 3, fallback: const _MapIsland(width: 245, height: 120, color: Color(0xFF70BE91))))),
            Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _AdventurePathPainter()))),
            Positioned(left: 18, top: 28, child: _WorldStop(
              title: 'Домик Луми',
              unlocked: true,
              url: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/fa6099-travel/dynamic/400/color.webp',
              assetPath: 'assets/images/travel.webp',
              icon: Icons.home_rounded,
            )),
            Positioned(left: 128, top: 112, child: _WorldStop(
              title: 'Лес загадок',
              unlocked: stars >= 5,
              url: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/2c84d9-leaf/dynamic/400/color.webp',
              assetPath: 'assets/images/leaf.webp',
              icon: Icons.park_rounded,
              modelPath: 'assets/models/tree-large.glb',
              enable3D: enable3D,
            )),
            Positioned(right: 14, top: 25, child: _WorldStop(
              title: 'Замок знаний',
              unlocked: stars >= 10,
              url: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/628100-notebook/dynamic/400/color.webp',
              assetPath: 'assets/images/notebook.webp',
              icon: Icons.castle_rounded,
              modelPath: 'assets/models/tower-base.glb',
              enable3D: enable3D,
            )),
            Positioned(right: 18, bottom: 18, child: _WorldStop(
              title: 'Долина',
              unlocked: stars >= 20,
              url: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/744cc0-rocket/dynamic/400/color.webp',
              assetPath: 'assets/images/rocket.webp',
              icon: Icons.terrain_rounded,
              modelPath: 'assets/models/bridge-draw.glb',
              enable3D: enable3D,
            )),
            Positioned(left: 10, bottom: 10, child: _MapBadge(stars: stars)),
            const Positioned(right: 12, bottom: 115, child: Icon(Icons.cloud_rounded, size: 46, color: Color(0xAAFFFFFF))),
            const Positioned(left: 90, top: 8, child: Icon(Icons.wb_sunny_rounded, size: 42, color: Color(0xFFFFD56D))),
          ],
        ),
      ),
    );
  }
}

class _MapIsland extends StatelessWidget {
  const _MapIsland({required this.width, required this.height, required this.color});
  final double width, height;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(100),
      border: Border.all(color: Colors.white.withValues(alpha: .48), width: 4),
      boxShadow: [BoxShadow(color: const Color(0xFF367D68).withValues(alpha: .22), blurRadius: 0, offset: const Offset(0, 9)), const BoxShadow(color: Color(0x22617E73), blurRadius: 16, offset: Offset(0, 12))],
    ),
  );
}

class _WorldStop extends StatelessWidget {
  const _WorldStop({required this.title, required this.unlocked, required this.url, required this.assetPath, required this.icon, this.modelPath, this.enable3D = false});
  final String title, url, assetPath;
  final bool unlocked;
  final IconData icon;
  final String? modelPath;
  final bool enable3D;
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: unlocked ? 1 : .58,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(alignment: Alignment.center, children: [
          Container(width: 84, height: 84, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .55), boxShadow: const [BoxShadow(color: Color(0x22718C7B), blurRadius: 12, offset: Offset(0, 5))])),
          if (unlocked && modelPath != null)
            Local3DModel(assetPath: modelPath!, enabled: enable3D, rotationSpeed: 5, fallback: Icon(icon, size: 42, color: const Color(0xFF4C8C77)))
          else if (unlocked)
            Remote3DArt(url: url, assetPath: assetPath, fallbackIcon: icon, size: 78)
          else
            const Icon(Icons.lock_rounded, size: 35, color: Color(0xFF607D8B)),
        ]),
        Container(
          margin: const EdgeInsets.only(top: 2),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .9), borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x1D496A5D), blurRadius: 5, offset: Offset(0, 3))]),
          child: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF315C54))),
        ),
      ],
    ),
  );
}

class _MapBadge extends StatelessWidget {
  const _MapBadge({required this.stars});
  final int stars;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .9),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x22516F61), blurRadius: 7, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: Color(0xFFE7AC2C), size: 22),
            const SizedBox(width: 5),
            Text('$stars', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF315C54))),
          ],
        ),
      );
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


class _AdventurePathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .16, size.height * .25)
      ..cubicTo(size.width * .25, size.height * .24, size.width * .27, size.height * .45, size.width * .38, size.height * .50)
      ..cubicTo(size.width * .52, size.height * .57, size.width * .67, size.height * .78, size.width * .86, size.height * .78)
      ..cubicTo(size.width * .92, size.height * .62, size.width * .86, size.height * .42, size.width * .86, size.height * .25);

    final shadow = Paint()
      ..color = const Color(0x334B8068)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path.shift(const Offset(0, 7)), shadow);

    final road = Paint()
      ..color = const Color(0xFFFFF1C9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, road);

    final center = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final segment = metric.extractPath(distance, (distance + 13).clamp(0.0, metric.length).toDouble());
        canvas.drawPath(segment, center);
        distance += 25;
      }
    }

    final markerPaint = Paint()..color = const Color(0xFFFFD56D);
    for (final point in <Offset>[
      Offset(size.width * .16, size.height * .25),
      Offset(size.width * .38, size.height * .50),
      Offset(size.width * .86, size.height * .78),
      Offset(size.width * .86, size.height * .25),
    ]) {
      canvas.drawCircle(point, 8, Paint()..color = Colors.white);
      canvas.drawCircle(point, 5, markerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AdventurePathPainter oldDelegate) => false;
}
