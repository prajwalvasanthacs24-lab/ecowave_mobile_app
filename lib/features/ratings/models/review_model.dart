/// Rating / review model.
class ReviewModel {
  final String id;
  final String reviewerId;
  final String reviewerName;
  final String? reviewerPhotoUrl;
  final String sellerId;
  final String productId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.reviewerId,
    required this.reviewerName,
    this.reviewerPhotoUrl,
    required this.sellerId,
    required this.productId,
    required this.rating,
    required this.comment,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
