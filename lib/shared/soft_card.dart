import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A tactile clay-style surface with layered highlights, a fine surface grain
/// and a raised lower edge. Shared by lesson, game and parent "window" panels.
class SoftCard extends StatefulWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.backgroundColor = Colors.white,
    this.accentColor,
    this.radius = 26,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final Color backgroundColor;
  final Color? accentColor;
  final double radius;

  @override
  State<SoftCard> createState() => _SoftCardState();
}

class _SoftCardState extends State<SoftCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _handleTap() {
    unawaited(HapticFeedback.selectionClick().catchError((_) {}));
    widget.onTap?.call();
  }

  void _handleLongPress() {
    unawaited(HapticFeedback.lightImpact().catchError((_) {}));
    widget.onLongPress?.call();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = widget.accentColor ?? scheme.primary;
    final radius = BorderRadius.circular(widget.radius);
    final interactive = widget.onTap != null || widget.onLongPress != null;

    return AnimatedSlide(
      offset: Offset(0, _pressed ? .012 : 0),
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOutCubic,
      child: Semantics(
        button: interactive,
        label: widget.semanticLabel,
        onTap: widget.onTap == null ? null : _handleTap,
        onLongPress: widget.onLongPress == null ? null : _handleLongPress,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              if (!_pressed)
                BoxShadow(
                  color: accent.withValues(alpha: .20),
                  blurRadius: 0,
                  offset: const Offset(0, 5),
                ),
              BoxShadow(
                color: const Color(0xFF29435B).withValues(alpha: _pressed ? .035 : .09),
                blurRadius: _pressed ? 5 : 17,
                offset: Offset(0, _pressed ? 1 : 8),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            child: Ink(
              decoration: BoxDecoration(
                color: widget.backgroundColor,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(widget.backgroundColor, Colors.white, .46)!,
                    widget.backgroundColor,
                    Color.lerp(widget.backgroundColor, accent, .035)!,
                  ],
                  stops: const [0, .58, 1],
                ),
                borderRadius: radius,
                border: Border.all(
                  color: _pressed ? accent.withValues(alpha: .62) : scheme.outlineVariant,
                  width: _pressed ? 1.5 : 1.2,
                ),
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _SoftGrainPainter(color: accent),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 18,
                      right: 18,
                      child: IgnorePointer(
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .92),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: .55),
                                blurRadius: 7,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      width: 110,
                      height: 72,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: Alignment.topRight,
                              radius: 1.15,
                              colors: [
                                Colors.white.withValues(alpha: .34),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        borderRadius: radius,
                        onTap: widget.onTap == null ? null : _handleTap,
                        onLongPress: widget.onLongPress == null ? null : _handleLongPress,
                        onHighlightChanged: _setPressed,
                        child: Padding(
                          padding: widget.padding,
                          child: widget.child,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: radius,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: _pressed ? .38 : .68),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SoftGrainPainter extends CustomPainter {
  const _SoftGrainPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: .035);
    for (double y = 18; y < size.height; y += 30) {
      for (double x = 16 + (y % 2 == 0 ? 0 : 14); x < size.width; x += 30) {
        canvas.drawCircle(Offset(x, y), 1.05, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SoftGrainPainter oldDelegate) => oldDelegate.color != color;
}

/// Public name for the raised, glossy card style used across the app.
class Clay3DCard extends SoftCard {
  const Clay3DCard({
    super.key,
    required super.child,
    super.padding = const EdgeInsets.all(18),
    super.onTap,
    super.onLongPress,
    super.semanticLabel,
    super.backgroundColor = Colors.white,
    super.accentColor,
    super.radius = 26,
  });
}

/// Large tactile action button with a visible lower edge and a press response.
class ClayButton extends StatefulWidget {
  const ClayButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = const Color(0xFF35AFA5),
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final bool expanded;

  @override
  State<ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<ClayButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    final button = GestureDetector(
      onTapDown: widget.onPressed == null ? null : (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: widget.onPressed == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              HapticFeedback.selectionClick();
              widget.onPressed?.call();
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(widget.color, Colors.white, .30)!,
              widget.color,
              Color.lerp(widget.color, Colors.black, .035)!,
            ],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: .78), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: .44),
              blurRadius: 0,
              offset: Offset(0, _pressed ? 1 : 6),
            ),
            BoxShadow(
              color: const Color(0x1C29435B),
              blurRadius: _pressed ? 4 : 13,
              offset: Offset(0, _pressed ? 2 : 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: Colors.white, size: 23),
              const SizedBox(width: 9),
            ],
            Text(
              widget.label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
    return widget.expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
