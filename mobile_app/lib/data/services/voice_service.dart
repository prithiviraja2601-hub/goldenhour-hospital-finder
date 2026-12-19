import 'platform_bridge.dart';

/// Wraps native Android speech recognizer with clean fallback when unavailable.
class VoiceService {
  VoiceService({PlatformBridge? bridge}) : _bridge = bridge ?? PlatformBridge();

  final PlatformBridge _bridge;

  Future<String?> captureInjuryTranscript({required String lang}) {
    final locale = lang == 'ta' ? 'ta-IN' : 'en-IN';
    return _bridge.startVoiceRecognition(locale: locale);
  }
}
