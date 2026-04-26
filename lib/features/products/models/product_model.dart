/// Product model for marketplace listings.
class ProductModel {
  final String id;
  final String title;
  final String description;
  final double price;
  final List<String> imageUrls;
  final String category;
  final String condition;
  final bool isUsed;
  final bool isSustainable;
  final String sellerId;
  final String sellerName;
  final String? sellerPhotoUrl;
  final double sellerLat;
  final double sellerLon;
  final String? sellerLocation;
  final double co2Saved;
  final DateTime createdAt;
  final bool isSold;
  final bool isFeatured;

  ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrls,
    required this.category,
    required this.condition,
    this.isUsed = true,
    this.isSustainable = false,
    required this.sellerId,
    required this.sellerName,
    this.sellerPhotoUrl,
    this.sellerLat = 12.9716,
    this.sellerLon = 77.5946,
    this.sellerLocation,
    this.co2Saved = 0,
    DateTime? createdAt,
    this.isSold = false,
    this.isFeatured = false,
  }) : createdAt = createdAt ?? DateTime.now();

  ProductModel copyWith({
    String? title,
    String? description,
    double? price,
    List<String>? imageUrls,
    String? category,
    String? condition,
    bool? isUsed,
    bool? isSustainable,
    bool? isSold,
    bool? isFeatured,
  }) {
    return ProductModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrls: imageUrls ?? this.imageUrls,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      isUsed: isUsed ?? this.isUsed,
      isSustainable: isSustainable ?? this.isSustainable,
      sellerId: sellerId,
      sellerName: sellerName,
      sellerPhotoUrl: sellerPhotoUrl,
      sellerLat: sellerLat,
      sellerLon: sellerLon,
      sellerLocation: sellerLocation,
      co2Saved: co2Saved,
      createdAt: createdAt,
      isSold: isSold ?? this.isSold,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }
}
