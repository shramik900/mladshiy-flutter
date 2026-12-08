import 'package:flutter/material.dart';

/// Real 3D-rendered CC0 illustrations from 3dicons.co.
/// Network images are optional: every use has a dimensional local fallback.
class Remote3DArt extends StatelessWidget {
  const Remote3DArt({
    super.key,
    required this.url,
    required this.fallbackIcon,
    this.size = 76,
    this.accentColor = const Color(0xFF72BFB3),
  });

  final String url;
  final IconData fallbackIcon;
  final double size;
  final Color accentColor;

  Widget _fallback() => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .28),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(accentColor, Colors.white, .55)!,
              accentColor,
            ],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: .8), width: 1.5),
          boxShadow: [
            BoxShadow(color: accentColor.withValues(alpha: .25), blurRadius: 0, offset: const Offset(0, 5)),
            BoxShadow(color: accentColor.withValues(alpha: .16), blurRadius: 14, offset: const Offset(0, 8)),
          ],
        ),
        child: Icon(fallbackIcon, color: Colors.white, size: size * .48),
      );

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Image.network(
          url,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : _fallback(),
          errorBuilder: (context, error, stackTrace) => _fallback(),
        ),
      );
}
