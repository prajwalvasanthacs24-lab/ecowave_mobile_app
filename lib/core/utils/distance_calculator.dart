import 'dart:math';
import '../constants/app_constants.dart';

/// Calculates shipping fees based on distance between buyer and seller.
class DistanceCalculator {
  DistanceCalculator._();

  /// Calculate distance between two points using Haversine formula.
  /// Returns distance in kilometers.
  static double calculateDistance(
    double lat1, double lon1,
    double lat2, double lon2,
  ) {
    const double earthRadius = 6371; // km
    final double dLat = _toRadians(lat2 - lat1);
    final double dLon = _toRadians(lon2 - lon1);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRadians(double degrees) => degrees * pi / 180;

  /// Calculate shipping fee based on distance.
  /// Free if distance ≤ 3 km, else ₹10/km.
  static double calculateShippingFee(double distanceKm) {
    if (distanceKm <= AppConstants.freeShippingDistanceKm) {
      return 0.0;
    }
    return (distanceKm * AppConstants.shippingRatePerKm).roundToDouble();
  }

  /// Returns whether shipping is free for the given distance.
  static bool isFreeShipping(double distanceKm) {
    return distanceKm <= AppConstants.freeShippingDistanceKm;
  }

  /// Format distance for display.
  static String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).round()} m away';
    }
    return '${distanceKm.toStringAsFixed(1)} km away';
  }
}
