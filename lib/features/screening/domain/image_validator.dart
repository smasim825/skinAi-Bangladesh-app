import 'package:skinai_bangladesh/core/constants/app_constants.dart';

class ImageValidationResult {
  const ImageValidationResult._({
    required this.isValid,
    this.errorCode,
    this.messageEn,
    this.messageBn,
  });

  const ImageValidationResult.valid() : this._(isValid: true);

  const ImageValidationResult.invalid({
    required String errorCode,
    required String messageEn,
    required String messageBn,
  }) : this._(
          isValid: false,
          errorCode: errorCode,
          messageEn: messageEn,
          messageBn: messageBn,
        );

  final bool isValid;
  final String? errorCode;
  final String? messageEn;
  final String? messageBn;
}

/// Validates skin image type and file size before upload.
class ImageValidator {
  const ImageValidator._();

  static ImageValidationResult validate({
    required String fileName,
    required int byteLength,
    int maxBytes = AppConstants.maxImageBytes,
  }) {
    if (byteLength <= 0) {
      return const ImageValidationResult.invalid(
        errorCode: 'empty_image',
        messageEn: 'The selected image file is empty. Please choose another photo.',
        messageBn: 'নির্বাচিত ছবিটি খালি। অনুগ্রহ করে অন্য একটি ছবি দিন।',
      );
    }

    final ext = _extractExtension(fileName);
    if (!AppConstants.allowedExtensions.contains(ext)) {
      return const ImageValidationResult.invalid(
        errorCode: 'unsupported_format',
        messageEn: 'Please select a JPG or PNG image.',
        messageBn: 'অনুগ্রহ করে শুধুমাত্র JPG বা PNG ছবি নির্বাচন করুন।',
      );
    }

    if (byteLength > maxBytes) {
      final mb = (maxBytes / (1024 * 1024)).toStringAsFixed(1);
      return ImageValidationResult.invalid(
        errorCode: 'image_too_large',
        messageEn: 'Image exceeds the $mb MB upload limit.',
        messageBn: 'ছবির আকার $mb মেগাবাইট সীমার চেয়ে বেশি।',
      );
    }

    return const ImageValidationResult.valid();
  }

  static String _extractExtension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0 || dot == fileName.length - 1) return '';
    return fileName.substring(dot + 1).toLowerCase();
  }
}
