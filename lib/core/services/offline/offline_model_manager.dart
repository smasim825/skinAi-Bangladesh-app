import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skinai_bangladesh/core/constants/api_endpoints.dart';
import 'package:skinai_bangladesh/core/network/dio_client.dart';

enum ScreeningMode { online, offline }

class OfflineModelState {
  const OfflineModelState({
    this.mode = ScreeningMode.online,
    this.isDownloaded = false,
    this.isDownloading = false,
    this.downloadProgress = 0.0,
    this.modelPath,
    this.sizeBytes = 0,
    this.errorMessageEn,
    this.errorMessageBn,
  });

  final ScreeningMode mode;
  final bool isDownloaded;
  final bool isDownloading;
  final double downloadProgress;
  final String? modelPath;
  final int sizeBytes;
  final String? errorMessageEn;
  final String? errorMessageBn;

  bool get canUseOffline => isDownloaded && modelPath != null;

  String get formattedSizeMb {
    if (sizeBytes <= 0) return '0 MB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  OfflineModelState copyWith({
    ScreeningMode? mode,
    bool? isDownloaded,
    bool? isDownloading,
    double? downloadProgress,
    String? modelPath,
    bool clearModelPath = false,
    int? sizeBytes,
    String? errorMessageEn,
    String? errorMessageBn,
    bool clearError = false,
  }) {
    return OfflineModelState(
      mode: mode ?? this.mode,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      isDownloading: isDownloading ?? this.isDownloading,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      modelPath: clearModelPath ? null : (modelPath ?? this.modelPath),
      sizeBytes: sizeBytes ?? this.sizeBytes,
      errorMessageEn:
          clearError ? null : (errorMessageEn ?? this.errorMessageEn),
      errorMessageBn:
          clearError ? null : (errorMessageBn ?? this.errorMessageBn),
    );
  }
}

final offlineModelProvider =
    StateNotifierProvider<OfflineModelNotifier, OfflineModelState>((ref) {
  return OfflineModelNotifier(ref);
});

class OfflineModelNotifier extends StateNotifier<OfflineModelState> {
  OfflineModelNotifier(this._ref) : super(const OfflineModelState()) {
    _restoreState();
  }

  static const _modeKey = 'skinai_screening_mode';
  static String get _platformParam =>
      (!kIsWeb && Platform.isIOS) ? 'ios' : 'android';
  static String get _modelFileName =>
      (!kIsWeb && Platform.isIOS) ? 'bd_skinnet.mlmodel' : 'bd_skinnet.onnx';

  final Ref _ref;
  CancelToken? _downloadCancelToken;

  Future<void> _restoreState() async {
    if (kIsWeb) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedMode = prefs.getString(_modeKey);
      final dir = await getApplicationDocumentsDirectory();
      final modelFile = File('${dir.path}/$_modelFileName');
      final exists = await modelFile.exists();
      final size = exists ? await modelFile.length() : 0;

      final mode = (savedMode == 'offline' && exists)
          ? ScreeningMode.offline
          : ScreeningMode.online;

      if (!mounted) return;
      state = state.copyWith(
        mode: mode,
        isDownloaded: exists,
        modelPath: exists ? modelFile.path : null,
        sizeBytes: size,
      );
    } catch (_) {
      // Keep default online state if local storage isn't ready (e.g. unit tests).
    }
  }

  Future<void> setMode(ScreeningMode mode) async {
    if (mode == ScreeningMode.offline && !state.canUseOffline) {
      return;
    }
    state = state.copyWith(mode: mode, clearError: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_modeKey, mode.name);
    } catch (_) {}
  }

  Future<void> downloadOfflinePack() async {
    if (state.isDownloading) return;

    if (kIsWeb) {
      state = state.copyWith(
        errorMessageEn:
            'Offline pack download is only supported on Android & iOS mobile apps.',
        errorMessageBn:
            'অফলাইন প্যাক ডাউনলোড শুধুমাত্র Android ও iOS মোবাইল অ্যাপে সমর্থিত।',
      );
      return;
    }

    state = state.copyWith(
      isDownloading: true,
      downloadProgress: 0.0,
      clearError: true,
    );

    _downloadCancelToken = CancelToken();

    try {
      final dio = _ref.read(dioClientProvider);

      final metaResp = await dio.get<Map<String, dynamic>>(
        ApiEndpoints.offlineModelMeta,
        queryParameters: {'platform': _platformParam},
        cancelToken: _downloadCancelToken,
      );
      final available = metaResp.data?['available'] == true;
      if (!available) {
        state = state.copyWith(
          isDownloading: false,
          errorMessageEn:
              'Offline AI pack is not published yet. Please use Online Mode for now.',
          errorMessageBn:
              'অফলাইন এআই প্যাক এখনো প্রকাশিত হয়নি। আপাতত অনলাইন মোড ব্যবহার করুন।',
        );
        return;
      }

      final dir = await getApplicationDocumentsDirectory();
      final tempFile = File('${dir.path}/$_modelFileName.tmp');
      final targetFile = File('${dir.path}/$_modelFileName');

      await dio.download(
        ApiEndpoints.offlineModel,
        tempFile.path,
        queryParameters: {'platform': _platformParam},
        cancelToken: _downloadCancelToken,
        options: Options(receiveTimeout: const Duration(minutes: 5)),
        onReceiveProgress: (received, total) {
          if (!mounted || total <= 0) return;
          state = state.copyWith(
            downloadProgress: (received / total).clamp(0.0, 1.0),
          );
        },
      );

      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await tempFile.rename(targetFile.path);
      final size = await targetFile.length();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_modeKey, ScreeningMode.offline.name);

      if (!mounted) return;
      state = state.copyWith(
        isDownloading: false,
        isDownloaded: true,
        downloadProgress: 1.0,
        modelPath: targetFile.path,
        sizeBytes: size,
        mode: ScreeningMode.offline,
      );
    } on DioException catch (e) {
      if (!mounted) return;
      final isCancelled = e.type == DioExceptionType.cancel;
      state = state.copyWith(
        isDownloading: false,
        downloadProgress: 0.0,
        errorMessageEn: isCancelled
            ? 'Download cancelled.'
            : 'Unable to download the offline AI pack. Please check your internet connection.',
        errorMessageBn: isCancelled
            ? 'ডাউনলোড বাতিল করা হয়েছে।'
            : 'অফলাইন এআই প্যাক ডাউনলোড করা যায়নি। অনুগ্রহ করে ইন্টারনেট সংযোগ দেখুন।',
      );
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(
        isDownloading: false,
        downloadProgress: 0.0,
        errorMessageEn: 'Failed to save offline AI pack on device.',
        errorMessageBn: 'ডিভাইসে অফলাইন এআই প্যাক সংরক্ষণ করা যায়নি।',
      );
    } finally {
      _downloadCancelToken = null;
    }
  }

  void cancelDownload() {
    _downloadCancelToken?.cancel('Cancelled by user');
  }

  Future<void> deleteOfflinePack() async {
    if (kIsWeb) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final targetFile = File('${dir.path}/$_modelFileName');
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_modeKey, ScreeningMode.online.name);
    } catch (_) {}

    if (!mounted) return;
    state = state.copyWith(
      mode: ScreeningMode.online,
      isDownloaded: false,
      clearModelPath: true,
      sizeBytes: 0,
      downloadProgress: 0.0,
      clearError: true,
    );
  }
}
