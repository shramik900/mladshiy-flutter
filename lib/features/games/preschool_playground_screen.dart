import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/soft_card.dart';
import '../../shared/sound_service.dart';
import '../../shared/app_language.dart';
import '../../shared/adaptive_difficulty.dart';

/// Five tactile mini-worlds. Progress and gentle difficulty stay on device.
class PreschoolPlaygroundScreen extends StatefulWidget {
  const PreschoolPlaygroundScreen({super.key});
  @override
  State<PreschoolPlaygroundScreen> createState() => _PreschoolPlaygroundScreenState();
}
class _PreschoolPlaygroundScreenState extends State<PreschoolPlaygroundScreen> {
  int _stars = 0, _completed = 0;
  String _language = 'ru';
  bool _loaded = false;
  int _wordLevel = 1;
  static const _languages = {'ru': 'Русский', 'tt': 'Татарча', 'en': 'English'};
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance().timeout(const Duration(seconds: 4));
      if (!mounted) return;
      setState(() {
        _stars = p.getInt('playground_stars') ?? 0;
        _completed = p.getInt('playground_completed') ?? 0;
        _language = p.getString('app_language') ?? AppLanguage.locale.value.languageCode;
        _wordLevel = p.getInt('adaptive_word_builder_level') ?? 1;
        _loaded = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _language = AppLanguage.locale.value.languageCode;
        _loaded = true;
      });
    }
    await SoundService.setLanguage(_language);
  }
  String _t(String ru, String tt, String en) => _language == 'tt' ? tt : _language == 'en' ? en : ru;
  Future<void> _setLanguage(String v) async {
    setState(() => _language = v);
    await AppLanguage.setLanguage(v);
    final voiceAvailable = await SoundService.setLanguage(v);
    if (!voiceAvailable && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('Текст переключён. Голосовой пакет этого языка не установлен на устройстве.', 'Текст үзгәрде. Бу телнең тавыш пакеты җайланмада юк.', 'Text changed, but this language voice pack is not installed.'))));
    }
    await SoundService.speak(_t('Привет! Давай играть!', 'Сәлам! Әйдә уйныйбыз!', 'Hello! Let us play!'));
  }
  Future<void> _reward() async {
    _stars++; _completed++;
    final p = await SharedPreferences.getInstance();
    await p.setInt('playground_stars', _stars);
    await p.setInt('playground_completed', _completed);
    await p.setInt('stars', (p.getInt('stars') ?? 0) + 1);
    if (!mounted) return;
    setState(() {});
    await SoundService.success();
    await SoundService.speak(_t('Ура! Ты справился!', 'Афәрин! Син булдырдың!', 'Hooray! You did it!'));
  }
  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final games = <_PlayTile>[
      _PlayTile(_t('Весёлая ферма', 'Күңелле ферма', 'Happy farm'), _t('Посади, полей и собери урожай', 'Чәч, су сип һәм уңыш җый', 'Plant, water and harvest'), Icons.agriculture_rounded, const Color(0xFF70B987), _FarmGame(onComplete: _reward, t: _t)),
      _PlayTile(_t('Конструктор слов', 'Сүзләр төзү', 'Word builder'), _t('Собери слово из букв', 'Хәрефләрдән сүз җый', 'Build a word from letters'), Icons.abc_rounded, const Color(0xFF68A9D7), _WordGame(onComplete: _reward, t: _t, level: _wordLevel)),
      _PlayTile(_t('Музыкальная комната', 'Музыка бүлмәсе', 'Music room'), _t('Играй на клавишах и слушай ноты', 'Клавишаларда уйна һәм ноталарны тыңла', 'Tap keys and listen to notes'), Icons.music_note_rounded, const Color(0xFFE7A65D), _MusicGame(t: _t)),
      _PlayTile(_t('Маленькая лаборатория', 'Кечкенә лаборатория', 'Little lab'), _t('Исследуй и сортируй предметы', 'Предметларны өйрән һәм төркемлә', 'Explore and sort objects'), Icons.science_rounded, const Color(0xFF9A88D6), _LabGame(onComplete: _reward, t: _t)),
      _PlayTile(_t('Пазлы Луми', 'Луми пазллары', 'Lumi puzzles'), _t('Найди правильный порядок', 'Дөрес тәртипне тап', 'Find the right order'), Icons.extension_rounded, const Color(0xFFE1849B), _PuzzleGame(onComplete: _reward, t: _t)),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(_t('Мастерская Луми', 'Луми остаханәсе', 'Lumi workshop')), actions: [Padding(padding: const EdgeInsets.only(right: 14), child: Center(child: Text('⭐ $_stars', style: const TextStyle(fontWeight: FontWeight.w900))))]),
      body: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 28), children: [
        SoftCard(accentColor: const Color(0xFF55B9A8), backgroundColor: const Color(0xFFEAF9F5), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_t('Привет, исследователь!', 'Сәлам, эзләнүче!', 'Hello, explorer!'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(_t('Трогай, пробуй, слушай и открывай новое. Здесь нет спешки — учимся играя.', 'Кагыл, сынап кара, тыңла һәм яңалык ач. Ашыгу кирәкми — уйнап өйрәнәбез.', 'Touch, try, listen and discover. No rush — learning is play.')),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: _languages.entries.map((e) => ChoiceChip(label: Text(e.value), selected: _language == e.key, onSelected: (_) => _setLanguage(e.key))).toList()),
        ])),
        const SizedBox(height: 16),
        Text(_t('Выбери мир', 'Дөньяны сайла', 'Choose a world'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        ...games.map((g) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _PlayCard(tile: g))),
        const SizedBox(height: 6),
        Text(_t('Завершено игр: $_completed. Сложность постепенно растёт вместе с твоими успехами.', 'Уеннар тәмамланды: $_completed. Синең уңышларың белән биремнәр дә катлаулана.', 'Games completed: $_completed. Challenges gently grow with your progress.'), textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF6A8090), fontSize: 12)),
      ]),
    );
  }
}
class _PlayTile {
  const _PlayTile(this.title, this.subtitle, this.icon, this.color, this.game);
  final String title, subtitle; final IconData icon; final Color color; final Widget game;
}
class _PlayCard extends StatelessWidget {
  const _PlayCard({required this.tile}); final _PlayTile tile;
  @override
  Widget build(BuildContext context) => SoftCard(
    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tile.game)),
    accentColor: tile.color,
    child: Row(children: [
      Container(width: 56, height: 56, decoration: BoxDecoration(color: tile.color.withValues(alpha: .16), borderRadius: BorderRadius.circular(18)), child: Icon(tile.icon, color: tile.color, size: 32)),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tile.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)), const SizedBox(height: 3), Text(tile.subtitle, style: const TextStyle(color: Color(0xFF687E8E), fontSize: 12))])),
      Icon(Icons.arrow_forward_ios_rounded, color: tile.color, size: 18),
    ]),
  );
}
typedef _Translate = String Function(String, String, String);
class _GameShell extends StatelessWidget {
  const _GameShell({required this.title, required this.instruction, required this.color, required this.child});
  final String title, instruction; final Color color; final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)), body: ListView(padding: const EdgeInsets.all(18), children: [
    SoftCard(accentColor: color, backgroundColor: color.withValues(alpha: .10), child: Text(instruction, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
    const SizedBox(height: 16), child,
  ]));
}
class _FarmGame extends StatefulWidget {
  const _FarmGame({required this.onComplete, required this.t}); final VoidCallback onComplete; final _Translate t;
  @override State<_FarmGame> createState() => _FarmGameState();
}
class _FarmGameState extends State<_FarmGame> {
  int _stage = 0; final _stages = ['🌱', '🌿', '🌻'];
  void _next() {
    if (_stage < 2) { setState(() => _stage++); SoundService.drop(); SoundService.speak(widget.t('Растение растёт!', 'Үсемлек үсә!', 'The plant is growing!')); }
    else { widget.onComplete(); setState(() => _stage = 0); }
  }
  @override Widget build(BuildContext context) => _GameShell(title: widget.t('Весёлая ферма', 'Күңелле ферма', 'Happy farm'), instruction: widget.t('Посади семечко, полей его и собери цветок.', 'Орлык утырт, су сип һәм чәчәкне җый.', 'Plant a seed, water it, then pick the flower.'), color: const Color(0xFF70B987), child: Column(children: [
    GestureDetector(onTap: _next, child: Container(width: double.infinity, padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: const Color(0xFFE9F5D9), borderRadius: BorderRadius.circular(26)), child: Column(children: [
      Text(_stages[_stage], style: const TextStyle(fontSize: 96)),
      Text(_stage == 0 ? widget.t('Посади семечко', 'Орлык утырт', 'Plant a seed') : _stage == 1 ? widget.t('Полей растение', 'Үсемлеккә су сип', 'Water the plant') : widget.t('Урожай готов! Коснись', 'Уңыш әзер! Кагыл', 'Ready to harvest! Tap'), style: const TextStyle(fontWeight: FontWeight.w900)),
    ]))),
    const SizedBox(height: 12), FilledButton.icon(onPressed: _next, icon: const Icon(Icons.touch_app_rounded), label: Text(widget.t('Следующий шаг', 'Киләсе адым', 'Next step'))),
  ]));
}
class _WordGame extends StatefulWidget {
  const _WordGame({required this.onComplete, required this.t, required this.level}); final VoidCallback onComplete; final _Translate t; final int level;
  @override State<_WordGame> createState() => _WordGameState();
}
class _WordGameState extends State<_WordGame> {
  late List<String> _letters;
  final List<String> _answer = [];
  late String _word;
  late int _level;

