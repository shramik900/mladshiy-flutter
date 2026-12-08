import 'package:flutter/material.dart';

/// Local CC0 3D-rendered WebP illustration presented in a softly bevelled frame.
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
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .25),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(accentColor, Colors.white, .58)!,
              accentColor,
              Color.lerp(accentColor, Colors.black, .04)!,
            ],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: .86), width: 1.5),
          boxShadow: [
            BoxShadow(color: accentColor.withValues(alpha: .28), blurRadius: 0, offset: const Offset(0, 4)),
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
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) => _fallback(),
        loadingBuilder: (context, child, progress) => progress == null ? child : _fallback(),
      );
    } else {
      image = _fallback();
    }

    final radius = BorderRadius.circular(size * .27);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .055),
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(accentColor, Colors.white, .82)!,
            Color.lerp(accentColor, Colors.white, .38)!,
            Color.lerp(accentColor, Colors.black, .035)!,
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: .94), width: 1.5),
        boxShadow: [
          BoxShadow(color: accentColor.withValues(alpha: .23), blurRadius: 0, offset: const Offset(0, 4)),
          BoxShadow(color: const Color(0x1829435B), blurRadius: 10, offset: const Offset(0, 6)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * .22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(accentColor, Colors.white, .58)!,
                    Color.lerp(accentColor, Colors.white, .16)!,
                  ],
                ),
              ),
            ),
            Padding(padding: EdgeInsets.all(size * .025), child: image),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: size * .18,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.white.withValues(alpha: .44), Colors.white.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
