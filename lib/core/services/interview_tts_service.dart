import 'package:flutter_tts/flutter_tts.dart';

import '../error/app_exception.dart';

/// Reads interview lines with the phone's own speech engine.
class InterviewTtsService {
  InterviewTtsService();

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _ensureReady() async {
    if (_ready) return;
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(_rate);
    try {
      final english = await _tts.isLanguageAvailable('en-US');
      final short = await _tts.isLanguageAvailable('en');
      if (english == true) {
        await _tts.setLanguage('en-US');
      } else if (short == true) {
        await _tts.setLanguage('en');
      } else if (english == false && short == false) {
        _ready = true;
        throw const UnknownException(
          'This phone has no English speech voice. Install one in system settings, then try again.',
        );
      } else {
        await _tts.setLanguage('en-US');
      }
    } catch (e) {
      if (e is UnknownException) rethrow;
      _ready = true;
      throw const UnknownException(
        'Speech did not start. Check the volume and the phone\'s text-to-speech voice.',
      );
    }
    _ready = true;
  }

  Future<void> speak(String text) async {
    final line = text.trim();
    if (line.isEmpty) return;
    await _ensureReady();
    await _tts.stop();
    await _tts.setSpeechRate(_rate);
    final first = await _tts.speak(line);
    if (first == 0 || first == false) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await _tts.speak(line);
    }
  }

  Future<void> setSlower(bool slower) async {
    _rate = slower ? 0.32 : 0.45;
    await _tts.setSpeechRate(_rate);
  }

  double _rate = 0.45;

  Future<void> stop() => _tts.stop();

  /// Called when speech finishes, is cancelled, or errors (chat's Listen
  /// button uses it to flip back from "Stop").
  void onDone(void Function() callback) {
    _tts.setCompletionHandler(callback);
    _tts.setCancelHandler(callback);
    _tts.setErrorHandler((_) => callback());
  }

  Future<void> dispose() => _tts.stop();
}
