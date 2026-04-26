import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../../../data/dummy_data.dart';
import 'package:uuid/uuid.dart';

/// Rating & review state manager.
class RatingProvider extends ChangeNotifier {
  List<ReviewModel> _reviews = [];

  List<ReviewModel> get reviews => _reviews;

  /// Load reviews.
  void loadReviews() {
    _reviews = List.from(DummyData.reviews);
    notifyListeners();
  }

  /// Get reviews for a seller.
  List<ReviewModel> getReviewsForSeller(String sellerId) {
    return _reviews.where((r) => r.sellerId == sellerId).toList();
  }

  /// Get average rating for a seller.
  double getAverageRating(String sellerId) {
    final sellerReviews = getReviewsForSeller(sellerId);
    if (sellerReviews.isEmpty) return 0;
    return sellerReviews.map((r) => r.rating).reduce((a, b) => a + b) /
        sellerReviews.length;
  }

  /// Add a new review.
  void addReview({
    required String reviewerId,
    required String reviewerName,
    String? reviewerPhotoUrl,
    required String sellerId,
    required String productId,
    required double rating,
    required String comment,
  }) {
    _reviews.insert(0, ReviewModel(
      id: const Uuid().v4(),
      reviewerId: reviewerId,
      reviewerName: reviewerName,
      reviewerPhotoUrl: reviewerPhotoUrl,
      sellerId: sellerId,
      productId: productId,
      rating: rating,
      comment: comment,
    ));
    notifyListeners();
  }
}
