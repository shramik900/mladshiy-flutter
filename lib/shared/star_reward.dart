import 'package:flutter/material.dart';

/// Small celebratory reward that can be reused by lessons and mini-games.
class StarReward extends StatelessWidget {
  const StarReward({super.key, this.label = 'Звёздочка получена!'});

  final String label;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: .55, end: 1),
        duration: const Duration(milliseconds: 520),
        curve: Curves.elasticOut,
        builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
        child: Semantics(
          liveRegion: true,
          label: label,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3C7),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE9BD54)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFE2A51D), size: 25),
                const SizedBox(width: 7),
                Text(label, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF705300))),
              ],
            ),
          ),
        ),
      );
}
