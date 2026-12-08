import 'dart:math';
import 'package:flutter/material.dart';
import '../../shared/mascot.dart';
import '../../shared/remote_3d_art.dart';
import '../../shared/sound_service.dart';
import '../../shared/app_language.dart';
import '../../shared/soft_card.dart';
import '../../shared/star_reward.dart';
import 'data/game_rewards.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key, required this.ageBand});
  final String ageBand;
  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  bool _soundEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSound();
  }

  Future<void> _loadSound() async {
    final isEnabled = await SoundService.enabled;
    if (mounted) setState(() => _soundEnabled = isEnabled);
  }

  Future<void> _toggleSound() async {
    final next = !_soundEnabled;
    setState(() => _soundEnabled = next);
    await SoundService.setEnabled(next);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.tr('Играй и узнавай')),
      actions: [IconButton(tooltip: context.tr(_soundEnabled ? 'Выключить звук' : 'Включить звук'), onPressed: _toggleSound, icon: Icon(_soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded))],
    ),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Row(children: [const MladshiyMascot(size: 76), const SizedBox(width: 12), Expanded(child: Text(context.tr('Луми приготовил весёлые игры! Выбирай, во что сыграть.'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)))]),
      const SizedBox(height: 18),
      _GameTile(imageUrl: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/36f0c6-money-bag/dynamic/400/color.webp', assetPath: 'assets/images/money-bag.webp', fallbackIcon: Icons.shopping_basket_rounded, title: 'Разложи по домикам', subtitle: 'Перетащи предметы в нужную корзинку', onTap: () => _open(context, const SortingGame(), 'Разложи предметы по правильным домикам.')),
      _GameTile(imageUrl: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/19312f-picture/dynamic/400/color.webp', assetPath: 'assets/images/picture.webp', fallbackIcon: Icons.extension_rounded, title: 'Найди пары', subtitle: 'Открой одинаковые картинки', onTap: () => _open(context, const MatchingGame(), 'Открывай карточки и находи одинаковые пары.')),
      _GameTile(imageUrl: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/dd7474-calculator/dynamic/400/color.webp', assetPath: 'assets/images/calculator.webp', fallbackIcon: Icons.calculate_rounded, title: 'Посчитай предметы', subtitle: 'Сосчитай и выбери правильное число', onTap: () => _open(context, CountingGame(ageBand: widget.ageBand), 'Посчитай предметы и выбери число.')),
      _GameTile(imageUrl: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/1c6625-3d/front/400/color.webp', assetPath: 'assets/images/shape.webp', fallbackIcon: Icons.route_rounded, title: 'Проведи робота', subtitle: 'Построй безопасный путь по клеткам', onTap: () => _open(context, const RobotPathGame(), 'Помоги роботу пройти по дорожке к дому.')),
      _GameTile(imageUrl: 'https://bvconuycpdvgzbvbkijl.supabase.co/storage/v1/object/public/sizes/a68576-puzzle/dynamic/400/color.webp', assetPath: 'assets/images/puzzle.webp', fallbackIcon: Icons.extension_rounded, title: 'Продолжи узор', subtitle: 'Выбери, какая картинка будет следующей', onTap: () => _open(context, PatternGame(ageBand: widget.ageBand), 'Посмотри на картинки и продолжи узор.')),
    ]),
  );
  static Future<void> _open(BuildContext context, Widget page, String spokenHint) async {
    await SoundService.speak(spokenHint);
    if (!context.mounted) return;
    await Navigator.push<void>(context, MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _GameTile extends StatelessWidget {
  const _GameTile({required this.imageUrl, required this.assetPath, required this.fallbackIcon, required this.title, required this.subtitle, required this.onTap});
  final String imageUrl, assetPath, title, subtitle; final IconData fallbackIcon; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SoftCard(
          onTap: onTap,
          semanticLabel: '$title. $subtitle',
          child: Row(
            children: [
              Remote3DArt(url: imageUrl, assetPath: assetPath, fallbackIcon: fallbackIcon, size: 72, accentColor: const Color(0xFF83BDB4)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(subtitle),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded),
            ],
          ),
        ),
      );
}

class SortingGame extends StatefulWidget { const SortingGame({super.key}); @override State<SortingGame> createState() => _SortingGameState(); }
class _SortingGameState extends State<SortingGame> {
  final items = const [_SortItem('🍎','Фрукты'),_SortItem('🐱','Животные'),_SortItem('🍐','Фрукты'),_SortItem('🐶','Животные'),_SortItem('🍌','Фрукты'),_SortItem('🐰','Животные')];
  final placed = <String, List<String>>{'Фрукты': [], 'Животные': []};
  int mistakes = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Разложи по домикам')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          const Text('Перетащи каждый предмет в правильный домик', textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: items.where((e) => !placed.values.any((list) => list.contains(e.emoji))).map((e) => Draggable<String>(
              data: e.emoji,
              feedback: Material(color: Colors.transparent, child: Text(e.emoji, style: const TextStyle(fontSize: 48))),
              childWhenDragging: Opacity(opacity: .25, child: _chip(e.emoji)),
              child: _chip(e.emoji),
            )).toList(),
          ),
          const Spacer(),
          Row(children: ['Фрукты', 'Животные'].map((category) => Expanded(
            child: DragTarget<String>(
              onAcceptWithDetails: (details) {
                final item = items.firstWhere((e) => e.emoji == details.data);
                if (item.category == category) {
                  setState(() => placed[category]!.add(details.data));
                  GameRewards.dropFeedback();
                  if (placed.values.fold<int>(0, (n, list) => n + list.length) == items.length) _finish();
                } else {
                  setState(() => mistakes++);
                  GameRewards.mistakeFeedback();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Попробуй другой домик!')));
                }
              },
              builder: (context, candidates, rejected) => Container(
                margin: const EdgeInsets.all(5), height: 145,
                decoration: BoxDecoration(color: candidates.isNotEmpty ? const Color(0xFFDDF5E4) : const Color(0xFFEAF1FF), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF9AB6D5), width: 2)),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(category == 'Фрукты' ? '🧺' : '🏡', style: const TextStyle(fontSize: 34)),
                  Text(category, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(children: placed[category]!.map((e) => Text(e, style: const TextStyle(fontSize: 24))).toList()),
                ]),
              ),
            ),
          )).toList()),
          const SizedBox(height: 10),
          Text('Ошибок: $mistakes'),
        ]),
      ),
    );
  }
  Widget _chip(String e) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x18000000), blurRadius: 6)]), child: Text(e, style: const TextStyle(fontSize: 38)));
  Future<void> _finish() async { await GameRewards.recordWin('sorting'); if (mounted) showDialog<void>(context: context, builder: (_) => _RewardDialog(title: 'Ура! Всё разложено! 🎉', message: 'Ты отлично справился! Получена звёздочка ⭐')); }
}
class _SortItem { const _SortItem(this.emoji, this.category); final String emoji, category; }

