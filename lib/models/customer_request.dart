class CustomerRequest {
  final String id;
  final String name;
  final double distanceKm;
  final String time;
  final String imagePath;
  final double lat;
  final double lng;

  const CustomerRequest({
    required this.id,
    required this.name,
    required this.distanceKm,
    required this.time,
    this.imagePath = '',
    required this.lat,
    required this.lng,
  });
}