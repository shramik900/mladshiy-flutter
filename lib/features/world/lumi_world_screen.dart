import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';

import '../../shared/app_language.dart';
import '../../shared/local_3d_model.dart';
import '../../shared/mascot.dart';
import '../../shared/sound_service.dart';
import '../../shared/soft_card.dart';
import '../animals/animal_world_screen.dart';
import '../learning/data/learning_content.dart';
import '../learning/learning_screen.dart';

class LumiWorldScreen extends StatefulWidget {
  const LumiWorldScreen({super.key, required this.ageBand, this.enable3D = true});
  final AgeBand ageBand;
  final bool enable3D;

  @override
  State<LumiWorldScreen> createState() => _LumiWorldScreenState();
}

class _LumiWorldScreenState extends State<LumiWorldScreen> {
  final Flutter3DController _worldController = Flutter3DController();
  double _x = -.35;
  double _z = .15;
  bool _walking = false;
  bool _sceneLoaded = false;
  bool _sceneFailed = false;
  Timer? _sceneLoadTimeout;
  Timer? _movementTimer;
  String _place = 'Домик Луми';

  @override
  void initState() {
    super.initState();
    _startSceneTimeout();
  }

  void _startSceneTimeout() {
    _sceneLoadTimeout?.cancel();
    if (!widget.enable3D) return;
    _sceneLoadTimeout = Timer(const Duration(seconds: 12), () {
      if (!mounted || _sceneLoaded || _sceneFailed) return;
      setState(() => _sceneFailed = true);
    });
  }

  @override
  void dispose() {
    _sceneLoadTimeout?.cancel();
    _movementTimer?.cancel();
    super.dispose();
  }

  void _move(double dx, double dz, {String? place}) {
    setState(() {
      _x = (_x + dx).clamp(-.72, .72).toDouble();
      _z = (_z + dz).clamp(-.72, .72).toDouble();
      _walking = true;
      if (place != null) _place = place;
    });
    try {
      _worldController.setCameraTarget(_x * .35, .1, _z * .35);
      _worldController.setCameraOrbit(18 + _x * 18, 68 + _z * 8, 125);
    } catch (_) {}
    SoundService.tap();
    unawaited(SoundService.speak(_place));
    _stopMovementAfter(const Duration(milliseconds: 850));
  }

  void _goTo(double x, double z, String place) {
    setState(() {
      _x = x;
      _z = z;
      _place = place;
      _walking = true;
    });
    try {
      _worldController.setCameraTarget(x * .35, .1, z * .35);
      _worldController.setCameraOrbit(18 + x * 18, 68 + z * 8, 125);
    } catch (_) {}
    unawaited(SoundService.speak(place));
    _stopMovementAfter(const Duration(milliseconds: 900));
  }

  void _stopMovementAfter(Duration duration) {
    _movementTimer?.cancel();
    _movementTimer = Timer(duration, () {
      if (mounted) setState(() => _walking = false);
    });
  }

  void _onSceneLoaded(String address) {
    _sceneLoadTimeout?.cancel();
    if (mounted) setState(() => _sceneLoaded = true);
    try {
      _worldController.setCameraOrbit(18, 68, 125);
      _worldController.setCameraTarget(_x * .35, .1, _z * .35);
    } catch (_) {}
  }