  @override
  void initState() {
    super.initState();
    _level = widget.level.clamp(1, 5);
    _reset();
  }

  void _reset() {
    const words = ['КОТ', 'МАК', 'ЛИСА', 'КОШКА', 'СОБАКА'];
    _word = words[_level - 1];
    _letters = _word.split('')..shuffle();
    _answer.clear();
  }

  Future<void> _choose(int index) async {
    setState(() => _answer.add(_letters.removeAt(index)));
    if (_answer.join() == _word) {
      _level = await AdaptiveDifficultyService.recordAnswer('word_builder', correct: true);
      if (!mounted) return;
      widget.onComplete();
      setState(_reset);
    } else if (_answer.length == _word.length) {
      _level = await AdaptiveDifficultyService.recordAnswer('word_builder', correct: false);
      if (!mounted) return;
      await SoundService.mistake();
      setState(_reset);
    }
  }
  @override Widget build(BuildContext context) => _GameShell(title: widget.t('Конструктор слов', 'Сүзләр төзү', 'Word builder'), instruction: widget.t('Собери слово «$_word» из букв.', 'Хәрефләрдән «$_word» сүзен җый.', 'Build “$_word” from the letters.'), color: const Color(0xFF68A9D7), child: Column(children: [
    Container(width: double.infinity, padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: const Color(0xFFEAF4FC), borderRadius: BorderRadius.circular(22)), child: Text(_answer.join(' '), textAlign: TextAlign.center, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: 5))),
    const SizedBox(height: 16),
    Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 12, children: List.generate(_letters.length, (i) => SizedBox(width: 68, height: 68, child: FilledButton(onPressed: () => _choose(i), child: Text(_letters[i], style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)))))),
    TextButton(onPressed: () => setState(_reset), child: Text(widget.t('Начать заново', 'Кабат башларга', 'Start again'))),
  ]));
}
class _MusicGame extends StatelessWidget {
  const _MusicGame({required this.t}); final _Translate t;
  static const notes = ['До', 'Ре', 'Ми', 'Фа', 'Соль'];
  @override Widget build(BuildContext context) => _GameShell(title: t('Музыкальная комната', 'Музыка бүлмәсе', 'Music room'), instruction: t('Коснись клавиши. Каждая звучит по-своему!', 'Клавишаларга кагыл. Һәрберсе үзенчә яңгырый!', 'Tap a key. Each one sounds different!'), color: const Color(0xFFE7A65D), child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: List.generate(notes.length, (i) => SizedBox(width: 88, height: 150, child: FilledButton(
    style: FilledButton.styleFrom(backgroundColor: [const Color(0xFFE98B83), const Color(0xFFE8B65F), const Color(0xFF80BFA5), const Color(0xFF78A9D6), const Color(0xFF9B8BD0)][i], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
    onPressed: () { SoundService.tap(); SoundService.speak(t('Нота ' + notes[i], 'Нота ' + notes[i], 'Note ' + ['C', 'D', 'E', 'F', 'G'][i])); },
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.music_note_rounded, size: 32), Text(notes[i], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18))]),
  )))));
}
class _LabGame extends StatefulWidget {
  const _LabGame({required this.onComplete, required this.t}); final VoidCallback onComplete; final _Translate t;
  @override State<_LabGame> createState() => _LabGameState();
}
class _LabGameState extends State<_LabGame> {
  int _found = 0; final _items = const [('🍎', true), ('🥕', true), ('🧸', false), ('🚗', false)];
  @override Widget build(BuildContext context) => _GameShell(title: widget.t('Маленькая лаборатория', 'Кечкенә лаборатория', 'Little lab'), instruction: widget.t('Найди всё, что можно съесть. Коснись предметов!', 'Ашарга яраклы әйберләрне тап. Предметларга кагыл!', 'Find everything that can be eaten. Tap the objects!'), color: const Color(0xFF9A88D6), child: Column(children: [
    Text(widget.t('Найдено: $_found / 2', 'Табылды: $_found / 2', 'Found: $_found / 2'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
    const SizedBox(height: 12),
    Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 12, children: _items.map((item) => SizedBox(width: 125, height: 110, child: FilledButton.tonal(onPressed: () {
      if (item.$2 && _found < 2) { setState(() => _found++); SoundService.success(); if (_found == 2) widget.onComplete(); }
      else if (!item.$2) { SoundService.mistake(); SoundService.speak(widget.t('Подумай ещё. Это не еда.', 'Тагын уйлап кара. Бу ризык түгел.', 'Try again. This is not food.')); }
    }, child: Text(item.$1, style: const TextStyle(fontSize: 44))))).toList()),
    TextButton(onPressed: () => setState(() => _found = 0), child: Text(widget.t('Повторить опыт', 'Тәҗрибәне кабатлау', 'Try again'))),
  ]));
}
class _PuzzleGame extends StatefulWidget {
  const _PuzzleGame({required this.onComplete, required this.t}); final VoidCallback onComplete; final _Translate t;
  @override State<_PuzzleGame> createState() => _PuzzleGameState();
}
class _PuzzleGameState extends State<_PuzzleGame> {
  final _sequence = ['🥚', '🐣', '🐥']; final _options = ['🐥', '🥚', '🐣']; int _step = 0;
  @override Widget build(BuildContext context) => _GameShell(title: widget.t('Пазлы Луми', 'Луми пазллары', 'Lumi puzzles'), instruction: widget.t('Собери историю: что бывает сначала, а что потом?', 'Вакыйганы тәртипкә сал: башта нәрсә, аннары нәрсә?', 'Put the story in order: what happens first?'), color: const Color(0xFFE1849B), child: Column(children: [
    Text(_sequence.take(_step).join('   '), style: const TextStyle(fontSize: 46)),
    const SizedBox(height: 12),
    Wrap(alignment: WrapAlignment.center, spacing: 12, children: _options.map((emoji) => SizedBox(width: 82, height: 82, child: FilledButton.tonal(onPressed: () {
      if (_step < _sequence.length && emoji == _sequence[_step]) { setState(() => _step++); SoundService.drop(); if (_step == _sequence.length) widget.onComplete(); }
      else { SoundService.mistake(); }
    }, child: Text(emoji, style: const TextStyle(fontSize: 38))))).toList()),
    TextButton(onPressed: () => setState(() => _step = 0), child: Text(widget.t('Сначала', 'Баштан', 'Start over'))),
  ]));
}
