import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/parent_gate.dart';
import '../../shared/sound_service.dart';
import '../../shared/soft_card.dart';
import '../../shared/app_language.dart';
import '../learning/data/learning_content.dart';

class ParentsScreen extends StatelessWidget {
  const ParentsScreen({super.key});

  @override
  Widget build(BuildContext context) => const ParentGate(child: _ParentsSettingsScreen());
}

class _ParentsSettingsScreen extends StatefulWidget {
  const _ParentsSettingsScreen();

  @override
  State<_ParentsSettingsScreen> createState() => _ParentsSettingsScreenState();
}

class _ParentsSettingsScreenState extends State<_ParentsSettingsScreen> {
  final _name = TextEditingController();
  AgeBand _age = AgeBand.threeToFour;
  bool _sound = true;
  bool _reading = true;
  bool _calm = false;
  bool _hideGames = false;
  String _language = 'ru';
  bool _voiceLocaleAvailable = true;
  int _minutes = 30;
  double _volume = 1;
  double _speechRate = .42;
  String _voiceName = '';
  List<Map<String, String>> _voices = [];
  bool _loaded = false;
  int _todaySeconds = 0;
  int _todayLessons = 0;
  int _todayGames = 0;
  int _todayStars = 0;
  Timer? _restTimer;
  int _restSeconds = 20 * 60;
  bool _restRunning = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final savedVoice = p.getString('speech_voice_name') ?? '';
    final now = DateTime.now();
    final day = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (!mounted) return;
    setState(() {
      _name.text = p.getString('child_name') ?? 'Малыш';
      _age = AgeBandLabel.fromStorage(p.getString('age_band'));
      _sound = p.getBool('sound_enabled') ?? true;
      _reading = p.getBool('reading_enabled') ?? true;
      _calm = p.getBool('calm_mode') ?? false;
      _hideGames = p.getBool('hide_games') ?? false;
      _language = p.getString('app_language') ?? 'ru';
      _minutes = (p.getInt('daily_minutes') ?? 30).clamp(10, 120).toInt();
      _volume = p.getDouble('sound_volume') ?? 1;
      _speechRate = p.getDouble('speech_rate') ?? .42;
      _voiceName = savedVoice;
      _todaySeconds = p.getInt('daily_${day}_seconds') ?? 0;
      _todayLessons = p.getInt('daily_${day}_lessons') ?? 0;
      _todayGames = p.getInt('daily_${day}_games') ?? 0;
      _todayStars = p.getInt('daily_${day}_stars') ?? 0;
      _loaded = true;
    });
    _voiceLocaleAvailable = await SoundService.setLanguage(_language);
    await _loadAvailableVoices(savedVoice);
    if (mounted) setState(() {});
  }

  Future<void> _loadAvailableVoices(String savedVoice) async {
    final voices = await SoundService.availableVoicesFor(_language);
    if (!mounted) return;
    setState(() {
      _voices = voices;
      _voiceName = voices.any((voice) => voice['name'] == savedVoice) ? savedVoice : '';
    });
  }

  Future<void> _selectLanguage(String code) async {
    setState(() { _language = code; _voiceName = ''; _voices = []; });
    await AppLanguage.setLanguage(code);
    _voiceLocaleAvailable = await SoundService.setLanguage(code);
    await _loadAvailableVoices('');
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('child_name', _name.text.trim().isEmpty ? 'Малыш' : _name.text.trim());
    await p.setString('age_band', _age.storageValue);
    await p.setBool('sound_enabled', _sound);
    await p.setBool('reading_enabled', _reading);
    await p.setBool('calm_mode', _calm);
    await p.setBool('hide_games', _hideGames);
    await p.setString('app_language', _language);
    await SoundService.setLanguage(_language);
    await p.setInt('daily_minutes', _minutes);
    await SoundService.setEnabled(_sound);
    await SoundService.setReadingEnabled(_reading);
    await SoundService.setVolume(_volume);
    await SoundService.setSpeechRate(_speechRate);
    await SoundService.setVoice(_voiceName.isEmpty ? null : _voiceName);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Настройки сохранены'))),
      );
    }
  }

  Future<void> _previewVoice() async {
    await SoundService.setVolume(_volume);
    await SoundService.setSpeechRate(_speechRate);
    await SoundService.setVoice(_voiceName.isEmpty ? null : _voiceName);
    await SoundService.speak('Привет! Давай учиться и играть вместе.');
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    return hours > 0 ? '${hours} ч ${minutes} мин' : '${minutes} мин';
  }

  String get _restTimeLabel {
    final minutes = (_restSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_restSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _startRestTimer() {
    if (_restRunning || _restSeconds == 0) return;
    setState(() => _restRunning = true);
    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_restSeconds <= 1) {
        timer.cancel();
        setState(() {
          _restSeconds = 0;
          _restRunning = false;
        });
        _finishRestTimer();
      } else {
        setState(() => _restSeconds--);
      }
    });
  }

  void _pauseRestTimer() {
    _restTimer?.cancel();
    setState(() => _restRunning = false);
  }

  void _resetRestTimer() {
    _restTimer?.cancel();
    setState(() {
      _restRunning = false;
      _restSeconds = 20 * 60;
    });
  }

  Future<void> _finishRestTimer() async {
    await SoundService.success();
    await SoundService.speak('Ты отлично потрудился! Пора немного отдохнуть, попить воды и подвигаться.');
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.spa_rounded, color: Color(0xFF55B89D), size: 42),
        title: const Text('Время отдохнуть'),
        content: const Text('Ты отлично потрудился! Сделай небольшой перерыв, попей воды и потянись.'),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Хорошо'))],
      ),
    );
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Настройки семьи'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          _sectionTitle(context, 'Сегодня в приложении'),
          const SizedBox(height: 10),
          SoftCard(
            accentColor: const Color(0xFF59B9A6),
            backgroundColor: const Color(0xFFF0FBF8),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _statValue(Icons.timer_rounded, _formatDuration(_todaySeconds), 'Время в приложении')),
                    Expanded(child: _statValue(Icons.menu_book_rounded, '$_todayLessons', 'Заданий')),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(child: _statValue(Icons.sports_esports_rounded, '$_todayGames', 'Игры')),
                    Expanded(child: _statValue(Icons.star_rounded, '$_todayStars', 'Звёзды')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(context, 'Мягкий таймер отдыха'),
          const SizedBox(height: 10),
          SoftCard(
            accentColor: const Color(0xFF8A83D8),
            backgroundColor: const Color(0xFFF4F1FF),
            child: Column(
              children: [
                const Text('Напоминание о небольшом перерыве', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(_restTimeLabel, style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Color(0xFF51468F))),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: FilledButton.icon(onPressed: _restRunning ? _pauseRestTimer : _startRestTimer, icon: Icon(_restRunning ? Icons.pause_rounded : Icons.play_arrow_rounded), label: Text(_restRunning ? 'Пауза' : 'Старт'))),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(onPressed: _resetRestTimer, tooltip: 'Сбросить таймер', icon: const Icon(Icons.refresh_rounded)),
                  ],
                ),
                const SizedBox(height: 6),
                const Text('По окончании Луми мягко напомнит сделать перерыв.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF6A6688), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle(context, 'Профиль ребёнка'),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Имя ребёнка',
              hintText: 'Как зовут малыша?',
              prefixIcon: Icon(Icons.face_rounded),
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle(context, 'Язык приложения'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final entry in const [('ru', 'Русский'), ('tt', 'Татарча'), ('en', 'English')])
              ChoiceChip(label: Text(context.tr(entry.$2)), selected: _language == entry.$1, onSelected: (_) => _selectLanguage(entry.$1)),
          ]),
          if (!_voiceLocaleAvailable)
            Padding(padding: const EdgeInsets.only(top: 6), child: Text(context.tr('Текст переведён. Для озвучки установи голосовой пакет выбранного языка в настройках Android.'), style: Theme.of(context).textTheme.bodySmall)),
          const SizedBox(height: 18),
          _sectionTitle(context, 'Возрастная группа'),
          const SizedBox(height: 8),
          _ageOption(
            value: AgeBand.threeToFour,
            title: '3–4 года',
            subtitle: 'Первые звуки, счёт до 3, цвета и простые формы',
          ),
          _ageOption(
            value: AgeBand.fiveToSix,
            title: '5–6 лет',
            subtitle: 'Звуки в словах, счёт, закономерности и простые задачи',
          ),
          const SizedBox(height: 18),
          _sectionTitle(context, 'Звук и голос Луми'),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            tileColor: Colors.white,
            value: _sound,
            onChanged: (value) async {
              setState(() => _sound = value);
              await SoundService.setEnabled(value);
            },
            title: const Text('Звук и озвучка', style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('Голосовые подсказки и игровые звуки'),
          ),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            tileColor: Colors.white,
            value: _reading,
            onChanged: (value) async {
              setState(() => _reading = value);
              await SoundService.setReadingEnabled(value);
            },
            title: const Text('Читать задания вслух', style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('Можно отключить речь, оставив игровые звуки'),
          ),
          const SizedBox(height: 12),
          _settingPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.volume_up_rounded, color: Color(0xFF35AFA5)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Громкость: ${(_volume * 100).round()}%',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _volume,
                  min: 0,
                  max: 1,
                  divisions: 10,
                  label: '${(_volume * 100).round()}%',
                  onChanged: (value) => setState(() => _volume = value),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.record_voice_over_rounded, color: Color(0xFF8271D5)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Темп речи: ${_speechRate < .39 ? 'медленный' : _speechRate > .5 ? 'быстрый' : 'обычный'}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _speechRate,
                  min: .25,
                  max: .65,
                  divisions: 8,
                  onChanged: (value) => setState(() => _speechRate = value),
                ),
                if (_voices.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _voiceName,
                    decoration: const InputDecoration(
                      labelText: 'Русский голос устройства',
                      prefixIcon: Icon(Icons.voice_chat_rounded),
                    ),
                    items: [
                      const DropdownMenuItem(value: '', child: Text('Голос по умолчанию')),
                      ..._voices.map(
                        (voice) => DropdownMenuItem(
                          value: voice['name'] ?? '',
                          child: Text(voice['name'] ?? 'Русский голос'),
                        ),
                      ),
                    ],
                    onChanged: (value) => setState(() => _voiceName = value ?? ''),
                  ),
                ] else
                  const Text(
                    'Используется русский голос, установленный в Android. Дополнительные голоса можно установить в настройках устройства.',
                    style: TextStyle(color: Color(0xFF62778A)),
                  ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _sound ? _previewVoice : null,
                  icon: const Icon(Icons.play_circle_outline_rounded),
                  label: const Text('Послушать голос'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(context, 'Комфорт занятий'),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            tileColor: Colors.white,
            value: _calm,
            onChanged: (value) => setState(() => _calm = value),
            title: const Text('Спокойный режим', style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('Уменьшает отвлекающие эффекты'),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            tileColor: Colors.white,
            value: _hideGames,
            onChanged: (value) => setState(() => _hideGames = value),
            title: const Text('Скрыть игровые разделы', style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('Оставить занятия и обучение, убрать свободные мини-игры с главного экрана'),
          ),
          const SizedBox(height: 12),
          _settingPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Рекомендуемое время занятий: $_minutes минут в день',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Slider(
                  value: _minutes.toDouble(),
                  min: 10,
                  max: 120,
                  divisions: 11,
                  label: '$_minutes мин',
                  onChanged: (value) => setState(() => _minutes = value.round()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Сохранить настройки'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Лимит — семейная рекомендация. Приложение не блокирует Android и не ограничивает системное время экрана.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _statValue(IconData icon, String value, String label) => Column(
        children: [
          Icon(icon, color: const Color(0xFF4EA99B), size: 24),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Color(0xFF657D8C))),
        ],
      );

  Widget _sectionTitle(BuildContext context, String title) => Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
      );

  Widget _ageOption({
    required AgeBand value,
    required String title,
    required String subtitle,
  }) {
    final selected = _age == value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? const Color(0xFFE7F8F5) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: RadioListTile<AgeBand>(
          value: value,
          groupValue: _age,
          onChanged: (next) {
            if (next != null) setState(() => _age = next);
          },
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(subtitle),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
    );
  }

  Widget _settingPanel({required Widget child}) => SoftCard(
        padding: const EdgeInsets.all(16),
        accentColor: const Color(0xFF8DAFD4),
        child: child,
      );
}
