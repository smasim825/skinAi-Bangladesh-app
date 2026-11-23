/// Application-wide validation, upload, and domain constants.
class AppConstants {
  const AppConstants._();

  /// Backend enforces MAX_IMAGE_BYTES = 2 * 1024 * 1024 (2 MB).
  static const int maxImageBytes = 2 * 1024 * 1024;
  static const int maxImageDimensionPx = 1024;
  static const int targetJpegQuality = 82;

  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png'];

  /// Allowed red-flag keys accepted by POST /api/cases.
  static const List<String> redFlagKeys = [
    'fever',
    'spreading',
    'pain',
    'bleeding',
  ];

  /// Major Bangladesh districts supported by the backend & hospital finder.
  static const List<String> bangladeshDistricts = [
    'Dhaka',
    'Chattogram',
    'Rajshahi',
    'Khulna',
    'Sylhet',
    'Barishal',
    'Rangpur',
    'Mymensingh',
    'Cumilla',
    'Narayanganj',
    'Gazipur',
    'Cox\'s Bazar',
    'Bogura',
    'Jashore',
    'Dinajpur',
    'Tangail',
    'Faridpur',
    'Noakhali',
    'Pabna',
    'Kushtia',
    'Feni',
    'Brahmanbaria',
    'Habiganj',
    'Moulvibazar',
    'Sunamganj',
    'Jamalpur',
    'Sirajganj',
    'Satkhira',
    'Patuakhali',
    'Rangamati',
    'Bandarban',
  ];
}
