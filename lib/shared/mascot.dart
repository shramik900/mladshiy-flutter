import 'package:flutter/material.dart';

import 'sound_service.dart';

enum MascotMood { happy, thinking, cheering, gentle }

/// Original vector mascot. It is drawn locally and needs no external assets.
class MladshiyMascot extends StatefulWidget {
  const MladshiyMascot({super.key, this.size = 124, this.mood = MascotMood.gentle, this.animate = true, this.onTap});
  final double size;
  final MascotMood mood;
  final bool animate;
  final VoidCallback? onTap;

  @override
  State<MladshiyMascot> createState() => _MladshiyMascotState();
}

class _MladshiyMascotState extends State<MladshiyMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath;
  MascotMood? _reactionMood;
  int _reactionId = 0;

  MascotMood get _currentMood => _reactionMood ?? widget.mood;

  @override
  void initState() {
    super.initState();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (widget.animate) _breath.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant MladshiyMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _reactionId++;
      _reactionMood = null;
    }
    if (widget.animate && !oldWidget.animate) {
      _breath.repeat(reverse: true);
    } else if (!widget.animate && oldWidget.animate) {
      _breath.stop();
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  double get _moodScale => switch (_currentMood) {
        MascotMood.cheering => 1.07,
        MascotMood.thinking => .97,
        MascotMood.happy => 1.025,
        MascotMood.gentle => 1,
      };

  Future<void> _react() async {
    final nextMood = _currentMood == MascotMood.cheering
        ? MascotMood.thinking
        : MascotMood.cheering;
    final reaction = ++_reactionId;
    if (mounted) setState(() => _reactionMood = nextMood);
    await SoundService.tap();
    if (widget.onTap != null) {
      widget.onTap!();
    } else {
      final message = nextMood == MascotMood.cheering
          ? 'Ура! Я рад тебя видеть. Давай играть!'
          : 'Хочешь подсказку? Давай подумаем вместе.';
      await SoundService.speak(message);
    }
    await Future<void>.delayed(const Duration(milliseconds: 1250));
    if (mounted && reaction == _reactionId) {
      setState(() => _reactionMood = null);
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: switch (_currentMood) {
          MascotMood.cheering => 'Луми радуется правильному ответу',
          MascotMood.thinking => 'Луми думает вместе с тобой',
          MascotMood.happy => 'Луми улыбается',
          MascotMood.gentle => 'Луми, дружелюбный помощник',
        },
        image: true,
        button: true,
        onTap: _react,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _react,
          child: AnimatedBuilder(
          animation: _breath,
          builder: (context, child) {
            final breathScale = widget.animate ? 1 + (_breath.value * .018) : 1;
            return AnimatedScale(
              scale: _moodScale * breathScale,
              duration: const Duration(milliseconds: 320),
              curve: Curves.elasticOut,
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: CustomPaint(
                    key: ValueKey<MascotMood>(_currentMood),
                    painter: _MascotPainter(_currentMood),
                  ),
                ),
              ),
            );
          },
          ),
        ),
      );
}

class _MascotPainter extends CustomPainter {
  const _MascotPainter(this.mood);
  final MascotMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 160;
    canvas.save();
    canvas.scale(scale, scale);
    final shadow = Paint()..color = const Color(0x22334D72);
    canvas.drawOval(const Rect.fromLTWH(28, 137, 104, 13), shadow);
    final body = Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF79D9D0), Color(0xFF37AFAE)]).createShader(const Rect.fromLTWH(18, 20, 124, 125));
    final outline = Paint()..color = const Color(0xFF176D73)..style = PaintingStyle.stroke..strokeWidth = 3;
    final leftEar = Path()..moveTo(43, 53)..quadraticBezierTo(24, 10, 55, 24)..quadraticBezierTo(68, 34, 65, 57)..close();
    final rightEar = Path()..moveTo(96, 55)..quadraticBezierTo(103, 14, 131, 30)..quadraticBezierTo(140, 42, 116, 65)..close();
    canvas.drawPath(leftEar, body); canvas.drawPath(rightEar, body); canvas.drawPath(leftEar, outline); canvas.drawPath(rightEar, outline);
    final innerEar = Paint()..color = const Color(0xFFFFA9A5);
    canvas.drawOval(const Rect.fromLTWH(43, 31, 12, 19), innerEar); canvas.drawOval(const Rect.fromLTWH(112, 36, 12, 18), innerEar);
    canvas.drawOval(const Rect.fromLTWH(22, 38, 116, 105), body); canvas.drawOval(const Rect.fromLTWH(22, 38, 116, 105), outline);
    canvas.drawOval(const Rect.fromLTWH(52, 94, 58, 39), Paint()..color = const Color(0xFFD8FFF3));
    final eye = Paint()..color = const Color(0xFF18364A);
    if (mood == MascotMood.thinking) {
      canvas.drawOval(const Rect.fromLTWH(53, 78, 13, 5), eye); canvas.drawCircle(const Offset(101, 82), 5, eye);
    } else {
      canvas.drawCircle(const Offset(59, 82), 5, eye); canvas.drawCircle(const Offset(101, 82), 5, eye);
    }
    final shine = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(61, 80), 1.6, shine); canvas.drawCircle(const Offset(103, 80), 1.6, shine);
    final cheek = Paint()..color = const Color(0xCCFFA5A0);
    canvas.drawOval(const Rect.fromLTWH(38, 91, 20, 10), cheek); canvas.drawOval(const Rect.fromLTWH(102, 91, 20, 10), cheek);
    final smile = Paint()..color = const Color(0xFF18364A)..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round;
    final smilePath = Path()..moveTo(72, mood == MascotMood.cheering ? 92 : 94)..quadraticBezierTo(80, mood == MascotMood.cheering ? 111 : 104, 89, 94);
    canvas.drawPath(smilePath, smile);
    final star = Paint()..color = mood == MascotMood.cheering ? const Color(0xFFFFB52E) : const Color(0xFFFFC857);
    final starPath = Path()..moveTo(130, 16)..lineTo(134, 25)..lineTo(144, 27)..lineTo(136, 33)..lineTo(138, 43)..lineTo(130, 37)..lineTo(122, 43)..lineTo(124, 33)..lineTo(116, 27)..lineTo(126, 25)..close();
    canvas.drawPath(starPath, star);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) => oldDelegate.mood != mood;
}
