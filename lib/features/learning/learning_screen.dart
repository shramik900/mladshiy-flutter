import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/mascot.dart';
import '../../shared/soft_card.dart';
import '../../shared/sound_service.dart';
import '../../shared/app_language.dart';
import '../../shared/adaptive_difficulty.dart';
import '../../shared/speech_answer_button.dart';
import '../../shared/star_reward.dart';
import 'data/learning_content.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key, required this.ageBand, this.subject});

  final AgeBand ageBand;
  final String? subject;

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  late final List<LearningActivity> _items;
  int _index = 0;
  int? _selected;
  bool _answered = false;
  bool _soundEnabled = true;
  bool _earnedStarThisAnswer = false;
  int _mistakesForItem = 0;
  int _difficultyLevel = 1;

  @override
  void initState() {
    super.initState();
    _items = activitiesFor(widget.ageBand)
        .where((item) => widget.subject == null || item.subject == widget.subject)
        .toList();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _soundEnabled = prefs.getBool('sound_enabled') ?? true);
  }

  Future<void> _speak(String text, {String? recordingAsset}) async {
    if (_soundEnabled) {
      await SoundService.speak(text, recordingAsset: recordingAsset);
    }
  }

  Future<void> _answer(int value) async {
    if (_answered) return;
    setState(() {
      _selected = value;
      _answered = true;
    });

    final item = _items[_index];
    final correct = value == item.correctIndex;
    if (!correct) _mistakesForItem++;
    _difficultyLevel = await AdaptiveDifficultyService.recordAnswer('lesson_' + item.subject, correct: correct);
    var earnedStar = false;
    if (correct) {
      final prefs = await SharedPreferences.getInstance();
      final key = 'done_${item.id}';
      if (!(prefs.getBool(key) ?? false)) {
        await prefs.setBool(key, true);
        await prefs.setInt('stars', (prefs.getInt('stars') ?? 0) + 1);
        earnedStar = true;
        final now = DateTime.now();
        final stamp = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        final starKey = 'daily_${stamp}_stars';
        await prefs.setInt(starKey, (prefs.getInt(starKey) ?? 0) + 1);
      }
      final now = DateTime.now();
      final day = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final dailyKey = 'daily_${day}_lessons';
      await prefs.setInt(dailyKey, (prefs.getInt(dailyKey) ?? 0) + 1);
    }
    if (mounted) setState(() => _earnedStarThisAnswer = earnedStar);
    if (correct) {
      await SoundService.success();
    } else {
      await SoundService.mistake();
    }
    await _speak(correct
        ? '${context.tr('Ура, правильно!')} ${context.tr(item.explanation)}'
        : _mistakesForItem == 1
            ? '${context.tr('Хорошая попытка. Послушай подсказку.')} ${context.tr(item.explanation)}'
            : '${context.tr('Не спеши. Давай попробуем ещё раз вместе.')} ${context.tr(item.explanation)}');
  }

  void _next() {
    if (_index + 1 >= _items.length) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _answered = false;
      _earnedStarThisAnswer = false;
      _mistakesForItem = 0;
    });
  }

  void _tryAgain() {
    setState(() {
      _selected = null;
      _answered = false;
      _earnedStarThisAnswer = false;
    });
    _speak(context.tr('Попробуй ещё раз. Ты справишься!'));
  }

  @override
  void dispose() {
    SoundService.stopSpeech();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('Занятие'))),
        body: Center(child: Text(context.tr('Скоро здесь появятся новые задания!'))),
      );
    }

    final item = _items[_index];
    final isCorrect = _selected == item.correctIndex;
    final isYounger = widget.ageBand == AgeBand.threeToFour;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(item.subject)),
        actions: [
          IconButton(
            tooltip: context.tr(_soundEnabled ? 'Выключить звук' : 'Включить звук'),
            onPressed: () async {
              final next = !_soundEnabled;
              setState(() => _soundEnabled = next);
              await SoundService.setEnabled(next);
            },
            icon: Icon(_soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded),
          ),
          IconButton(
            tooltip: context.tr('Послушать задание'),
            onPressed: () => _speak('${item.title}. ${item.prompt}', recordingAsset: '${item.id}.mp3'),
            icon: const Icon(Icons.record_voice_over_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: (_index + 1) / _items.length,
                          minHeight: 11,
                          backgroundColor: const Color(0xFFE1EAF5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_index + 1}/${_items.length}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    MladshiyMascot(
                      size: isYounger ? 84 : 72,
                      mood: !_answered ? MascotMood.thinking : (isCorrect ? MascotMood.cheering : MascotMood.gentle),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr(item.title),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF24445B),
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Clay3DCard(
                  padding: EdgeInsets.all(isYounger ? 24 : 20),
                  backgroundColor: const Color(0xFFE5F8F5),
                  accentColor: const Color(0xFF55B8AD),
                  child: Column(
                    children: [
                      Text(item.emoji, style: TextStyle(fontSize: isYounger ? 42 : 34)),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onLongPress: () => _speak('${context.tr(item.title)}. ${context.tr(item.prompt)}', recordingAsset: '${item.id}.mp3'),
                        child: Text(
                          context.tr(item.prompt),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.3,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  context.tr('Выбери ответ'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                ...List.generate(item.options.length, (i) {
                  final chosen = _selected == i;
                  final right = i == item.correctIndex;
                  final showRight = _answered && right;
                  final showWrong = _answered && chosen && !right;
                  final fill = showRight
                      ? const Color(0xFFE0F5E5)
                      : showWrong
                          ? const Color(0xFFFFE9E5)
                          : Colors.white;
                  final border = showRight
                      ? const Color(0xFF55B879)
                      : showWrong
                          ? const Color(0xFFE58A7C)
                          : const Color(0xFFDCE6F0);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Semantics(
                      button: true,
                      selected: chosen,
                      label: 'Вариант ${i + 1}: ${item.options[i]}',
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        decoration: BoxDecoration(
                          color: fill,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: border, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: border.withValues(alpha: _answered ? .08 : .16),
                              blurRadius: _answered ? 5 : 0,
                              offset: Offset(0, _answered ? 2 : 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: _answered ? null : () => _answer(i),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 17,
                                vertical: isYounger ? 20 : 16,
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 17,
                                    backgroundColor: showRight
                                        ? const Color(0xFF55B879)
                                        : showWrong
                                            ? const Color(0xFFE58A7C)
                                            : const Color(0xFFEAF1FA),
                                    child: showRight
                                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                                        : showWrong
                                            ? const Icon(Icons.close, color: Colors.white, size: 20)
                                            : Text(
                                                '${i + 1}',
                                                style: const TextStyle(
                                                  color: Color(0xFF456579),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      context.tr(item.options[i]),
                                      style: TextStyle(
                                        fontSize: isYounger ? 21 : 19,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (showRight)
                                    const Icon(Icons.star_rounded, color: Color(0xFFE8AE35)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                if (!_answered) ...[
                  SpeechAnswerButton(options: item.options.map((option) => context.tr(option)).toList(), onAnswer: _answer),
                  const SizedBox(height: 8),
                  Text(context.tr('Сложность') + ': $_difficultyLevel / 5', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                ],
                if (_answered) ...[
                  if (_earnedStarThisAnswer) ...[
                    const SizedBox(height: 8),
                    const Center(child: StarReward()),
                  ],
                  const SizedBox(height: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: isCorrect ? const Color(0xFFE5F6E9) : const Color(0xFFFFF3E2),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isCorrect ? const Color(0xFFB9E4C4) : const Color(0xFFFFD8A7),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isCorrect ? '⭐' : '💛', style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${context.tr(isCorrect ? 'Здорово!' : 'Ничего страшного!')} ${context.tr(item.explanation)}',
                            style: const TextStyle(fontSize: 16, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (!isCorrect) ...[
                    OutlinedButton.icon(
                      onPressed: _tryAgain,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(context.tr('Попробовать ещё раз')),
                    ),
                    const SizedBox(height: 8),
                  ],
                  FilledButton.icon(
                    onPressed: _next,
                    icon: Icon(_index + 1 >= _items.length ? Icons.check_rounded : Icons.arrow_forward_rounded),
                    label: Text(context.tr(_index + 1 >= _items.length ? 'Завершить занятие' : 'Следующее задание')),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
