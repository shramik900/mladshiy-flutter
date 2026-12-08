import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-local speech and feedback. Missing optional audio never blocks play.
class SoundService {
  SoundService._();

  static final FlutterTts _tts = FlutterTts();
  static final AudioPlayer _effects = AudioPlayer();
  static final AudioPlayer _voicePlayer = AudioPlayer();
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

  /// Speech can be disabled independently from click and reward sound effects.
  static Future<bool> get readingEnabled async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getBool('reading_enabled') ?? true;
    } catch (_) {
      return true;
    }
  }

  static Future<void> setReadingEnabled(bool value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool('reading_enabled', value);
    } catch (_) {}
    if (!value) await stopSpeech();
  }

  static Future<double> get volume async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getDouble('sound_volume') ?? 1;
    } catch (_) {
      return 1;
    }
  }

  static Future<double> get speechRate async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getDouble('speech_rate') ?? .42;
    } catch (_) {
      return .42;
    }
  }

  static Future<String?> get selectedVoiceName async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.getString('speech_voice_name');
    } catch (_) {
      return null;
    }
  }

  static Future<void> setEnabled(bool value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool('sound_enabled', value);
    } catch (_) {}
    if (!value) {
      await stopSpeech();
      try {
        await _effects.stop();
      } catch (_) {
        // Effects are optional and may not be initialized yet.
      }
    }
  }

  static Future<void> setVolume(double value) async {
    final safeValue = value.clamp(0.0, 1.0).toDouble();
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setDouble('sound_volume', safeValue);
    } catch (_) {}
    try {
      await _effects.setVolume(safeValue);
      if (_speechConfigured) await _tts.setVolume(safeValue);
    } catch (_) {}
  }

  static Future<void> setSpeechRate(double value) async {
    final safeValue = value.clamp(.25, .65).toDouble();
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setDouble('speech_rate', safeValue);
    } catch (_) {}
    try {
      if (_speechConfigured) await _tts.setSpeechRate(safeValue);
    } catch (_) {}
  }

  static Future<List<Map<String, String>>> availableRussianVoices() => availableVoicesFor('ru');

  static Future<List<Map<String, String>>> availableVoicesFor(String languageCode) async {
    await _configureSpeech();
    try {
      final rawVoices = await _tts.getVoices;
      if (rawVoices is! List) return [];
      return rawVoices
          .whereType<Map<dynamic, dynamic>>()
          .map((voice) => voice.map((key, value) => MapEntry('$key', '$value')))
          .where((voice) => (voice['locale'] ?? '').toLowerCase().startsWith(languageCode.toLowerCase()))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> setVoice(String? name) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (name == null || name.isEmpty) {
        await preferences.remove('speech_voice_name');
      } else {
        await preferences.setString('speech_voice_name', name);
      }
    } catch (_) {}
    await _applySelectedVoice();
  }

  static Future<void> _applySelectedVoice() async {
    try {
      final name = await selectedVoiceName;
      if (name == null || name.isEmpty) return;
      final preferences = await SharedPreferences.getInstance();
      final language = preferences.getString('speech_language') ?? 'ru';
      final voices = await availableVoicesFor(language);
      for (final voice in voices) {
        if (voice['name'] == name) {
          await _tts.setVoice({
            'name': voice['name'] ?? '',
            'locale': voice['locale'] ?? 'ru-RU',
          });
          break;
        }
      }
    } catch (_) {}
  }

  /// Selects the device TTS locale for child-facing prompts.
  static Future<bool> setLanguage(String languageCode) async {
    const locales = {'ru': 'ru-RU', 'tt': 'tt-RU', 'en': 'en-US'};
    final locale = locales[languageCode] ?? 'ru-RU';
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('speech_language', languageCode);
    } catch (_) {}
    await _configureSpeech();
    try {
      final rawLanguages = await _tts.getLanguages;
      if (rawLanguages is List) {
        final installed = rawLanguages.any((value) =>
            value.toString().toLowerCase().startsWith(languageCode.toLowerCase()));
        if (!installed) {
          try { await _tts.setLanguage('ru-RU'); } catch (_) {}
          return false;
        }
      }
      await _tts.setLanguage(locale);
      await _tts.setSpeechRate(await speechRate);
      await _tts.setVolume(await volume);
      _speechConfigured = true;
      return true;
    } catch (_) {
      try { await _tts.setLanguage('ru-RU'); } catch (_) {}
      return false;
    }
  }

  static Future<void> _configureSpeech() async {
    if (_speechConfigured) return;
    _configureFuture ??= () async {
      try {
        final preferences = await SharedPreferences.getInstance();
        final language = preferences.getString('speech_language') ?? 'ru';
        const locales = {'ru': 'ru-RU', 'tt': 'tt-RU', 'en': 'en-US'};
        try {
          await _tts.setLanguage(locales[language] ?? 'ru-RU');
        } catch (_) {
          await _tts.setLanguage('ru-RU');
        }
        await _tts.setSpeechRate(await speechRate);
        await _tts.setVolume(await volume);
        _speechConfigured = true;
        await _applySelectedVoice();
      } catch (_) {
        // Device may not have a compatible speech engine or Russian voice.
      }
    }();
    await _configureFuture;
  }

  static Future<void> speak(
    String text, {
    double? rate,
    String? recordingAsset,
  }) async {
    if (text.trim().isEmpty || !await enabled || !await readingEnabled) return;
    // Stop the previous phrase so rapid taps never stack voices on top of each other.
    await stopSpeech();
    if (recordingAsset != null && recordingAsset.isNotEmpty) {
      try {
        await rootBundle.load('assets/voice/$recordingAsset');
        await _voicePlayer.setVolume(await volume);
        await _voicePlayer.play(AssetSource('voice/$recordingAsset'));
        return;
      } catch (_) {
        // Missing or unreadable recording falls through to Russian device TTS.
      }
    }
    await _configureSpeech();
    if (!_speechConfigured) return;
    try {
      await _tts.stop();
      await _tts.setSpeechRate((rate ?? await speechRate).clamp(.25, .65).toDouble());
      await _tts.speak(text);
    } catch (_) {
      // Visible text remains available when the device has no Russian TTS.
    }
  }

  /// Plays an optional file from assets/sfx. Missing files safely fall back.
  static Future<void> playEffect(String assetPath) async {
    if (assetPath.trim().isEmpty || !await enabled) return;
    try {
      await rootBundle.load('assets/$assetPath');
      await _effects.setVolume(await volume);
      await _effects.play(AssetSource(assetPath));
    } catch (_) {
      // The app remains fully usable before optional sound files are added.
    }
  }

  static Future<void> stopSpeech() async {
    try {
      await _tts.stop();
    } catch (_) {
      // The platform TTS engine may not be ready.
    }
    try {
      await _voicePlayer.stop();
    } catch (_) {
      // The optional voice player may not have been initialized.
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
    await playEffect('sfx/click.mp3');
  }

  static Future<void> success() async {
    if (!await enabled) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
    try {
      await SystemSound.play(SystemSoundType.alert);
    } catch (_) {}
    await playEffect('sfx/success.mp3');
  }

  static Future<void> drop() async {
    if (!await enabled) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
    await playEffect('sfx/drop.mp3');
  }

  static Future<void> mistake() async {
    if (!await enabled) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
    await playEffect('sfx/pluck.mp3');
  }
}