class MatchingGame extends StatefulWidget { const MatchingGame({super.key}); @override State<MatchingGame> createState() => _MatchingGameState(); }
class _MatchingGameState extends State<MatchingGame> {
  final values = ['🐻','🐻','🍓','🍓','🚗','🚗','🌙','🌙'];
  late final List<String> cards = (List<String>.from(values)..shuffle(Random()));
  final opened = <int>[]; final matched = <int>{};
  void tap(int i) { if (matched.contains(i) || opened.contains(i) || opened.length == 2) return; GameRewards.tapFeedback(); setState(() => opened.add(i)); if (opened.length == 2) { final a = opened[0], b = opened[1]; Future.delayed(const Duration(milliseconds: 650), () { if (!mounted) return; final isPair = cards[a] == cards[b]; if (!isPair) GameRewards.mistakeFeedback(); setState(() { if (isPair) matched.addAll([a,b]); opened.clear(); }); if (matched.length == cards.length) _complete(); }); } }
  Future<void> _complete() async { await GameRewards.recordWin('pairs'); if (mounted) showDialog<void>(context: context, builder: (_) => _RewardDialog(title: 'Все пары найдены! 🌟', message: 'Отличная память! Получена звёздочка ⭐')); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Найди пары')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: GridView.count(
            shrinkWrap: true,
            padding: const EdgeInsets.all(22),
            crossAxisCount: 4,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: List.generate(cards.length, (i) {
              final visible = opened.contains(i) || matched.contains(i);
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => tap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    color: matched.contains(i) ? const Color(0xFFDDF5E4) : const Color(0xFFEAF1FF),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFB7CBE0), width: 2),
                  ),
                  child: Center(child: Text(visible ? cards[i] : '❔', style: const TextStyle(fontSize: 30))),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class CountingGame extends StatefulWidget { const CountingGame({super.key, required this.ageBand}); final String ageBand; @override State<CountingGame> createState() => _CountingGameState(); }
class _CountingGameState extends State<CountingGame> {
  int round = 0, score = 0; late int count; bool finished = false;
  @override void initState() { super.initState(); count = _countForRound(); }
  int _countForRound() => widget.ageBand == '5-6' ? [4,6,8,5,9][round % 5] : [1,2,3,2,3][round % 5];
  void _answer(int value) {
    if (finished) return;
    final ok = value == count;
    if (!ok) { GameRewards.mistakeFeedback(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(duration: Duration(milliseconds: 650), content: Text('Попробуй ещё раз! Ты сможешь 💛'))); return; }
    GameRewards.tapFeedback();
    setState(() { score++; round++; if (round >= 5) { finished = true; } else { count = _countForRound(); } });
    if (finished) _complete();
    else ScaffoldMessenger.of(context).showSnackBar(const SnackBar(duration: Duration(milliseconds: 550), content: Text('Правильно! Молодец! ⭐')));
  }
  Future<void> _complete() async { await GameRewards.recordWin('counting'); if (mounted) showDialog<void>(context: context, builder: (_) => _RewardDialog(title: 'Ты всё посчитал! 🎉', message: 'Пять правильных ответов! Твоя звёздочка ⭐')); }
  @override Widget build(BuildContext context) { final options = widget.ageBand == '5-6' ? [max(1,count-1),count,count+1] : [max(1,count-1),count,count+1]; return Scaffold(appBar: AppBar(title: const Text('Посчитай предметы')), body: Center(child: Padding(padding: const EdgeInsets.all(22), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Раунд ${min(round+1,5)} из 5  •  Верно: $score', style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 20), const Text('Сколько предметов?', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)), const SizedBox(height: 22), Wrap(alignment: WrapAlignment.center, children: List.generate(count, (i) => const Padding(padding: EdgeInsets.all(5), child: Text('🍎', style: TextStyle(fontSize: 42))))), const SizedBox(height: 28), Row(children: options.toSet().map((n) => Expanded(child: Padding(padding: const EdgeInsets.all(5), child: FilledButton(onPressed: finished ? null : () => _answer(n), child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text('$n', style: const TextStyle(fontSize: 25))))))).toList())])))); }
}




/// A route-planning game: children build a path one neighboring tile at a time.
class RobotPathGame extends StatefulWidget {
  const RobotPathGame({super.key});
  @override
  State<RobotPathGame> createState() => _RobotPathGameState();
}

class _RobotPathGameState extends State<RobotPathGame> {
  static const _path = [0, 1, 4, 5, 8];
  static const _blocked = {2, 6};
  final List<int> _steps = [0];
  bool _complete = false;

  void _tap(int cell) {
    if (_complete || _steps.contains(cell) || _blocked.contains(cell)) return;
    final previous = _steps.last;
    final adjacent = (previous ~/ 3 == cell ~/ 3 && (previous - cell).abs() == 1) ||
        (previous % 3 == cell % 3 && (previous - cell).abs() == 3);
    if (!adjacent || cell != _path[_steps.length]) {
      GameRewards.mistakeFeedback();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        duration: Duration(milliseconds: 650),
        content: Text('Попробуй соседнюю клетку на правильной дорожке!'),
      ));
      return;
    }
    setState(() {
      _steps.add(cell);
      _complete = cell == 8;
    });
    GameRewards.dropFeedback();
    if (_complete) _finish();
  }

  Future<void> _finish() async {
    await GameRewards.recordWin('robot_path');
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (_) => const _RewardDialog(
        title: 'Робот добрался домой! 🤖',
        message: 'Ты построил безопасный маршрут и получил звёздочку ⭐',
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Проведи робота')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text('Начни у робота и проведи его к домику. Иди только по соседним клеткам.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 22),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GridView.count(
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: List.generate(9, (cell) {
                        final visited = _steps.contains(cell);
                        final start = cell == 0;
                        final goal = cell == 8;
                        return Material(
                          color: _blocked.contains(cell)
                              ? const Color(0xFFE7EAF0)
                              : visited ? const Color(0xFFDDF5E4) : const Color(0xFFEAF3FF),
                          borderRadius: BorderRadius.circular(22),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () => _tap(cell),
                            child: Center(
                              child: Text(
                                start ? '🤖' : goal ? '🏡' : _blocked.contains(cell) ? '🪨' : visited ? '👣' : '·',
                                style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
              Text('Пройдено клеток: ${_steps.length} из ${_path.length}',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              TextButton.icon(
                onPressed: () => setState(() { _steps..clear()..add(0); _complete = false; }),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Начать сначала'),
              ),
            ],
          ),
        ),
      );
}

class ShapeGame extends StatefulWidget {
  const ShapeGame({super.key});

  @override
  State<ShapeGame> createState() => _ShapeGameState();
}

class _ShapeGameState extends State<ShapeGame> {
  final shapes = const [
    _ShapeItem('🔴', 'Круг'),
    _ShapeItem('🟦', 'Квадрат'),
    _ShapeItem('🔺', 'Треугольник'),
  ];
  final Set<String> placed = <String>{};

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Подбери форму')),
        body: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const Text(
                'Перетащи фигуру в подходящий домик',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 16,
                children: shapes
                    .where((shape) => !placed.contains(shape.label))
                    .map(
                      (shape) => Draggable<String>(
                        data: shape.label,
                        feedback: Material(
                          color: Colors.transparent,
                          child: Text(shape.emoji, style: const TextStyle(fontSize: 54)),
                        ),
                        childWhenDragging: Opacity(opacity: .25, child: _shapeChip(shape.emoji)),
                        child: _shapeChip(shape.emoji),
                      ),
                    )
                    .toList(),
              ),
              const Spacer(),
              Row(
                children: shapes.map((shape) {
                  return Expanded(
                    child: DragTarget<String>(
                      onAcceptWithDetails: (details) {
                        if (details.data == shape.label) {
                          setState(() => placed.add(shape.label));
                          GameRewards.dropFeedback();
                          if (placed.length == shapes.length) _complete();
                        } else {
                          GameRewards.mistakeFeedback();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Попробуй другую фигуру 💛')),
                          );
                        }
                      },
                      builder: (context, candidates, rejected) => Container(
                        margin: const EdgeInsets.all(5),
                        height: 130,
                        decoration: BoxDecoration(
                          color: candidates.isNotEmpty ? const Color(0xFFDDF5E4) : const Color(0xFFEAF1FF),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF9AB6D5), width: 2),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(placed.contains(shape.label) ? shape.emoji : '⬜', style: const TextStyle(fontSize: 36)),
                            Text(shape.label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Spacer(),
              Text('Найдено: ${placed.length} из ${shapes.length}'),
            ],
          ),
        ),
      );

  Widget _shapeChip(String emoji) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Color(0x18000000), blurRadius: 6)],
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 44)),
      );

  Future<void> _complete() async {
    await GameRewards.recordWin('shapes');
    if (mounted) {
      showDialog<void>(
        context: context,
        builder: (_) => const _RewardDialog(
          title: 'Все фигуры на месте! 🎉',
          message: 'Ты отлично различаешь формы! ⭐',
        ),
      );
    }
  }
}

class _ShapeItem {
  const _ShapeItem(this.emoji, this.label);
  final String emoji;
  final String label;
}

class PatternGame extends StatefulWidget {
  const PatternGame({super.key, required this.ageBand}); final String ageBand;
  @override State<PatternGame> createState() => _PatternGameState();
}
class _PatternGameState extends State<PatternGame> {
  int round = 0;
  late final List<_PatternRound> rounds = widget.ageBand == '5-6' ? const [
    _PatternRound(['🔴','🔵','🔴','🔵'], '🔴', ['🔴','🟢','🟡']),
    _PatternRound(['🐱','🐶','🐱','🐶'], '🐱', ['🐶','🐱','🐰']),
    _PatternRound(['⭐','⭐','🌙','⭐','⭐'], '🌙', ['☀️','🌙','⭐']),
    _PatternRound(['🍎','🍐','🍌','🍎','🍐'], '🍌', ['🍎','🍐','🍌']),
    _PatternRound(['🟦','🟦','🟨','🟦','🟦'], '🟨', ['🟦','🟥','🟨']),
  ] : const [
    _PatternRound(['🔴','🔵','🔴'], '🔵', ['🔴','🔵']),
    _PatternRound(['🐱','🐶','🐱'], '🐶', ['🐶','🐰']),
    _PatternRound(['⭐','🌙','⭐'], '🌙', ['☀️','🌙']),
    _PatternRound(['🍎','🍐','🍎'], '🍐', ['🍎','🍐']),
    _PatternRound(['🟦','🟨','🟦'], '🟨', ['🟦','🟨']),
  ];
  void answer(String value) { if (value != rounds[round].answer) { GameRewards.mistakeFeedback(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Посмотри на узор ещё раз!'))); return; } GameRewards.tapFeedback(); setState(() { round++; }); if (round == rounds.length) _complete(); }
  Future<void> _complete() async { await GameRewards.recordWin('patterns'); if (mounted) showDialog<void>(context: context, builder: (_) => const _RewardDialog(title: 'Узор собран! 🧩', message: 'Ты заметил закономерность и получил звёздочку! ⭐')); }
  @override Widget build(BuildContext context) { final item = rounds[round >= rounds.length ? rounds.length - 1 : round]; return Scaffold(appBar: AppBar(title: const Text('Продолжи узор')), body: Center(child: Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Задание ${min(round + 1, rounds.length)} из ${rounds.length}', style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 24), Wrap(alignment: WrapAlignment.center, spacing: 10, children: [...item.sequence, '❔'].map((e) => Container(width: 54, height: 62, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFFEAF1FF), borderRadius: BorderRadius.circular(14)), child: Text(e, style: const TextStyle(fontSize: 30)))).toList()), const SizedBox(height: 30), const Text('Что будет дальше?', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)), const SizedBox(height: 16), Row(children: item.options.map((e) => Expanded(child: Padding(padding: const EdgeInsets.all(5), child: FilledButton(onPressed: () => answer(e), child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(e, style: const TextStyle(fontSize: 30))))))).toList())])))); }
}
class _PatternRound { const _PatternRound(this.sequence, this.answer, this.options); final List<String> sequence; final String answer; final List<String> options; }

class _RewardDialog extends StatelessWidget {
  const _RewardDialog({required this.title, required this.message});
  final String title, message;
  @override
  Widget build(BuildContext context) => AlertDialog(
    content: TweenAnimationBuilder<double>(
      tween: Tween(begin: .65, end: 1), duration: const Duration(milliseconds: 550),
      curve: Curves.elasticOut,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const StarReward(label: 'Новая игровая звезда!'),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8), Text(message, textAlign: TextAlign.center),
      ]),
    ),
    actions: [TextButton(onPressed: () { Navigator.pop(context); Navigator.pop(context); }, child: const Text('Готово'))],
  );
}
