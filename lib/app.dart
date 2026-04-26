import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_text_styles.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/products/screens/product_detail_screen.dart';
import 'features/products/screens/add_product_screen.dart';
import 'features/checkout/screens/checkout_screen.dart';
import 'features/chat/screens/chat_list_screen.dart';
import 'features/chat/screens/chat_screen.dart';
import 'features/chat/providers/chat_provider.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/notifications/screens/notifications_screen.dart';
import 'features/notifications/providers/notification_provider.dart';

/// Root app widget that handles auth state and routing.
class EcowaveApp extends StatefulWidget {
  const EcowaveApp({super.key});

  @override
  State<EcowaveApp> createState() => _EcowaveAppState();
}

class _EcowaveAppState extends State<EcowaveApp> {
  bool _showSignUp = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (!auth.isLoggedIn) {
          return _showSignUp
              ? SignupScreen(onSignIn: () => setState(() => _showSignUp = false))
              : LoginScreen(onSignUp: () => setState(() => _showSignUp = true));
        }
        return const MainShell();
      },
    );
  }
}

/// Main app shell with bottom navigation.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().loadNotifications();
      context.read<ChatProvider>().loadConversations();
    });
  }

  void _onTabTap(int index) {
    setState(() => _currentIndex = index);
  }

  void _navigateToProduct(String productId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          productId: productId,
          onBuyNow: (id) => _navigateToCheckout(id),
          onChat: (sellerId, sellerName, sellerPhoto, productId, productTitle, productImage) async {
            final chatProvider = context.read<ChatProvider>();
            final chatId = await chatProvider.startConversation(
              otherUserId: sellerId,
              otherUserName: sellerName,
              otherUserPhotoUrl: sellerPhoto,
              productId: productId,
              productTitle: productTitle,
              productImageUrl: productImage,
            );
            if (chatId != null && mounted) {
              _navigateToChat(chatId, sellerName, sellerId);
            }
          },
        ),
      ),
    );
  }

  void _navigateToCheckout(String productId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(productId: productId),
      ),
    );
  }

  void _navigateToAddProduct() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AddProductScreen(),
      ),
    );
  }

  void _navigateToNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  void _navigateToChat(String chatId, String otherUserName, String receiverId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          chatId: chatId, 
          otherUserName: otherUserName,
          receiverId: receiverId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            onProductTap: _navigateToProduct,
            onNotificationsTap: _navigateToNotifications,
          ),
          ChatListScreen(
            onChatTap: (chatId, name, receiverId) => _navigateToChat(chatId, name, receiverId),
          ),
          const SizedBox.shrink(),
          ProfileScreen(
            onSignOut: () {
              context.read<AuthProvider>().signOut();
            },
          ),
        ],
      ),

      // ── Aesthetic Floating Bottom Navigation ──
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildNavItem(0, Icons.home_rounded, Icons.home_outlined, 'Home'),
                      _buildNavItem(1, Icons.chat_bubble_rounded, Icons.chat_bubble_outline_rounded, 'Chat', badgeCount: context.watch<ChatProvider>().totalUnreadCount),
                      _buildAddNavItem(),
                      _buildNavItem(3, Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon, String label, {int badgeCount = 0}) {
    final isActive = _currentIndex == index;
    return InkWell(
      onTap: () => _onTabTap(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isActive ? activeIcon : inactiveIcon,
                  color: isActive ? AppColors.primary : AppColors.textTertiary,
                  size: 24,
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surface, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: isActive ? AppColors.primary : AppColors.textTertiary,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                fontSize: 10,
              ),
            ),
            // Active indicator dot
            if (isActive)
              Container(
                width: 4,
                height: 4,
                margin: const EdgeInsets.only(top: 2),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ).animate().scale(
                begin: const Offset(0, 0),
                end: const Offset(1, 1),
                duration: 200.ms,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddNavItem() {
    return InkWell(
      onTap: _navigateToAddProduct,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.add_circle_outline_rounded,
                  color: AppColors.textTertiary,
                  size: 24,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Sell',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w400,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
