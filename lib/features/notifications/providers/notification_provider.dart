import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../../../data/dummy_data.dart';
import 'package:uuid/uuid.dart';

/// Notification state manager.
class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications => _notifications;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  /// Load notifications.
  void loadNotifications() {
    _notifications = List.from(DummyData.notifications);
    notifyListeners();
  }

  /// Mark single notification as read.
  void markAsRead(String notificationId) {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      notifyListeners();
    }
  }

  /// Mark all as read.
  void markAllAsRead() {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  /// Add a new notification.
  void addNotification({
    required String title,
    required String body,
    required NotificationType type,
    String? relatedId,
  }) {
    _notifications.insert(0, NotificationModel(
      id: const Uuid().v4(),
      title: title,
      body: body,
      type: type,
      relatedId: relatedId,
    ));
    notifyListeners();
  }
}
