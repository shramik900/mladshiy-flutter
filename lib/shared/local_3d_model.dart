import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';

/// Offline GLB viewer. Keep the illustrated fallback visible until the model
/// has actually loaded; never expose the viewer's indefinite loading spinner.
class Local3DModel extends StatefulWidget {
  const Local3DModel({
    super.key,
    required this.assetPath,
    required this.fallback,
    this.enabled = true,
    this.interactive = false,
    this.autoAnimate = true,
    this.animationName = 'idle',
    this.rotationSpeed = 7,
  });

  final String assetPath;
  final Widget fallback;
  final bool enabled;
  final bool interactive;
  final bool autoAnimate;
  final String? animationName;
  final int rotationSpeed;

  @override
  State<Local3DModel> createState() => _Local3DModelState();

  static String? chooseAnimation(List<String> available, String? preferred) {
    if (available.isEmpty) return null;
    if (preferred != null && preferred.isNotEmpty) {
      for (final name in available) {
        final normalized = name.toLowerCase();
        final target = preferred.toLowerCase();
        if (normalized == target || normalized.endsWith('|$target')) {
          return name;
        }
      }
      for (final name in available) {
        if (name.toLowerCase().contains(preferred.toLowerCase())) return name;
      }
    }
    for (final name in available) {
      if (name.toLowerCase().contains('idle')) return name;
    }
    return available.first;
  }
}

class _Local3DModelState extends State<Local3DModel> {
  final Flutter3DController _controller = Flutter3DController();
  bool _loaded = false;
  bool _failed = false;
  Timer? _loadTimeout;

  @override
  void initState() {
    super.initState();
    _startLoadTimeout();
  }

  void _startLoadTimeout() {
    _loadTimeout?.cancel();
    if (!widget.enabled) return;
    _loadTimeout = Timer(const Duration(seconds: 12), () {
      if (!mounted || _loaded || _failed) return;
      setState(() => _failed = true);
    });
  }

  @override
  void dispose() {
    _loadTimeout?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant Local3DModel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath ||
        oldWidget.enabled != widget.enabled) {
      _loaded = false;
      _failed = false;
      _startLoadTimeout();
    }
    if (_loaded &&
        widget.autoAnimate &&
        oldWidget.animationName != widget.animationName) {
      unawaited(_playPreferredAnimation());
    }
  }

  Future<void> _playPreferredAnimation() async {
    try {
      final animations = await _controller.getAvailableAnimations();
      final selected =
          Local3DModel.chooseAnimation(animations, widget.animationName);
      if (selected != null) {
        _controller.playAnimation(animationName: selected);
      }
    } catch (_) {
      // A static model is preferable to an artificial continuous spin.
    }
  }

  void _onLoad(String modelAddress) {
    _loadTimeout?.cancel();
    if (!mounted) return;
    setState(() => _loaded = true);
    if (widget.autoAnimate) unawaited(_playPreferredAnimation());
  }

  void _onError(String error) {
    _loadTimeout?.cancel();
    if (mounted) setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _failed) return widget.fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.fallback,
          IgnorePointer(
            ignoring: !_loaded || !widget.interactive,
            child: Opacity(
              opacity: _loaded ? 1 : 0,
              child: Flutter3DViewer(
                src: widget.assetPath,
                controller: _controller,
                activeGestureInterceptor: widget.interactive,
                enableTouch: widget.interactive,
                progressBarColor: Colors.transparent,
                onLoad: _onLoad,
                onError: _onError,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
