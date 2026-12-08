import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A tactile clay-style surface with a soft highlight and a raised lower edge.
class SoftCard extends StatefulWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.semanticLabel,
    this.backgroundColor = Colors.white,
    this.accentColor,
    this.radius = 26,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = widget.accentColor ?? scheme.primary;
    final radius = BorderRadius.circular(widget.radius);

    return AnimatedSlide(
      offset: Offset(0, _pressed ? .012 : 0),
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOutCubic,
      child: Semantics(
        button: widget.onTap != null,
        label: widget.semanticLabel,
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
