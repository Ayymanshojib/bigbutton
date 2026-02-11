import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../constants/app_constants.dart';

/// Service for handling audio feedback, vibration, and text-to-speech
class AudioService {
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static final FlutterTts _flutterTts = FlutterTts();
  static bool _soundEnabled = true;
  static bool _vibrationEnabled = true;
  static bool _speakNumbersEnabled = true;
  static String _language = 'en-US';

  /// Initialize audio service
  static Future<void> initialize() async {
    // Configure TTS
    await _flutterTts.setLanguage(_language);
    await _flutterTts.setSpeechRate(0.5); // Slower speech for elderly
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  static void updateSettings({
    required bool soundEnabled,
    required bool vibrationEnabled,
    required bool speakNumbersEnabled,
    required String language,
  }) {
    _soundEnabled = soundEnabled;
    _vibrationEnabled = vibrationEnabled;
    _speakNumbersEnabled = speakNumbersEnabled;

    if (_language != language) {
      _language = language;
      _flutterTts.setLanguage(_language);
    }
  }

  /// Play button click sound with vibration
  static Future<void> playButtonClick({bool vibrate = true}) async {
    try {
      // Play button sound (you'll need to add this sound file)
      if (_soundEnabled) {
        await _audioPlayer.play(AssetSource('sounds/button_click.mp3'));
      }
    } catch (e) {
      // If sound file not found, continue silently
      print('Button click sound not found: $e');
    }

    // Vibrate if enabled
    if (_vibrationEnabled && vibrate && await Vibration.hasVibrator() == true) {
      await Vibration.vibrate(
        duration: AppConstants.shortVibration.inMilliseconds,
      );
    }
  }

  /// Play long vibration for SOS or important actions
  static Future<void> playLongVibration() async {
    if (_vibrationEnabled && await Vibration.hasVibrator() == true) {
      await Vibration.vibrate(
        duration: AppConstants.longVibration.inMilliseconds,
      );
    }
  }

  /// Speak text aloud using text-to-speech
  static Future<void> speak(String text) async {
    try {
      await _flutterTts.speak(text);
    } catch (e) {
      print('TTS error: $e');
    }
  }

  /// Stop any ongoing speech
  static Future<void> stopSpeaking() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      print('TTS stop error: $e');
    }
  }

  /// Speak a number (for dialer)
  static Future<void> speakNumber(String number) async {
    if (!_speakNumbersEnabled) return;

    // Convert number to spoken words
    String spokenText = _numberToWords(number);
    await speak(spokenText);
  }

  /// Convert single digit to spoken word
  static String _numberToWords(String number) {
    switch (number) {
      case '0':
        return 'Zero';
      case '1':
        return 'One';
      case '2':
        return 'Two';
      case '3':
        return 'Three';
      case '4':
        return 'Four';
      case '5':
        return 'Five';
      case '6':
        return 'Six';
      case '7':
        return 'Seven';
      case '8':
        return 'Eight';
      case '9':
        return 'Nine';
      case '*':
        return 'Star';
      case '#':
        return 'Hash';
      default:
        return number;
    }
  }

  /// Dispose resources
  static void dispose() {
    _audioPlayer.dispose();
    _flutterTts.stop();
  }
}
