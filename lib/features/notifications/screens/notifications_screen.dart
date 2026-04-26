import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/notification_provider.dart';
import '../models/notification_model.dart';

/// Notifications screen.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => context.read<NotificationProvider>().markAllAsRead(),
            child: Text(
              'Mark all read',
              style: AppTextStyles.buttonSmall.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          final notifications = provider.notifications;

          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🔔', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 16),
                  Text('No notifications', style: AppTextStyles.h4),
                  const SizedBox(height: 8),
                  Text(
                    'You\'re all caught up!',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              return _buildNotificationTile(notifications[index], provider, index);
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificationTile(NotificationModel notif, NotificationProvider provider, int index) {
    return InkWell(
      onTap: () => provider.markAsRead(notif.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        color: notif.isRead ? Colors.transparent : AppColors.primaryLightest.withValues(alpha: 0.2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _getNotifColor(notif.type).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: _getNotifIcon(notif.type)),
            ),
            const SizedBox(width: 14),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: AppTextStyles.labelLarge.copyWith(
                            fontWeight: notif.isRead ? FontWeight.w500 : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!notif.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif.body,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatTime(notif.createdAt),
                    style: AppTextStyles.labelSmall.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 80).ms).slideX(begin: 0.05);
  }

  Widget _getNotifIcon(NotificationType type) {
    switch (type) {
      case NotificationType.message:
        return const Text('💬', style: TextStyle(fontSize: 20));
      case NotificationType.order:
        return const Text('📦', style: TextStyle(fontSize: 20));
      case NotificationType.ecoMilestone:
        return const Text('🌍', style: TextStyle(fontSize: 20));
      case NotificationType.review:
        return const Text('⭐', style: TextStyle(fontSize: 20));
      case NotificationType.general:
        return const Text('🔔', style: TextStyle(fontSize: 20));
    }
  }

  Color _getNotifColor(NotificationType type) {
    switch (type) {
      case NotificationType.message:
        return AppColors.info;
      case NotificationType.order:
        return AppColors.warning;
      case NotificationType.ecoMilestone:
        return AppColors.ecoGreen;
      case NotificationType.review:
        return AppColors.warning;
      case NotificationType.general:
        return AppColors.textTertiary;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(time);
  }
}
