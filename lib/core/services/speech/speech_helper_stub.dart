import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:skinai_bangladesh/core/constants/api_endpoints.dart';
import 'package:skinai_bangladesh/core/network/dio_client.dart';

class WebSpeechRecognizer {
  static const _channel = MethodChannel('com.skinaibangladesh/speech');

  bool get isSupported => Platform.isIOS;

  String _activeLangCode = 'bn-BD';
  void Function(String transcript)? _onResult;
  void Function(String error)? _onError;
  void Function()? _onEnd;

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

    _activeLangCode = languageCode;
    _onResult = onResult;
    _onError = onError;
    _onEnd = onEnd;

    _channel.invokeMethod('startAudioRecord').catchError((Object e) {
      _onError?.call(e.toString());
      _onEnd?.call();
      return null;
    });
  }

  Future<void> stop() async {
    if (!Platform.isIOS) return;
    try {
      final bytes = await _channel.invokeMethod<Uint8List>('stopAudioRecord');
      if (bytes == null || bytes.isEmpty) {
        _onEnd?.call();
        return;
      }

      final dio = createDioClient();
      final formData = FormData.fromMap({
        'language': _activeLangCode,
        'audio': MultipartFile.fromBytes(
          bytes,
          filename: 'voice.m4a',
        ),
      });

      final resp = await dio.post<Map<String, dynamic>>(
        ApiEndpoints.transcribe,
        data: formData,
      );
      final text = resp.data?['text']?.toString().trim() ?? '';
      if (text.isNotEmpty) {
        _onResult?.call(text);
      }
    } catch (e) {
      _onError?.call(e.toString());
    } finally {
      _onEnd?.call();
    }
  }
}
