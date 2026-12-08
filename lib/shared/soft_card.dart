import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A tactile clay-style surface with a soft highlight and a raised lower edge.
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

  Future<void> _handleTap() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {
      // Haptics are optional on devices that do not support them.
    }
    widget.onTap?.call();
  }

  Future<void> _handleLongPress() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {
      // Haptics are optional on devices that do not support them.
    }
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
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              if (!_pressed)
                BoxShadow(
                  color: accent.withValues(alpha: .16),
                  blurRadius: 0,
                  offset: const Offset(0, 5),
                ),
              BoxShadow(
                color: const Color(0xFF29435B).withValues(alpha: _pressed ? .035 : .075),
                blurRadius: _pressed ? 5 : 15,
                offset: Offset(0, _pressed ? 1 : 7),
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
                    Color.lerp(widget.backgroundColor, Colors.white, .34)!,
                    widget.backgroundColor,
                  ],
                ),
                borderRadius: radius,
                border: Border.all(
                  color: _pressed ? accent.withValues(alpha: .55) : scheme.outlineVariant,
                  width: 1.2,
                ),
              ),
              child: InkWell(
                borderRadius: radius,
                onTap: widget.onTap == null ? null : _handleTap,
                onLongPress: widget.onLongPress == null ? null : _handleLongPress,
                onHighlightChanged: _setPressed,
                child: Stack(
                  children: [
                    Positioned(
                      top: 1,
                      left: 18,
                      right: 18,
                      child: IgnorePointer(
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .8),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    Padding(padding: widget.padding, child: widget.child),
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
              Color.lerp(widget.color, Colors.white, .24)!,
              widget.color,
            ],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: .72), width: 1.4),
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: .42),
              blurRadius: 0,
              offset: Offset(0, _pressed ? 1 : 6),
            ),
            BoxShadow(
              color: const Color(0x1C29435B),
              blurRadius: _pressed ? 4 : 12,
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
