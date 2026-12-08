import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/parent_gate.dart';
import '../../shared/sound_service.dart';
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
  bool _calm = false;
  int _minutes = 30;
  bool _loaded = false;

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _name.text = p.getString('child_name') ?? 'Малыш';
      _age = AgeBandLabel.fromStorage(p.getString('age_band'));
      _sound = p.getBool('sound_enabled') ?? true;
      _calm = p.getBool('calm_mode') ?? false;
      _minutes = (p.getInt('daily_minutes') ?? 30).clamp(10, 120).toInt();
      _loaded = true;
    });
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('child_name', _name.text.trim().isEmpty ? 'Малыш' : _name.text.trim());
    await p.setString('age_band', _age.storageValue);
    await p.setBool('sound_enabled', _sound);
    await SoundService.setEnabled(_sound);
    await p.setBool('calm_mode', _calm);
    await p.setInt('daily_minutes', _minutes);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Настройки сохранены')));
  }

  @override
  void dispose() { _name.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки семьи')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('Профиль ребёнка', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        TextField(controller: _name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Имя ребёнка', hintText: 'Как зовут малыша?')),
        const SizedBox(height: 22),
        Text('Возрастная группа', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        RadioListTile<AgeBand>(value: AgeBand.threeToFour, groupValue: _age, onChanged: (v) => setState(() => _age = v!), title: const Text('3–4 года'), subtitle: const Text('Первые звуки, счёт до 3, цвета и простые формы')),
        RadioListTile<AgeBand>(value: AgeBand.fiveToSix, groupValue: _age, onChanged: (v) => setState(() => _age = v!), title: const Text('5–6 лет'), subtitle: const Text('Звуки в словах, счёт, закономерности и простые задачи')),
        const Divider(height: 28),
        SwitchListTile(value: _sound, onChanged: (v) async { setState(() => _sound = v); await SoundService.setEnabled(v); }, title: const Text('Звук и озвучка'), subtitle: const Text('Голосовые подсказки и системные звуковые эффекты')),
        SwitchListTile(value: _calm, onChanged: (v) => setState(() => _calm = v), title: const Text('Спокойный режим'), subtitle: const Text('Уменьшает отвлекающие эффекты (часть анимаций остаётся)')),
        const SizedBox(height: 12),
        Text('Рекомендуемое время занятий: $_minutes минут в день', style: Theme.of(context).textTheme.titleMedium),
        Slider(value: _minutes.toDouble(), min: 10, max: 120, divisions: 11, label: '$_minutes мин', onChanged: (v) => setState(() => _minutes = v.round())),
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_rounded), label: const Text('Сохранить настройки')),
        const SizedBox(height: 12),
        const Text('Лимит — семейная рекомендация. Приложение не блокирует Android и не ограничивает системное время экрана.', style: TextStyle(color: Colors.black54)),
      ]),
    );
  }
}
