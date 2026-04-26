/// App-wide constants for Ecowave.
class AppConstants {
  AppConstants._();

  static const String appName = 'Ecowave';
  static const String appTagline = 'Sustainable Marketplace';

  // ── Categories ──
  static const List<String> categories = [
    'Electronics',
    'Books',
    'Fashion',
    'Furniture',
    'Sports',
    'Garden',
    'Kitchen',
    'Other',
  ];

  static const Map<String, String> categoryIcons = {
    'Electronics': '📱',
    'Books': '📚',
    'Fashion': '👗',
    'Furniture': '🪑',
    'Sports': '⚽',
    'Garden': '🌱',
    'Kitchen': '🍳',
    'Other': '📦',
  };

  // ── Product Conditions ──
  static const List<String> conditions = [
    'Like New',
    'Good',
    'Fair',
    'Used',
  ];

  // ── CO₂ savings per category (kg) ──
  static const Map<String, double> co2PerCategory = {
    'Electronics': 50.0,
    'Books': 5.0,
    'Fashion': 15.0,
    'Furniture': 80.0,
    'Sports': 20.0,
    'Garden': 25.0,
    'Kitchen': 30.0,
    'Other': 10.0,
  };

  // ── Shipping ──
  static const double freeShippingDistanceKm = 3.0;
  static const double shippingRatePerKm = 10.0; // ₹10 per km
  static const String charityMessage =
      '💚 Shipping fees are donated to environmental charities';

  // ── Placeholder images ──
  static const String defaultAvatar = 'https://picsum.photos/seed/avatar/200/200';
  static const String defaultProduct = 'https://picsum.photos/seed/product/400/300';
}
