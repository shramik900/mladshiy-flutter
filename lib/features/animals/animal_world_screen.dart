import 'package:flutter/material.dart';

import '../../shared/local_3d_model.dart';
import '../../shared/sound_service.dart';
import '../../shared/app_language.dart';
import '../learning/data/learning_content.dart';

class AnimalWorldScreen extends StatefulWidget {
  const AnimalWorldScreen({
    super.key,
    required this.ageBand,
    this.enable3D = false,
  });

  final AgeBand ageBand;
  final bool enable3D;

  @override
  State<AnimalWorldScreen> createState() => _AnimalWorldScreenState();
}

class _AnimalWorldScreenState extends State<AnimalWorldScreen> {
  int _selectedIndex = 0;
  String _animalAnimation = 'AnimalArmature|Idle';

  static const _animals = <_Animal>[
    _Animal(
      name: 'Альпака',
      emoji: '🦙',
      model: 'assets/animals/quaternius/alpaca.glb',
      simpleFact: 'У альпаки мягкая и пушистая шерсть.',
      curiousFact: 'Альпаки живут в горах Южной Америки. Их густая шерсть помогает переносить прохладную погоду.',
    ),
    _Animal(
      name: 'Корова',
      emoji: '🐄',
      model: 'assets/animals/quaternius/cow.glb',
      simpleFact: 'Корова ест траву и даёт молоко.',
      curiousFact: 'У коровы четыре желудочных отдела. Она пережёвывает пищу несколько раз.',
    ),
    _Animal(
      name: 'Лиса',
      emoji: '🦊',
      model: 'assets/animals/quaternius/fox.glb',
      simpleFact: 'У лисы пушистый хвост и острые ушки.',
      curiousFact: 'Лиса хорошо слышит и может находить мелких животных под снегом.',
    ),
    _Animal(
      name: 'Хаски',
      emoji: '🐕',
      model: 'assets/animals/quaternius/husky.glb',
      simpleFact: 'Хаски — сильная и дружелюбная собака.',
      curiousFact: 'Хаски приспособлены к холоду. Раньше эти собаки помогали людям перевозить грузы по снегу.',
    ),
    _Animal(
      name: 'Олень',
      emoji: '🦌',
      model: 'assets/animals/quaternius/deer.glb',
      simpleFact: 'У многих оленей есть ветвистые рога.',
      curiousFact: 'Олени — травоядные животные. Некоторые виды каждый год сбрасывают и отращивают новые рога.',
    ),
  ];

  _Animal get _selected => _animals[_selectedIndex];

  String get _fact => widget.ageBand == AgeBand.threeToFour
      ? _selected.simpleFact
      : _selected.curiousFact;

  Future<void> _speakSelected(BuildContext context) async {
    await SoundService.speak('${context.tr(_selected.name)}. ${context.tr(_fact)}');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('Животные Луми'))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            Text(
              context.tr('Давай знакомиться с животными!'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('Выбери друга, рассмотри его и послушай интересный факт.'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            Container(
              height: 250,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFDDF7F0), Color(0xFFE6EEFF)],
                ),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFFD4E7E8)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 18,
                    bottom: 14,
                    child: Icon(
                      Icons.grass_rounded,
                      size: 62,
                      color: const Color(0xFF66B78A).withValues(alpha: .55),
                    ),
                  ),
                  Positioned(
                    right: 18,
                    bottom: 14,
                    child: Icon(
                      Icons.grass_rounded,
                      size: 62,
                      color: const Color(0xFF66B78A).withValues(alpha: .55),
                    ),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Local3DModel(
                        key: ValueKey(_selected.model),
                        assetPath: _selected.model,
                        enabled: widget.enable3D,
                        interactive: true,
                        rotationSpeed: 4,
                        animationName: _animalAnimation,
                        fallback: Center(
                          child: Text(
                            _selected.emoji,
                            style: const TextStyle(fontSize: 112),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              context.tr(_selected.name),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE0EAF0)),
              ),
              child: Text(
                context.tr(_fact),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => _speakSelected(context),
              icon: const Icon(Icons.volume_up_rounded),
              label: Text(context.tr('Послушать Луми')),
            ),
            const SizedBox(height: 18),
            Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
              ChoiceChip(label: Text(context.tr('Отдыхает')), selected: _animalAnimation.endsWith('Idle'), onSelected: (_) => setState(() => _animalAnimation = 'AnimalArmature|Idle')),
              ChoiceChip(label: Text(context.tr('Идёт')), selected: _animalAnimation.endsWith('Walk'), onSelected: (_) => setState(() => _animalAnimation = 'AnimalArmature|Walk')),
              ChoiceChip(label: Text(context.tr('Ест')), selected: _animalAnimation.endsWith('Eating'), onSelected: (_) => setState(() => _animalAnimation = 'AnimalArmature|Eating')),
            ]),
            const SizedBox(height: 12),
            Text(
              context.tr('Выбери животное'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              alignment: WrapAlignment.center,
              children: List.generate(_animals.length, (index) {
                final animal = _animals[index];
                return ChoiceChip(
                  selected: index == _selectedIndex,
                  avatar: Text(animal.emoji),
                  label: Text(context.tr(animal.name)),
                  onSelected: (_) {
                    setState(() { _selectedIndex = index; _animalAnimation = 'AnimalArmature|Idle'; });
                    SoundService.tap();
                  },
                );
              }),
            ),
          ],
        ),
      );
}

class _Animal {
  const _Animal({
    required this.name,
    required this.emoji,
    required this.model,
    required this.simpleFact,
    required this.curiousFact,
  });

  final String name;
  final String emoji;
  final String model;
  final String simpleFact;
  final String curiousFact;
}