  void _onSceneError(String error) {
    _sceneLoadTimeout?.cancel();
    if (mounted) setState(() => _sceneFailed = true);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale>(
        valueListenable: AppLanguage.locale,
        builder: (context, _, __) => _buildWorld(context),
      );

  Widget _buildWorld(BuildContext context) {
    final stops = [
      ('Домик Луми', Icons.home_rounded, -.55, .25),
      ('Лес друзей', Icons.forest_rounded, .5, -.35),
      ('Озеро открытий', Icons.water_rounded, .55, .45),
      ('Башня знаний', Icons.castle_rounded, -.45, -.45),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Большой мир Луми')),
        actions: [
          IconButton(
            tooltip: context.tr('Познакомиться с животными'),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => AnimalWorldScreen(
                ageBand: widget.ageBand,
                enable3D: widget.enable3D,
              ),
            )),
            icon: const Icon(Icons.pets_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 26),
        children: [
          SoftCard(
            accentColor: const Color(0xFF52B9A8),
            backgroundColor: const Color(0xFFEAF9F4),
            child: Text(
              context.tr('Путешествуй по острову. Нажимай на места или управляй Луми стрелками. Поверни и приблизь мир двумя пальцами.'),
              style: const TextStyle(fontWeight: FontWeight.w700, height: 1.35),
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              height: 390,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const _WorldFallback(),
                  if (widget.enable3D && !_sceneFailed)
                    IgnorePointer(
                      ignoring: !_sceneLoaded,
                      child: Opacity(
                        opacity: _sceneLoaded ? 1 : 0,
                        child: Flutter3DViewer(
                          src: 'assets/models/ground-hills.glb',
                          controller: _worldController,
                          activeGestureInterceptor: true,
                          enableTouch: true,
                          progressBarColor: Colors.transparent,
                          onLoad: _onSceneLoaded,
                          onError: _onSceneError,
                        ),
                      ),
                    ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .88),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          _place,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ),
                  AnimatedAlign(
                    alignment: Alignment(_x, _z),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeInOutCubic,
                    child: SizedBox(
                      width: 116,
                      height: 154,
                      child: widget.enable3D
                          ? Local3DModel(
                              assetPath: 'assets/models/character-male-a.glb',
                              enabled: !_sceneFailed,
                              animationName: _walking ? 'walk' : 'idle',
                              fallback: const MladshiyMascot(
                                size: 96,
                                mood: MascotMood.happy,
                              ),
                            )
                          : const MladshiyMascot(
                              size: 96,
                              mood: MascotMood.happy,
                            ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .88),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => _move(0, -.16),
                              icon: const Icon(Icons.keyboard_arrow_up_rounded),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () => _move(-.16, 0),
                                  icon: const Icon(Icons.keyboard_arrow_left_rounded),
                                ),
                                IconButton(
                                  onPressed: () => _move(0, .16),
                                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                                ),
                                IconButton(
                                  onPressed: () => _move(.16, 0),
                                  icon: const Icon(Icons.keyboard_arrow_right_rounded),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('Куда отправимся?'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final stop in stops)
                ActionChip(
                  avatar: Icon(stop.$2, size: 18),
                  label: Text(context.tr(stop.$1)),
                  onPressed: () => _goTo(stop.$3, stop.$4, stop.$1),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AnimalWorldScreen(
                        ageBand: widget.ageBand,
                        enable3D: widget.enable3D,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.pets_rounded),
                  label: Text(context.tr('Животные Луми')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => LearningScreen(ageBand: widget.ageBand),
                    ),
                  ),
                  icon: const Icon(Icons.menu_book_rounded),
                  label: Text(context.tr('Учиться')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('Это первая версия острова: сейчас мы дорабатываем ходьбу Луми по поверхности и его настоящие движения.'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _WorldFallback extends StatelessWidget {
  const _WorldFallback();

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFBDE8F7),
              Color(0xFFE7F8E7),
              Color(0xFF9BD49D),
            ],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              left: 14,
              top: 22,
              child: Icon(Icons.cloud_rounded, color: Colors.white, size: 70),
            ),
            const Positioned(
              right: 20,
              top: 62,
              child: Icon(Icons.cloud_rounded, color: Colors.white, size: 52),
            ),
            Positioned(
              left: 10,
              bottom: 28,
              child: Icon(
                Icons.forest_rounded,
                color: const Color(0xFF438B63).withValues(alpha: .8),
                size: 104,
              ),
            ),
            Positioned(
              right: 12,
              bottom: 18,
              child: Icon(
                Icons.castle_rounded,
                color: const Color(0xFF7C70B9).withValues(alpha: .8),
                size: 92,
              ),
            ),
          ],
        ),
      );
}
