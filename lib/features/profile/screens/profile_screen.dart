import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/utils/eco_calculator.dart';
import '../../auth/providers/auth_provider.dart';
import '../../eco_impact/providers/eco_provider.dart';
import '../../products/providers/product_provider.dart';
import '../../ratings/providers/rating_provider.dart';

/// Profile dashboard with user info, listings, purchases, and eco impact.
class ProfileScreen extends StatelessWidget {
  final VoidCallback onSignOut;

  const ProfileScreen({super.key, required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer4<AuthProvider, EcoProvider, ProductProvider, RatingProvider>(
        builder: (context, auth, eco, products, ratings, _) {
          final user = auth.currentUser;
          if (user == null) return const SizedBox.shrink();

          final myListings = products.getProductsBySeller(user.id);
          final sellerReviews = ratings.getReviewsForSeller(user.id);

          return CustomScrollView(
            slivers: [
              // ── Profile header ──
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 24),
                  decoration: const BoxDecoration(
                    gradient: AppColors.ecoGradient,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                  ),
                  child: Column(
                    children: [
                      // Top bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Profile',
                            style: AppTextStyles.h3.copyWith(color: Colors.white),
                          ),
                          IconButton(
                            onPressed: () => _showSettingsSheet(context),
                            icon: const Icon(Icons.settings_outlined, color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Avatar
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(21),
                          child: CachedNetworkImage(
                            imageUrl: user.photoUrl ?? '',
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(color: AppColors.primaryLight),
                            errorWidget: (_, __, ___) => Container(
                              color: AppColors.primaryLight,
                              child: const Icon(Icons.person, size: 40, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        user.name,
                        style: AppTextStyles.h3.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.location_on_outlined, size: 14, color: AppColors.primaryLighter),
                          const SizedBox(width: 4),
                          Text(
                            user.location ?? 'Bangalore',
                            style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryLighter),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (sellerReviews.isNotEmpty)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.star_rounded, size: 16, color: AppColors.warning),
                            const SizedBox(width: 4),
                            Text(
                              '${ratings.getAverageRating(user.id).toStringAsFixed(1)} (${sellerReviews.length} reviews)',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.primaryLighter,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 6),
                      Text(
                        'Member since ${DateFormat('MMM yyyy').format(user.createdAt)}',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primaryLighter.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Eco Stats Grid ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('🌍 Your Eco Impact', style: AppTextStyles.h4),
                      const SizedBox(height: 4),
                      Text(
                        EcoCalculator.getEcoTip(eco.stats.totalCo2Saved),
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.ecoLeaf),
                      ),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildListDelegate([
                    StatCard(
                      emoji: '🌿',
                      value: '${eco.stats.totalCo2Saved.toStringAsFixed(0)} kg',
                      title: 'CO₂ Saved',
                      backgroundColor: AppColors.primaryLightest.withValues(alpha: 0.3),
                    ),
                    StatCard(
                      emoji: '♻️',
                      value: '${eco.stats.itemsReused}',
                      title: 'Items Reused',
                    ),
                    StatCard(
                      emoji: '🌳',
                      value: '${eco.stats.treesEquivalent}',
                      title: 'Trees Equivalent',
                      backgroundColor: AppColors.primaryLightest.withValues(alpha: 0.3),
                    ),
                    StatCard(
                      emoji: '🛍️',
                      value: '${eco.stats.itemsBought + eco.stats.itemsSold}',
                      title: 'Transactions',
                    ),
                  ]),
                ),
              ),

              // ── CO2 by Category Chart ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CO₂ by Category', style: AppTextStyles.h4),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 200,
                        child: _buildCo2Chart(eco),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 400.ms),
              ),

              // ── My Listings ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('My Listings (${myListings.length})', style: AppTextStyles.h4),
                    ],
                  ),
                ),
              ),

              if (myListings.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'No listings yet. Start selling!',
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = myListings[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: product.imageUrls.first,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(width: 50, height: 50, color: AppColors.surfaceVariant),
                            errorWidget: (_, __, ___) => Container(
                              width: 50, height: 50,
                              color: AppColors.primaryLightest,
                              child: const Icon(Icons.image, size: 20),
                            ),
                          ),
                        ),
                        title: Text(product.title, style: AppTextStyles.labelMedium),
                        subtitle: Text(
                          '₹${NumberFormat('#,##0').format(product.price)} • ${product.isSold ? 'SOLD' : 'Active'}',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: product.isSold ? AppColors.error : AppColors.ecoGreen,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                      ).animate().fadeIn(delay: (index * 100).ms);
                    },
                    childCount: myListings.length,
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCo2Chart(EcoProvider eco) {
    final entries = eco.stats.co2ByCategory.entries.toList();
    if (entries.isEmpty) {
      return Center(child: Text('No data yet', style: AppTextStyles.bodySmall));
    }

    final colors = [
      AppColors.primary,
      AppColors.primaryLight,
      AppColors.accentLight,
      AppColors.ecoGreen,
      AppColors.warning,
      AppColors.info,
    ];

    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 36,
              sections: entries.asMap().entries.map((e) {
                final idx = e.key;
                final entry = e.value;
                return PieChartSectionData(
                  value: entry.value,
                  color: colors[idx % colors.length],
                  radius: 40,
                  title: '${entry.value.toStringAsFixed(0)}',
                  titleStyle: AppTextStyles.labelSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: entries.asMap().entries.map((e) {
            final idx = e.key;
            final entry = e.value;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: colors[idx % colors.length],
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    entry.key,
                    style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Edit Profile'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & Support'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About Ecowave'),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),
            CustomButton(
              text: 'Sign Out',
              isOutlined: true,
              icon: Icons.logout_rounded,
              onPressed: () {
                Navigator.pop(context);
                onSignOut();
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
