import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/config/app_config.dart';

final dioClientProvider = Provider<Dio>((ref) {
  return createDioClient();
});

/// Creates the centralized [Dio] client for SkinAI Bangladesh.
///
/// Logs request method, path, and status code in debug mode only.
/// Never logs request bodies (images) or sensitive medical payloads.
Dio createDioClient({String? baseUrl}) {
  final effectiveUrl = baseUrl ?? AppConfig.apiBaseUrl;
  final dio = Dio(
    BaseOptions(
      baseUrl: effectiveUrl,
      connectTimeout: AppConfig.apiTimeout,
      sendTimeout: AppConfig.apiTimeout,
      receiveTimeout: AppConfig.apiTimeout,
      headers: const {
        'Accept': 'application/json',
      },
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          debugPrint('[HTTP] --> ${options.method} ${options.path}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          debugPrint(
            '[HTTP] <-- ${response.statusCode} ${response.requestOptions.path}',
          );
          handler.next(response);
        },
        onError: (error, handler) {
          debugPrint(
            '[HTTP] ERR ${error.response?.statusCode ?? error.type.name} '
            '${error.requestOptions.path}',
          );
          handler.next(error);
        },
      ),
    );
  }

  return dio;
}
