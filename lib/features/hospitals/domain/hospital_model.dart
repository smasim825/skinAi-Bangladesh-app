class HospitalInfo {
  const HospitalInfo({
    required this.name,
    required this.address,
    required this.lat,
    required this.lon,
    required this.distanceKm,
    this.phone,
    this.isFallback = false,
  });

  final String name;
  final String address;
  final double lat;
  final double lon;
  final double distanceKm;
  final String? phone;
  final bool isFallback;

  String get googleMapsUrl =>
      'https://www.google.com/maps/search/?api=1&query=$lat,$lon';
}
