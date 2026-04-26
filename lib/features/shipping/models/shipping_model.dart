/// Shipping calculation model.
class ShippingModel {
  final double distanceKm;
  final double fee;
  final bool isFree;
  final String message;

  ShippingModel({
    required this.distanceKm,
    required this.fee,
    required this.isFree,
    this.message = '',
  });
}
