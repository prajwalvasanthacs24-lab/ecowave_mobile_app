/// In-app notification model.
class NotificationModel {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final String? relatedId; // chatId, orderId, etc.

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    DateTime? createdAt,
    this.isRead = false,
    this.relatedId,
  }) : createdAt = createdAt ?? DateTime.now();

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      body: body,
      type: type,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      relatedId: relatedId,
    );
  }
}

enum NotificationType {
  message,
  order,
  ecoMilestone,
  review,
  general,
}
