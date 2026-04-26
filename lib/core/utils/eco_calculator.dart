import '../constants/app_constants.dart';

/// Calculates CO₂ savings for reused/sustainable products.
class EcoCalculator {
  EcoCalculator._();

  /// Returns the estimated CO₂ saved (in kg) for a product in the given category.
  static double calculateCo2Saved(String category) {
    return AppConstants.co2PerCategory[category] ?? 10.0;
  }

  /// Returns a formatted string like "15.0 kg CO₂"
  static String formatCo2(double kgCo2) {
    if (kgCo2 >= 1000) {
      return '${(kgCo2 / 1000).toStringAsFixed(1)} t CO₂';
    }
    return '${kgCo2.toStringAsFixed(1)} kg CO₂';
  }

  /// Returns an eco-friendly tip based on total savings.
  static String getEcoTip(double totalCo2Saved) {
    if (totalCo2Saved >= 500) {
      return '🌍 Amazing! You\'ve saved the equivalent of a cross-country flight!';
    } else if (totalCo2Saved >= 200) {
      return '🌳 Incredible! That\'s like planting 10 trees!';
    } else if (totalCo2Saved >= 100) {
      return '♻️ Great job! You\'re making a real difference!';
    } else if (totalCo2Saved >= 50) {
      return '🌱 You\'re on your way to becoming an eco champion!';
    }
    return '🌿 Every item reused helps the planet. Keep going!';
  }

  /// Returns the number of trees equivalent for the CO₂ saved.
  static int treesEquivalent(double kgCo2) {
    // Average tree absorbs ~22 kg CO₂ per year
    return (kgCo2 / 22).round();
  }
}
