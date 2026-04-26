/// Eco impact statistics model.
class EcoStatsModel {
  final double totalCo2Saved;
  final int itemsReused;
  final int itemsSold;
  final int itemsBought;
  final int treesEquivalent;
  final Map<String, double> co2ByCategory;

  EcoStatsModel({
    this.totalCo2Saved = 0,
    this.itemsReused = 0,
    this.itemsSold = 0,
    this.itemsBought = 0,
    this.treesEquivalent = 0,
    this.co2ByCategory = const {},
  });

  EcoStatsModel copyWith({
    double? totalCo2Saved,
    int? itemsReused,
    int? itemsSold,
    int? itemsBought,
    int? treesEquivalent,
    Map<String, double>? co2ByCategory,
  }) {
    return EcoStatsModel(
      totalCo2Saved: totalCo2Saved ?? this.totalCo2Saved,
      itemsReused: itemsReused ?? this.itemsReused,
      itemsSold: itemsSold ?? this.itemsSold,
      itemsBought: itemsBought ?? this.itemsBought,
      treesEquivalent: treesEquivalent ?? this.treesEquivalent,
      co2ByCategory: co2ByCategory ?? this.co2ByCategory,
    );
  }
}
