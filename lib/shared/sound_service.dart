import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-local feedback. Missing audio assets, system sounds or TTS never
/// prevent the child from completing an activity.
class SoundService {
  SoundService._();

  static final FlutterTts _tts = FlutterTts();
  static bool _speechConfigured = false;
  static Future<void>? _configureFuture;

  static Future<bool> get enabled async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getBool('sound_enabled') ?? true;
    } catch (_) {
      return true;
    }
  }

  static Future<void> setEnabled(bool value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool('sound_enabled', value);
    } catch (_) {
      // Sound is optional; settings storage failure must not block navigation.
    }
    if (!value) await stopSpeech();
  }

  static Future<void> _configureSpeech() async {
    if (_speechConfigured) return;
    _configureFuture ??= () async {
      try {
        await _tts.setLanguage('ru-RU');
        await _tts.setSpeechRate(.42);
        await _tts.setVolume(1);
        _speechConfigured = true;
      } catch (_) {
        // Device may not have a compatible speech engine or Russian voice.
      }
    }();
    await _configureFuture;
  }

  static Future<void> speak(String text, {double rate = .42}) async {
    if (text.trim().isEmpty || !await enabled) return;
    await _configureSpeech();
    if (!_speechConfigured) return;
    try {
      await _tts.stop();
      await _tts.setSpeechRate(rate.clamp(.25, .65).toDouble());
      await _tts.speak(text);
    } catch (_) {
      // Visual text remains the primary instruction if TTS is unavailable.
    }
  }

  static Future<void> stopSpeech() async {
    try {
      await _tts.stop();
    } catch (_) {
      // No-op fallback for unsupported TTS engines.
    }
  }

  static Future<void> tap() async {
    if (!await enabled) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  static Future<void> success() async {
    if (!await enabled) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
    try {
      await SystemSound.play(SystemSoundType.alert);
    } catch (_) {}
  }

  static Future<void> mistake() async {
    if (!await enabled) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }
}
