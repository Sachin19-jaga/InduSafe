// lib/services/voice_service.dart
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;

  static Future<void> init() async {
    await _tts.setVolume(1.0);
    await _tts.setSpeechRate(0.45);   // 0.45 = natural pace on Android
    await _tts.setPitch(1.0);
    _ready = true;
  }

  static Future<void> speak({
    required List<String> criticals,
    required List<String> warnings,
    required Map<String, String?> issues,
    required String lang,
  }) async {
    if (!_ready) await init();
    await _tts.stop();

    // Map language to BCP-47 code
    String langCode;
    if (lang == 'ta')      langCode = 'ta-IN';
    else if (lang == 'hi') langCode = 'hi-IN';
    else                   langCode = 'en-IN';

    final result = await _tts.setLanguage(langCode);
    // Fallback to English if device doesn't have the language pack
    if (result != 1) await _tts.setLanguage('en-IN');

    // Re-apply rate — some Android TTS engines reset it after setLanguage
    await _tts.setSpeechRate(0.45);

    String msg;
    if (criticals.isNotEmpty) {
      final details = criticals.map((n) {
        final iss = issues[n];
        return iss != null ? '$n. $iss' : n;
      }).join('. ');

      if (lang == 'ta') {
        msg = 'அவசர எச்சரிக்கை! $details. உடனே நடவடிக்கை எடுக்கவும்.';
      } else if (lang == 'hi') {
        msg = 'गंभीर चेतावनी! $details. तुरंत कार्रवाई करें।';
      } else {
        msg = 'Critical alert! $details. Immediate action required.';
      }
    } else if (warnings.isNotEmpty) {
      final details = warnings.join(', ');
      if (lang == 'ta') {
        msg = 'எச்சரிக்கை! $details. விரைவில் சரிபார்க்கவும்.';
      } else if (lang == 'hi') {
        msg = 'चेतावनी! $details. कृपया जल्द जाँचें।';
      } else {
        msg = 'Warning! $details. Please inspect soon.';
      }
    } else {
      if (lang == 'ta') {
        msg = 'அனைத்து இயந்திரங்களும் சாதாரணமாக இயங்குகின்றன.';
      } else if (lang == 'hi') {
        msg = 'सभी मशीनें सामान्य रूप से चल रही हैं।';
      } else {
        msg = 'All machines running normally.';
      }
    }

    await _tts.speak(msg);
  }

  static Future<void> stop() async => _tts.stop();
}
