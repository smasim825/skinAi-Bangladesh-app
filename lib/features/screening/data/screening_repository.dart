import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/constants/api_endpoints.dart';
import 'package:skinai_bangladesh/core/network/api_exception.dart';
import 'package:skinai_bangladesh/core/network/dio_client.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

final screeningRepositoryProvider = Provider<ScreeningRepository>((ref) {
  return ScreeningRepository(ref.watch(dioClientProvider));
});

class ScreeningRepository {
  ScreeningRepository(this._dio);

  final Dio _dio;

  Future<HealthStatus> checkHealth() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.health,
        options: Options(
          receiveTimeout: const Duration(seconds: 12),
          sendTimeout: const Duration(seconds: 12),
        ),
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException(
          code: 'invalid_response',
          messageEn: 'Unexpected empty response from server.',
          messageBn: 'সার্ভার থেকে সঠিক উত্তর পাওয়া যায়নি।',
        );
      }
      return HealthStatus.fromJson(data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<ScreeningResult> submitScreening({
    required Uint8List imageBytes,
    required String fileName,
    required List<String> redFlags,
    required String district,
    required bool consentForDoctorReview,
    ProgressCallback? onUploadProgress,
    CancelToken? cancelToken,
  }) async {
    final now = DateTime.now();
    final formData = FormData();

    formData.files.add(
      MapEntry(
        'image',
        MultipartFile.fromBytes(
          imageBytes,
          filename: fileName,
        ),
      ),
    );

    for (final flag in redFlags) {
      formData.fields.add(MapEntry('red_flags', flag));
    }
    formData.fields.add(MapEntry('district', district));
    formData.fields.add(
      MapEntry('consent', consentForDoctorReview ? 'true' : 'false'),
    );
    formData.fields.add(
      MapEntry('client_ts', now.toUtc().toIso8601String()),
    );

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.cases,
        data: formData,
        cancelToken: cancelToken,
        onSendProgress: onUploadProgress,
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException(
          code: 'invalid_response',
          messageEn: 'Server returned an empty screening response.',
          messageBn: 'সার্ভার থেকে স্ক্রিনিং ফলাফল পাওয়া যায়নি।',
        );
      }
      return ScreeningResult.fromApiJson(
        data,
        localId: 'local_${now.microsecondsSinceEpoch}',
        createdAt: now,
        redFlags: redFlags,
        district: district,
        consentGiven: consentForDoctorReview,
      );
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<DoctorReviewStatus> getCaseStatus(String caseId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.caseStatus(caseId),
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException(
          code: 'invalid_response',
          messageEn: 'Unexpected empty response from server.',
          messageBn: 'সার্ভার থেকে সঠিক উত্তর পাওয়া যায়নি।',
        );
      }
      return DoctorReviewStatus.fromJson(data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  ApiException _mapDioError(DioException e) {
    if (e.type == DioExceptionType.cancel) {
      return const ApiException(
        code: 'cancelled',
        messageEn: 'Screening request was cancelled.',
        messageBn: 'স্ক্রিনিং অনুরোধ বাতিল করা হয়েছে।',
        retryable: true,
      );
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const ApiException(
        code: 'timeout',
        messageEn:
            'The server is taking longer than expected. Please check your connection and try again.',
        messageBn:
            'সার্ভার থেকে উত্তর আসতে সময় লাগছে। ইন্টারনেট সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।',
        retryable: true,
      );
    }

    if (e.type == DioExceptionType.connectionError) {
      return const ApiException(
        code: 'network_error',
        messageEn:
            'Unable to reach the SkinAI cloud server. Please check your internet connection.',
        messageBn:
            'SkinAI ক্লাউড সার্ভারের সাথে সংযোগ করা যাচ্ছে না। আপনার ইন্টারনেট সংযোগ দেখুন।',
        retryable: true,
      );
    }

    final status = e.response?.statusCode;
    final body = e.response?.data;
    final errorCode = body is Map<String, dynamic>
        ? (body['error'] as String?) ?? ''
        : '';

    switch (errorCode) {
      case 'blurry_image':
        return ApiException(
          code: 'blurry_image',
          statusCode: status,
          retryable: false,
          messageEn:
              'The photo is too blurry for reliable screening. Please retake a clearer, well-lit photo.',
          messageBn:
              'ছবিটি অস্পষ্ট। অনুগ্রহ করে পর্যাপ্ত আলোতে পরিষ্কার ও ফোকাসড ছবি তুলুন।',
        );
      case 'image_too_large':
        return ApiException(
          code: 'image_too_large',
          statusCode: status,
          retryable: false,
          messageEn: 'Image is larger than 2 MB. Please choose a smaller photo.',
          messageBn: 'ছবিটি ২ মেগাবাইটের চেয়ে বড়। অনুগ্রহ করে ছোট আকারের ছবি দিন।',
        );
      case 'empty_image':
      case 'unreadable_image':
        return ApiException(
          code: errorCode,
          statusCode: status,
          retryable: false,
          messageEn:
              'The image could not be read. Please select a valid JPG or PNG photo.',
          messageBn:
              'ছবিটি পড়া যাচ্ছে না। অনুগ্রহ করে সঠিক JPG বা PNG ছবি দিন।',
        );
      case 'rate_limited':
        return ApiException(
          code: 'rate_limited',
          statusCode: status,
          retryable: true,
          messageEn:
              'Too many requests in a short time. Please wait a minute and try again.',
          messageBn:
              'অল্প সময়ে অনেকগুলো অনুরোধ পাঠানো হয়েছে। এক মিনিট অপেক্ষা করে আবার চেষ্টা করুন।',
        );
      case 'model_unavailable':
        return ApiException(
          code: 'model_unavailable',
          statusCode: status,
          retryable: true,
          messageEn:
              'The AI model is warming up or temporarily unavailable. Please try again in a minute.',
          messageBn:
              'এআই মডেল এই মুহূর্তে চালু হচ্ছে বা সাময়িকভাবে ব্যস্ত। এক মিনিট পরে আবার চেষ্টা করুন।',
        );
      case 'not_found':
        return ApiException(
          code: 'not_found',
          statusCode: status,
          retryable: false,
          messageEn:
              'Case not found or expired (consented cases are retained for 7 days).',
          messageBn:
              'কেসটি পাওয়া যায়নি বা মেয়াদ শেষ হয়েছে (সম্মতিপ্রাপ্ত কেস ৭ দিন সংরক্ষিত থাকে)।',
        );
      default:
        return ApiException(
          code: status != null ? 'http_$status' : 'unknown_error',
          statusCode: status,
          retryable: true,
          messageEn:
              'Something went wrong while communicating with the server. Please try again.',
          messageBn:
              'সার্ভারের সাথে যোগাযোগ করতে সমস্যা হয়েছে। অনুগ্রহ করে আবার চেষ্টা করুন।',
        );
    }
  }
}
