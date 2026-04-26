import 'package:flutter/material.dart';
import '../../products/models/product_model.dart';
import '../../../core/utils/distance_calculator.dart';
import '../../../core/constants/app_constants.dart';
import '../../shipping/models/shipping_model.dart';

/// Checkout state manager.
class CheckoutProvider extends ChangeNotifier {
  ProductModel? _product;
  ShippingModel? _shipping;
  bool _isProcessing = false;
  bool _orderPlaced = false;

  ProductModel? get product => _product;
  ShippingModel? get shipping => _shipping;
  bool get isProcessing => _isProcessing;
  bool get orderPlaced => _orderPlaced;

  double get itemTotal => _product?.price ?? 0;
  double get shippingFee => _shipping?.fee ?? 0;
  double get grandTotal => itemTotal + shippingFee;

  /// Initialize checkout with a product.
  void initCheckout({
    required ProductModel product,
    required double buyerLat,
    required double buyerLon,
  }) {
    _product = product;
    _orderPlaced = false;

    // Calculate shipping
    final distance = DistanceCalculator.calculateDistance(
      buyerLat, buyerLon,
      product.sellerLat, product.sellerLon,
    );
    final fee = DistanceCalculator.calculateShippingFee(distance);
    final isFree = DistanceCalculator.isFreeShipping(distance);

    _shipping = ShippingModel(
      distanceKm: distance,
      fee: fee,
      isFree: isFree,
      message: isFree
          ? '🎉 Free shipping — seller is nearby!'
          : AppConstants.charityMessage,
    );

    notifyListeners();
  }

  /// Process payment (mock).
  Future<bool> processPayment() async {
    _isProcessing = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    _isProcessing = false;
    _orderPlaced = true;
    notifyListeners();
    return true;
  }

  /// Reset checkout state.
  void reset() {
    _product = null;
    _shipping = null;
    _isProcessing = false;
    _orderPlaced = false;
    notifyListeners();
  }
}
