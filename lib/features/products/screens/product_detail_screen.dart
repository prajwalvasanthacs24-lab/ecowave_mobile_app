import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/eco_badge.dart';
import '../../../core/utils/distance_calculator.dart';
import '../providers/product_provider.dart';
import '../models/product_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../ratings/providers/rating_provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

/// Product detail screen with image carousel, seller info, and action buttons.
class ProductDetailScreen extends StatefulWidget {
  final String productId;
  final Function(String productId) onBuyNow;
  final Function(String sellerId, String sellerName, String? sellerPhoto, String productId, String productTitle, String? productImage) onChat;

  const ProductDetailScreen({
    super.key,
    required this.productId,
    required this.onBuyNow,
    required this.onChat,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = context.watch<ProductProvider>().getProductById(widget.productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }

    final auth = context.read<AuthProvider>();
    final isOwnProduct = product.sellerId == auth.currentUser?.id;
    final distance = DistanceCalculator.calculateDistance(
      auth.currentUser?.latitude ?? 12.9352,
      auth.currentUser?.longitude ?? 77.6245,
      product.sellerLat,
      product.sellerLon,
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Image carousel ──
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: AppColors.surface,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: AppColors.surface.withValues(alpha: 0.9),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: AppColors.surface.withValues(alpha: 0.9),
                  child: IconButton(
                    icon: const Icon(Icons.share_outlined, size: 18),
                    onPressed: () {},
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    controller: _pageController,
                    onPageChanged: (i) => setState(() => _currentImageIndex = i),
                    itemCount: product.imageUrls.length,
                    itemBuilder: (_, i) {
                      final url = product.imageUrls[i];
                      if (url.startsWith('/')) {
                        return Image.file(
                          File(url),
                          fit: BoxFit.cover,
                        );
                      }
                      return CachedNetworkImage(
                        imageUrl: url,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: AppColors.surfaceVariant),
                        errorWidget: (_, __, ___) => Container(
                          color: AppColors.primaryLightest,
                          child: const Icon(Icons.image, size: 60, color: AppColors.primary),
                        ),
                      );
                    },
                  ),
                  // Page indicator
                  if (product.imageUrls.length > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(product.imageUrls.length, (i) {
                          return Container(
                            width: _currentImageIndex == i ? 24 : 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: _currentImageIndex == i
                                  ? AppColors.primary
                                  : AppColors.surface.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Content ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tags row
                  Row(
                    children: [
                      _tag(product.category, AppColors.primaryLightest, AppColors.primary),
                      const SizedBox(width: 8),
                      _tag(product.condition, AppColors.surfaceVariant, AppColors.textSecondary),
                      if (product.isSustainable) ...[
                        const SizedBox(width: 8),
                        _tag('♻️ Sustainable', AppColors.primaryLightest, AppColors.ecoLeaf),
                      ],
                    ],
                  ).animate().fadeIn(duration: 400.ms),

                  const SizedBox(height: 16),

                  // Title
                  Text(product.title, style: AppTextStyles.h2)
                      .animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 8),

                  // Price
                  Text(
                    '₹${NumberFormat('#,##0').format(product.price)}',
                    style: AppTextStyles.price,
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 16),

                  // Eco badge
                  EcoBadge(co2Saved: product.co2Saved),

                  const SizedBox(height: 20),

                  // Distance & shipping
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: DistanceCalculator.isFreeShipping(distance)
                          ? AppColors.primaryLightest.withValues(alpha: 0.5)
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: DistanceCalculator.isFreeShipping(distance)
                            ? AppColors.primaryLighter
                            : AppColors.divider,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.local_shipping_outlined,
                          color: DistanceCalculator.isFreeShipping(distance)
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DistanceCalculator.isFreeShipping(distance)
                                    ? '🎉 Free Shipping!'
                                    : 'Shipping: ₹${DistanceCalculator.calculateShippingFee(distance).toStringAsFixed(0)}',
                                style: AppTextStyles.labelLarge.copyWith(
                                  color: DistanceCalculator.isFreeShipping(distance)
                                      ? AppColors.primary
                                      : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${DistanceCalculator.formatDistance(distance)} • ${DistanceCalculator.isFreeShipping(distance) ? 'Seller is nearby' : '💚 Shipping fee goes to charity'}',
                                style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: 20),

                  // Description
                  Text('Description', style: AppTextStyles.h4),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                  ).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 24),

                  // Seller info
                  Text('Seller', style: AppTextStyles.h4),
                  const SizedBox(height: 12),
                  _buildSellerCard(product).animate().fadeIn(delay: 500.ms),

                  const SizedBox(height: 24),

                  // Reviews section
                  _buildReviewsSection(product.sellerId),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Bottom action bar ──
      bottomNavigationBar: isOwnProduct
          ? null
          : Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Chat button
                  Expanded(
                    child: CustomButton(
                      text: 'Chat',
                      isOutlined: true,
                      icon: Icons.chat_bubble_outline_rounded,
                      onPressed: () => widget.onChat(
                        product.sellerId,
                        product.sellerName,
                        product.sellerPhotoUrl,
                        product.id,
                        product.title,
                        product.imageUrls.isNotEmpty ? product.imageUrls.first : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Buy button
                  Expanded(
                    flex: 2,
                    child: CustomButton(
                      text: 'Buy Now',
                      icon: Icons.shopping_cart_outlined,
                      onPressed: () => widget.onBuyNow(product.id),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _tag(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: AppTextStyles.labelSmall.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSellerCard(ProductModel product) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primaryLight, width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: product.sellerPhotoUrl ?? '',
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: AppColors.surfaceVariant),
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.primaryLightest,
                  child: const Icon(Icons.person, size: 24, color: AppColors.primary),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.sellerName, style: AppTextStyles.labelLarge),
                const SizedBox(height: 2),
                Text(
                  product.sellerLocation ?? 'Bangalore',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
        ],
      ),
    );
  }

  Widget _buildReviewsSection(String sellerId) {
    return Consumer<RatingProvider>(
      builder: (context, ratingProvider, _) {
        final reviews = ratingProvider.getReviewsForSeller(sellerId);
        if (reviews.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Seller Reviews', style: AppTextStyles.h4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.warning, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      ratingProvider.getAverageRating(sellerId).toStringAsFixed(1),
                      style: AppTextStyles.labelLarge,
                    ),
                    Text(
                      ' (${reviews.length})',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...reviews.take(3).map((review) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(review.reviewerName, style: AppTextStyles.labelMedium),
                      const Spacer(),
                      RatingBarIndicator(
                        rating: review.rating,
                        itemSize: 14,
                        itemBuilder: (_, __) => const Icon(
                          Icons.star_rounded,
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    review.comment,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )),
          ],
        ).animate().fadeIn(delay: 600.ms);
      },
    );
  }
}
