/// User model for Ecowave.
class UserModel {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final String? location;
  final double latitude;
  final double longitude;
  final DateTime createdAt;
  final double totalCo2Saved;
  final int itemsReused;
  final double averageRating;
  final int totalReviews;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.location,
    this.latitude = 12.9716,  // Default: Bangalore
    this.longitude = 77.5946,
    DateTime? createdAt,
    this.totalCo2Saved = 0,
    this.itemsReused = 0,
    this.averageRating = 0,
    this.totalReviews = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  UserModel copyWith({
    String? name,
    String? email,
    String? photoUrl,
    String? location,
    double? latitude,
    double? longitude,
    double? totalCo2Saved,
    int? itemsReused,
    double? averageRating,
    int? totalReviews,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt,
      totalCo2Saved: totalCo2Saved ?? this.totalCo2Saved,
      itemsReused: itemsReused ?? this.itemsReused,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
    );
  }
}
