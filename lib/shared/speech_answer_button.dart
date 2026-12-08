import 'dart:async';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'app_language.dart';

class SpeechAnswerMatcher {
  static String normalize(String value) => value.toLowerCase().replaceAll(
        RegExp(r'[^a-zа-яёәөүҗңһ0-9]', caseSensitive: false),
        '',
      );

  static int? matchIndex(List<String> options, String transcript) {
    final normalized = normalize(transcript);
    if (normalized.isEmpty) return null;
    for (var index = 0; index < options.length; index++) {
      if (normalize(options[index]) == normalized) return index;
    }
    return null;
  }
}

/// Explicit short push-to-talk. The microphone is never active in the background.
class SpeechAnswerButton extends StatefulWidget {
  const SpeechAnswerButton({super.key, required this.options, required this.onAnswer});
  final List<String> options;
  final ValueChanged<int> onAnswer;

  @override
  State<SpeechAnswerButton> createState() => _SpeechAnswerButtonState();
}

class _SpeechAnswerButtonState extends State<SpeechAnswerButton> {
  final SpeechToText _speech = SpeechToText();
  bool _listening = false;
  String _transcript = '';
  String? _message;

  Future<void> _toggleListening() async {
    if (_speech.isListening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    setState(() { _message = null; _transcript = ''; });
    final available = await _speech.initialize();
    if (!mounted) return;
    if (!available) {
      setState(() => _message = context.tr('Распознавание речи недоступно. Проверь разрешение на микрофон.'));
      return;
    }
    final languageCode = AppLanguage.locale.value.languageCode;
    final locales = await _speech.locales();
    String? localeId;
    for (final locale in locales) {
      if (locale.localeId.toLowerCase().startsWith(languageCode)) {
        localeId = locale.localeId;
        break;
      }
    }
    if (localeId == null) {
      setState(() => _message = context.tr('Для выбранного языка нет пакета распознавания речи на устройстве.'));
      return;
    }
    await _speech.listen(
      onResult: _onResult,
      localeId: localeId,
      listenFor: const Duration(seconds: 6),
      pauseFor: const Duration(seconds: 2),
      partialResults: true,
      cancelOnError: true,
    );
    if (mounted) setState(() => _listening = _speech.isListening);
  }

  void _onResult(SpeechRecognitionResult result) {
    if (!mounted) return;
    setState(() => _transcript = result.recognizedWords);
    if (!result.finalResult) return;
    final answer = SpeechAnswerMatcher.matchIndex(widget.options, result.recognizedWords);
    if (answer != null) {
      unawaited(_speech.stop());
      setState(() => _listening = false);
      widget.onAnswer(answer);
    } else {
      setState(() {
        _listening = false;
        _message = context.tr('Я услышал, но не смог выбрать вариант. Попробуй сказать его ещё раз.');
      });
    }
  }

  @override
  void dispose() {
    unawaited(_speech.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: _toggleListening,
            icon: Icon(_listening ? Icons.stop_circle_rounded : Icons.mic_rounded),
            label: Text(_listening ? context.tr('Слушаю…') : context.tr('Скажи ответ')),
          ),
          if (_transcript.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 6), child: Text(_transcript, textAlign: TextAlign.center)),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(_message!, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
        ],
      );
}
