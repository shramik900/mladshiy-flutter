import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Loads a local illustration and shows a designed fallback when it is absent.
class AssetIllustration extends StatelessWidget {
  const AssetIllustration({
    super.key,
    required this.assetPath,
    required this.fallback,
    this.width,
    this.height,
    this.backgroundColor = const Color(0xFFE7F7F5),
    this.radius = 24,
  });

  final String assetPath;
  final Widget fallback;
  final double? width;
  final double? height;
  final Color backgroundColor;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(backgroundColor, Colors.white, .4)!, backgroundColor],
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image.asset(
            assetPath,
            width: width,
            height: height,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => fallback,
          ),
        ),
      );
}

/// Loads a Lottie JSON animation from assets/animations with a local fallback.
class LottieIllustration extends StatelessWidget {
  const LottieIllustration({
    super.key,
    required this.assetPath,
    required this.fallback,
    this.width,
    this.height,
    this.repeat = true,
  });

  final String assetPath;
  final Widget fallback;
  final double? width;
  final double? height;
  final bool repeat;

  @override
  Widget build(BuildContext context) => Lottie.asset(
        assetPath,
        width: width,
        height: height,
        fit: BoxFit.contain,
        repeat: repeat,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
}
