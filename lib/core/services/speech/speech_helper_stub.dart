import 'dart:io';

import 'package:flutter/services.dart';

class WebSpeechRecognizer {
  static const _channel = MethodChannel('com.skinaibangladesh/speech');

  bool get isSupported => Platform.isIOS;

  void start({
    required String languageCode,
    required void Function(String transcript) onResult,
    required void Function(String error) onError,
    required void Function() onEnd,
  }) {
    if (!Platform.isIOS) {
      onError('unsupported');
      return;
    }

    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onSpeechResult':
          final text = (call.arguments as Map?)?['transcript']?.toString() ?? '';
          if (text.isNotEmpty) {
            onResult(text);
          }
          break;
        case 'onSpeechError':
          final err = (call.arguments as Map?)?['error']?.toString() ?? 'speech_error';
          onError(err);
          break;
        case 'onSpeechEnd':
          onEnd();
          break;
      }
    });

    _channel.invokeMethod('startSpeech', {'languageCode': languageCode}).catchError(
      (Object e) {
        onError(e.toString());
        return null;
      },
    );
  }

  void stop() {
    if (!Platform.isIOS) return;
    _channel.invokeMethod('stopSpeech').catchError((_) => null);
  }
}
