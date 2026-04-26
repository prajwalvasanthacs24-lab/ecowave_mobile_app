import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/constants/app_constants.dart';
import '../providers/checkout_provider.dart';
import '../../products/providers/product_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../eco_impact/providers/eco_provider.dart';

/// Checkout screen with order summary, shipping, and payment.
class CheckoutScreen extends StatefulWidget {
  final String productId;

  const CheckoutScreen({super.key, required this.productId});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final product = context.read<ProductProvider>().getProductById(widget.productId);
      final auth = context.read<AuthProvider>();
      if (product != null && auth.currentUser != null) {
        context.read<CheckoutProvider>().initCheckout(
          product: product,
          buyerLat: auth.currentUser!.latitude,
          buyerLon: auth.currentUser!.longitude,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Consumer<CheckoutProvider>(
        builder: (context, checkout, _) {
          if (checkout.product == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (checkout.orderPlaced) {
            return _buildOrderConfirmation(checkout);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Product summary ──
                Text('Order Summary', style: AppTextStyles.h3)
                    .animate().fadeIn(),
                const SizedBox(height: 16),
                _buildProductSummary(checkout),

                const SizedBox(height: 24),

                // ── Shipping info ──
                Text('Shipping', style: AppTextStyles.h4)
                    .animate().fadeIn(delay: 200.ms),
                const SizedBox(height: 12),
                _buildShippingInfo(checkout),

                const SizedBox(height: 24),

                // ── Price breakdown ──
                Text('Payment Details', style: AppTextStyles.h4)
                    .animate().fadeIn(delay: 400.ms),
                const SizedBox(height: 12),
                _buildPriceBreakdown(checkout),

                const SizedBox(height: 32),

                // ── Pay button ──
                CustomButton(
                  text: 'Pay ₹${NumberFormat('#,##0').format(checkout.grandTotal)}',
                  isLoading: checkout.isProcessing,
                  onPressed: () => _handlePayment(checkout),
                  icon: Icons.lock_outlined,
                ).animate().fadeIn(delay: 600.ms),

                const SizedBox(height: 16),

                // Security note
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified_user_outlined, size: 14, color: AppColors.textTertiary),
                      const SizedBox(width: 6),
                      Text(
                        'Secure checkout • 100% buyer protection',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 700.ms),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductSummary(CheckoutProvider checkout) {
    final product = checkout.product!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: product.imageUrls.first,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                width: 72, height: 72,
                color: AppColors.surfaceVariant,
              ),
              errorWidget: (_, __, ___) => Container(
                width: 72, height: 72,
                color: AppColors.primaryLightest,
                child: const Icon(Icons.image, color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  style: AppTextStyles.labelLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.category} • ${product.condition}',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '₹${NumberFormat('#,##0').format(product.price)}',
                  style: AppTextStyles.priceSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.05);
  }

  Widget _buildShippingInfo(CheckoutProvider checkout) {
    final shipping = checkout.shipping!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: shipping.isFree
            ? AppColors.primaryLightest.withValues(alpha: 0.5)
            : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: shipping.isFree ? AppColors.primaryLighter : AppColors.divider,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.local_shipping_rounded,
                color: shipping.isFree ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shipping.isFree ? '🎉 Free Shipping!' : 'Standard Shipping',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: shipping.isFree ? AppColors.primary : AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Distance: ${shipping.distanceKm.toStringAsFixed(1)} km',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              if (!shipping.isFree)
                Text(
                  '₹${shipping.fee.toStringAsFixed(0)}',
                  style: AppTextStyles.labelLarge,
                ),
            ],
          ),
          if (!shipping.isFree) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryLightest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Text('💚', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppConstants.charityMessage,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.05);
  }

  Widget _buildPriceBreakdown(CheckoutProvider checkout) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          _priceRow('Item Price', '₹${NumberFormat('#,##0').format(checkout.itemTotal)}'),
          const SizedBox(height: 10),
          _priceRow(
            'Shipping',
            checkout.shipping!.isFree
                ? 'FREE'
                : '₹${NumberFormat('#,##0').format(checkout.shippingFee)}',
            valueColor: checkout.shipping!.isFree ? AppColors.ecoGreen : null,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          _priceRow(
            'Total',
            '₹${NumberFormat('#,##0').format(checkout.grandTotal)}',
            isBold: true,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _priceRow(String label, String value, {bool isBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isBold ? AppTextStyles.labelLarge : AppTextStyles.bodyMedium,
        ),
        Text(
          value,
          style: (isBold ? AppTextStyles.price.copyWith(fontSize: 18) : AppTextStyles.labelLarge)
              .copyWith(color: valueColor),
        ),
      ],
    );
  }

  Future<void> _handlePayment(CheckoutProvider checkout) async {
    final success = await checkout.processPayment();
    if (success && mounted) {
      // Mark product as sold
      context.read<ProductProvider>().markAsSold(widget.productId);
      // Add eco impact
      context.read<EcoProvider>().addCo2Savings(checkout.product!.category);
    }
  }

  Widget _buildOrderConfirmation(CheckoutProvider checkout) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primaryLightest,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.primary,
                size: 56,
              ),
            ).animate().scale(
              begin: const Offset(0, 0),
              end: const Offset(1, 1),
              duration: 600.ms,
              curve: Curves.elasticOut,
            ),

            const SizedBox(height: 24),

            Text('Order Confirmed! 🎉', style: AppTextStyles.h2)
                .animate().fadeIn(delay: 300.ms),

            const SizedBox(height: 12),

            Text(
              'Thank you for your sustainable purchase.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 400.ms),

            const SizedBox(height: 24),

            // Eco impact highlight
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.ecoGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('🌍', style: TextStyle(fontSize: 36)),
                  const SizedBox(height: 8),
                  Text(
                    'You saved ${checkout.product!.co2Saved.toStringAsFixed(0)} kg CO₂!',
                    style: AppTextStyles.h4.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Every item reused helps the planet 🌱',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primaryLighter,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),

            const SizedBox(height: 32),

            CustomButton(
              text: 'Continue Shopping',
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              icon: Icons.shopping_bag_outlined,
            ).animate().fadeIn(delay: 700.ms),
          ],
        ),
      ),
    );
  }
}
