import 'package:flutter_test/flutter_test.dart';
import 'package:skinai_bangladesh/core/constants/app_constants.dart';
import 'package:skinai_bangladesh/features/screening/domain/image_validator.dart';

void main() {
  group('ImageValidator', () {
    test('accepts valid JPG under 2 MB', () {
      final result = ImageValidator.validate(
        fileName: 'lesion.jpg',
        byteLength: 500 * 1024,
      );
      expect(result.isValid, isTrue);
      expect(result.errorCode, isNull);
    });

    test('accepts valid PNG under 2 MB', () {
      final result = ImageValidator.validate(
        fileName: 'lesion.PNG',
        byteLength: 1024 * 1024,
      );
      expect(result.isValid, isTrue);
    });

    test('rejects empty image', () {
      final result = ImageValidator.validate(
        fileName: 'lesion.jpg',
        byteLength: 0,
      );
      expect(result.isValid, isFalse);
      expect(result.errorCode, 'empty_image');
    });

    test('rejects unsupported file extension', () {
      final result = ImageValidator.validate(
        fileName: 'document.pdf',
        byteLength: 10000,
      );
      expect(result.isValid, isFalse);
      expect(result.errorCode, 'unsupported_format');
    });

    test('rejects image exceeding 2 MB limit', () {
      final result = ImageValidator.validate(
        fileName: 'huge.jpg',
        byteLength: AppConstants.maxImageBytes + 1,
      );
      expect(result.isValid, isFalse);
      expect(result.errorCode, 'image_too_large');
    });
  });
}
