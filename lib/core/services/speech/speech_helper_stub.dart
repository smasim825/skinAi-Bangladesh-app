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

    _channel.invokeMethod('startAudioRecord').catchError((Object _) {
      final isBn = _activeLangCode.startsWith('bn');
      _onError?.call(
        isBn
            ? 'মাইক্রোফোনের অনুমতি দেওয়া হয়নি বা রেকর্ডিং শুরু করা যায়নি।'
            : 'Microphone permission was denied or recording could not start.',
      );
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
          contentType: DioMediaType('audio', 'mp4'),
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
    } on DioException catch (e) {
      final isBn = _activeLangCode.startsWith('bn');
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        _onError?.call(
          isBn
              ? 'ভয়েস ট্রান্সক্রিপশনের জন্য ইন্টারনেট প্রয়োজন। নিচে লক্ষণ লিখতে পারেন।'
              : 'Voice transcription requires internet. You can type your symptoms below.',
        );
      } else {
        _onError?.call(
          isBn
              ? 'ভয়েস বোঝা যায়নি। অনুগ্রহ করে ৩ সেকেন্ড স্পষ্টভাবে বলুন অথবা নিচে লিখুন।'
              : 'Could not transcribe audio. Please speak clearly for 3+ seconds or type below.',
        );
      }
    } catch (_) {
      final isBn = _activeLangCode.startsWith('bn');
      _onError?.call(
        isBn
            ? 'ভয়েস রেকর্ডিং ব্যর্থ হয়েছে। নিচে লক্ষণ লিখতে পারেন।'
            : 'Voice recording failed. You can type your symptoms below.',
      );
    } finally {
      _onEnd?.call();
    }
  }
}
