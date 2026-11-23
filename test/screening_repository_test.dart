import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:skinai_bangladesh/core/constants/api_endpoints.dart';
import 'package:skinai_bangladesh/core/network/api_exception.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_repository.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late ScreeningRepository repository;

  setUp(() {
    mockDio = MockDio();
    repository = ScreeningRepository(mockDio);
  });

  group('ScreeningRepository', () {
    test('checkHealth returns HealthStatus on 200 OK', () async {
      when(
        () => mockDio.get<Map<String, dynamic>>(
          ApiEndpoints.health,
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ApiEndpoints.health),
          statusCode: 200,
          data: {
            'status': 'ok',
            'model_loaded': true,
            'uptime_sec': 500,
          },
        ),
      );

      final result = await repository.checkHealth();
      expect(result.isHealthy, isTrue);
      expect(result.modelLoaded, isTrue);
    });

    test('submitScreening maps 422 blurry_image to non-retryable ApiException',
        () async {
      final reqOpts = RequestOptions(path: ApiEndpoints.cases);
      when(
        () => mockDio.post<Map<String, dynamic>>(
          ApiEndpoints.cases,
          data: any(named: 'data'),
          cancelToken: any(named: 'cancelToken'),
          onSendProgress: any(named: 'onSendProgress'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: reqOpts,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: reqOpts,
            statusCode: 422,
            data: {'error': 'blurry_image', 'blur': 18.4},
          ),
        ),
      );

      expect(
        () => repository.submitScreening(
          imageBytes: Uint8List.fromList([1, 2, 3]),
          fileName: 'test.jpg',
          redFlags: const [],
          district: 'Dhaka',
          consentForDoctorReview: false,
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 'blurry_image')
              .having((e) => e.retryable, 'retryable', isFalse),
        ),
      );
    });

    test('submitScreening maps timeout to retryable ApiException', () async {
      when(
        () => mockDio.post<Map<String, dynamic>>(
          ApiEndpoints.cases,
          data: any(named: 'data'),
          cancelToken: any(named: 'cancelToken'),
          onSendProgress: any(named: 'onSendProgress'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiEndpoints.cases),
          type: DioExceptionType.receiveTimeout,
        ),
      );

      expect(
        () => repository.submitScreening(
          imageBytes: Uint8List.fromList([1, 2, 3]),
          fileName: 'test.jpg',
          redFlags: const ['fever'],
          district: 'Dhaka',
          consentForDoctorReview: true,
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 'timeout')
              .having((e) => e.retryable, 'retryable', isTrue),
        ),
      );
    });
  });
}
