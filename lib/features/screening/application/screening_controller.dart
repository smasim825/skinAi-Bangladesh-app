import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/network/api_exception.dart';
import 'package:skinai_bangladesh/core/services/offline/offline_model_manager.dart';
import 'package:skinai_bangladesh/features/screening/data/offline_screening_service.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_history_store.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_repository.dart';
import 'package:skinai_bangladesh/features/screening/domain/image_validator.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

enum ScreeningPhase {
  idle,
  uploading,
  inferring,
  success,
  error,
}

class PatientIntakeInfo {
  const PatientIntakeInfo({
    this.name = '',
    this.age = '',
    this.chiefComplaint = '',
    this.symptoms = '',
    this.affectedArea = '',
    this.progression = '',
    this.duration = '',
    this.previousTreatment = '',
    this.voiceNote = '',
  });

  final String name;
  final String age;
  final String chiefComplaint;
  final String symptoms;
  final String affectedArea;
  final String progression;
  final String duration;
  final String previousTreatment;
  final String voiceNote;
}

class ScreeningState {
  const ScreeningState({
    this.phase = ScreeningPhase.idle,
    this.uploadProgress = 0.0,
    this.selectedImageBytes,
    this.selectedFileName,
    this.redFlags = const [],
    this.district = 'Dhaka',
    this.consentForDoctorReview = false,
    this.patientInfo = const PatientIntakeInfo(),
    this.result,
    this.error,
  });

  final ScreeningPhase phase;
  final double uploadProgress;
  final Uint8List? selectedImageBytes;
  final String? selectedFileName;
  final List<String> redFlags;
  final String district;
  final bool consentForDoctorReview;
  final PatientIntakeInfo patientInfo;
  final ScreeningResult? result;
  final ApiException? error;

  bool get isSubmitting =>
      phase == ScreeningPhase.uploading || phase == ScreeningPhase.inferring;

