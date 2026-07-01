class VendorProfile {
  final String fullName;
  final String email;
  final double rating;
  final int ratingCount;
  final int followers;
  final String imagePath;

  const VendorProfile({
    required this.fullName,
    required this.email,
    required this.rating,
    required this.ratingCount,
    required this.followers,
    this.imagePath = '',
  });

  VendorProfile copyWith({
    String? fullName,
    String? email,
    double? rating,
    int? ratingCount,
    int? followers,
    String? imagePath,
  }) {
    return VendorProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      followers: followers ?? this.followers,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}