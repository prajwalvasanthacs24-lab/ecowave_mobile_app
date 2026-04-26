import 'package:flutter/material.dart';
import '../models/eco_stats_model.dart';
import '../../../core/utils/eco_calculator.dart';

/// Eco impact state manager.
class EcoProvider extends ChangeNotifier {
  EcoStatsModel _stats = EcoStatsModel(
    totalCo2Saved: 185.0,
    itemsReused: 7,
    itemsSold: 3,
    itemsBought: 4,
    treesEquivalent: 8,
    co2ByCategory: {
      'Electronics': 50.0,
      'Books': 10.0,
      'Fashion': 30.0,
      'Furniture': 80.0,
      'Sports': 15.0,
    },
  );

  EcoStatsModel get stats => _stats;
  String get ecoTip => EcoCalculator.getEcoTip(_stats.totalCo2Saved);

  /// Add CO₂ savings when a product is bought/reused.
  void addCo2Savings(String category, {bool bought = true}) {
    final savings = EcoCalculator.calculateCo2Saved(category);
    final newCo2ByCategory = Map<String, double>.from(_stats.co2ByCategory);
    newCo2ByCategory[category] = (newCo2ByCategory[category] ?? 0) + savings;

    _stats = _stats.copyWith(
      totalCo2Saved: _stats.totalCo2Saved + savings,
      itemsReused: _stats.itemsReused + 1,
      itemsBought: bought ? _stats.itemsBought + 1 : _stats.itemsBought,
      itemsSold: bought ? _stats.itemsSold : _stats.itemsSold + 1,
      treesEquivalent: EcoCalculator.treesEquivalent(_stats.totalCo2Saved + savings),
      co2ByCategory: newCo2ByCategory,
    );
    notifyListeners();
  }
}