  ScreeningState copyWith({
    ScreeningPhase? phase,
    double? uploadProgress,
    Uint8List? selectedImageBytes,
    bool clearImage = false,
    String? selectedFileName,
    List<String>? redFlags,
    String? district,
    bool? consentForDoctorReview,
    PatientIntakeInfo? patientInfo,
    ScreeningResult? result,
    bool clearResult = false,
    ApiException? error,
    bool clearError = false,
  }) {
    return ScreeningState(
      phase: phase ?? this.phase,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      selectedImageBytes:
          clearImage ? null : (selectedImageBytes ?? this.selectedImageBytes),
      selectedFileName:
          clearImage ? null : (selectedFileName ?? this.selectedFileName),
      redFlags: redFlags ?? this.redFlags,
      district: district ?? this.district,
      consentForDoctorReview:
          consentForDoctorReview ?? this.consentForDoctorReview,
      patientInfo: patientInfo ?? this.patientInfo,
      result: clearResult ? null : (result ?? this.result),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final screeningControllerProvider =
    StateNotifierProvider<ScreeningController, ScreeningState>((ref) {
  return ScreeningController(ref);
});

class ScreeningController extends StateNotifier<ScreeningState> {
  ScreeningController(this._ref) : super(const ScreeningState());

  final Ref _ref;
  CancelToken? _cancelToken;

  void setImage(Uint8List bytes, String fileName) {
    state = state.copyWith(
      selectedImageBytes: bytes,
      selectedFileName: fileName,
      phase: ScreeningPhase.idle,
      clearError: true,
      clearResult: true,
    );
  }

  void clearImage() {
    state = state.copyWith(
      clearImage: true,
      phase: ScreeningPhase.idle,
      clearError: true,
      clearResult: true,
    );
  }

  void toggleRedFlag(String flagKey) {
    final current = List<String>.from(state.redFlags);
    if (current.contains(flagKey)) {
      current.remove(flagKey);
    } else {
      current.add(flagKey);
    }
    state = state.copyWith(redFlags: current);
  }

  void setDistrict(String district) {
    state = state.copyWith(district: district);
  }

  void setConsentForDoctorReview(bool value) {
    state = state.copyWith(consentForDoctorReview: value);
  }

  void setPatientInfo(PatientIntakeInfo info) {
    state = state.copyWith(patientInfo: info);
  }

  Future<bool> submit() async {
    // Prevent duplicate submissions while an upload/inference is in flight.
    if (state.isSubmitting) return false;

    final bytes = state.selectedImageBytes;
    final fileName = state.selectedFileName;
    if (bytes == null || fileName == null) {
      state = state.copyWith(
        phase: ScreeningPhase.error,
        error: const ApiException(
          code: 'no_image',
          messageEn: 'Please select or capture a skin photo first.',
          messageBn: 'অনুগ্রহ করে প্রথমে একটি ত্বকের ছবি নির্বাচন করুন বা তুলুন।',
          retryable: false,
        ),
      );
      return false;
    }

    final validation = ImageValidator.validate(
      fileName: fileName,
      byteLength: bytes.length,
    );
    if (!validation.isValid) {
      state = state.copyWith(
        phase: ScreeningPhase.error,
        error: ApiException(
          code: validation.errorCode ?? 'invalid_image',
          messageEn: validation.messageEn ?? 'Invalid image.',
          messageBn: validation.messageBn ?? 'সঠিক ছবি নয়।',
          retryable: false,
        ),
      );
      return false;
    }

    _cancelToken = CancelToken();
    state = state.copyWith(
      phase: ScreeningPhase.uploading,
      uploadProgress: 0.0,
      clearError: true,
      clearResult: true,
    );

    try {
      final offlineState = _ref.read(offlineModelProvider);
      final ScreeningResult result;

      if (offlineState.mode == ScreeningMode.offline &&
          offlineState.canUseOffline) {
        state = state.copyWith(
          phase: ScreeningPhase.inferring,
          uploadProgress: 1.0,
        );
        result = await _ref
            .read(offlineScreeningServiceProvider)
            .runOfflineScreening(
              modelPath: offlineState.modelPath!,
              imageBytes: bytes,
              redFlags: state.redFlags,
              district: state.district,
            );
      } else {
        final repo = _ref.read(screeningRepositoryProvider);
        result = await repo.submitScreening(
          imageBytes: bytes,
          fileName: fileName,
          redFlags: state.redFlags,
          district: state.district,
          consentForDoctorReview: state.consentForDoctorReview,
          cancelToken: _cancelToken,
          onUploadProgress: (sent, total) {
            if (!mounted) return;
            if (total > 0) {
              final ratio = (sent / total).clamp(0.0, 1.0);
              state = state.copyWith(
                uploadProgress: ratio,
                phase: ratio >= 1.0
                    ? ScreeningPhase.inferring
                    : ScreeningPhase.uploading,
              );
            }
          },
        );
      }

      await _ref.read(screeningHistoryProvider.notifier).addResult(result);

      if (!mounted) return true;
      state = state.copyWith(
        phase: ScreeningPhase.success,
        uploadProgress: 1.0,
        result: result,
      );
      return true;
    } on ApiException catch (e) {
      if (!mounted) return false;
      state = state.copyWith(
        phase: ScreeningPhase.error,
        error: e,
      );
      return false;
    } catch (_) {
      if (!mounted) return false;
      state = state.copyWith(
        phase: ScreeningPhase.error,
        error: const ApiException(
          code: 'unexpected_error',
          messageEn: 'An unexpected error occurred. Please try again.',
          messageBn: 'একটি অপ্রত্যাশিত ত্রুটি ঘটেছে। অনুগ্রহ করে আবার চেষ্টা করুন।',
          retryable: true,
        ),
      );
      return false;
    } finally {
      _cancelToken = null;
    }
  }

  void cancelUpload() {
    _cancelToken?.cancel('Cancelled by user');
  }

  void resetFlow() {
    _cancelToken?.cancel('Flow reset');
    state = const ScreeningState();
  }
}
