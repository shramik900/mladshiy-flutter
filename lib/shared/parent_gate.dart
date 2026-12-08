import 'dart:math';

import 'package:flutter/material.dart';

/// A lightweight arithmetic barrier against accidental child access.
/// It is intentionally not presented as secure authentication.
class ParentGate extends StatefulWidget {
  const ParentGate({super.key, required this.child});

  final Widget child;

  @override
  State<ParentGate> createState() => _ParentGateState();
}

class _ParentGateState extends State<ParentGate> {
  final TextEditingController _answer = TextEditingController();
  late final int _first;
  late final int _second;
  bool _unlocked = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    final random = Random.secure();
    _first = random.nextInt(7) + 2;
    _second = random.nextInt(8) + 1;
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _check() {
    if (int.tryParse(_answer.text.trim()) == _first + _second) {
      setState(() {
        _unlocked = true;
        _error = false;
      });
    } else {
      setState(() {
        _error = true;
        _answer.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_unlocked) return widget.child;

    return Scaffold(
      appBar: AppBar(title: const Text('Проверка для взрослых')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              Icon(Icons.family_restroom_rounded, size: 64, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                'Этот раздел для родителей',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Text('Решите пример, чтобы продолжить.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 20),
              Text(
                'Сколько будет $_first + $_second?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _answer,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _check(),
                decoration: InputDecoration(
                  labelText: 'Ответ',
                  errorText: _error ? 'Ответ неверный. Попробуйте ещё раз.' : null,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(onPressed: _check, child: const Text('Продолжить')),
              const SizedBox(height: 10),
              const Text(
                'Это простая защита от случайного входа ребёнка, а не надёжная аутентификация.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
