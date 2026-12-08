import 'package:flutter/material.dart';

/// Local CC0 3D-rendered WebP illustration with a dimensional Flutter fallback.
class Remote3DArt extends StatelessWidget {
  const Remote3DArt({
    super.key,
    this.assetPath,
    this.url,
    required this.fallbackIcon,
    this.size = 76,
    this.accentColor = const Color(0xFF72BFB3),
  });

  final String? assetPath;
  final String? url;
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
  Widget build(BuildContext context) {
    final path = assetPath;
    final imageUrl = url;
    final Widget image;
    if (path != null && path.isNotEmpty) {
      image = Image.asset(
        path,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) => _fallback(),
      );
    } else if (imageUrl != null && imageUrl.isNotEmpty) {
      image = Image.network(
        imageUrl,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => _fallback(),
        loadingBuilder: (context, child, progress) => progress == null ? child : _fallback(),
      );
    } else {
      image = _fallback();
    }
    return SizedBox(width: size, height: size, child: image);
  }
}
