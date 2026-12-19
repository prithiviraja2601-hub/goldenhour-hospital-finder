import 'package:flutter/services.dart';

/// Bridges native dialer, SMS, Google Maps, WhatsApp, GPS, voice, and storage directory.
class PlatformBridge {
  static const MethodChannel _channel = MethodChannel('com.goldenhour/platform');

  Future<bool> launchExternalUrl(String url) async {
    try {
      final result = await _channel.invokeMethod<bool>('launchUrl', {'url': url});
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<String?> getAppDataDir() async {
    try {
      return await _channel.invokeMethod<String>('getAppDataDir');
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, double>?> getNativeLocation() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('getCurrentLocation');
      if (raw == null) return null;
      final lat = (raw['lat'] as num?)?.toDouble();
      final lng = (raw['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) return null;
      return {'lat': lat, 'lng': lng};
    } catch (_) {
      return null;
    }
  }

  Future<String?> startVoiceRecognition({String locale = 'en-IN'}) async {
    try {
      return await _channel.invokeMethod<String>(
        'startVoiceRecognition',
        {'locale': locale},
      );
    } catch (_) {
      return null;
    }
  }
}
