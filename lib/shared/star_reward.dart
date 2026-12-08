import 'package:flutter/material.dart';

/// A small, animated reward badge used after successful activities.
class StarReward extends StatelessWidget {
  const StarReward({super.key, this.label = 'Звёздочка получена!'});

  final String label;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: .55, end: 1),
        duration: const Duration(milliseconds: 560),
        curve: Curves.elasticOut,
        builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
        child: Semantics(
          liveRegion: true,
          label: label,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFF8D9), Color(0xFFFFE69A)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFEBC45B), width: 1.3),
              boxShadow: const [
                BoxShadow(color: Color(0x33C18A20), blurRadius: 0, offset: Offset(0, 4)),
                BoxShadow(color: Color(0x18C18A20), blurRadius: 12, offset: Offset(0, 7)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFE3A51D), size: 28),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF705300),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
