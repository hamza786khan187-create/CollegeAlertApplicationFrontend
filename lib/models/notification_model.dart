import 'event_model.dart';

class NotificationModel {
  final int notificationId;
  final int eventId;
  final EventModel? event;
  final int userId;
  final String message;
  final bool isRead;
  final DateTime? sentAt;

  NotificationModel({
    required this.notificationId,
    required this.eventId,
    this.event,
    required this.userId,
    required this.message,
    required this.isRead,
    this.sentAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      notificationId: json['notificationId'] ?? 0,
      eventId: json['eventId'] ?? 0,
      event: json['event'] != null ? EventModel.fromJson(json['event']) : null,
      userId: json['userId'] ?? 0,
      message: json['message'] ?? '',
      isRead: json['isRead'] ?? false,
      sentAt: json['sentAt'] != null ? DateTime.tryParse(json['sentAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notificationId': notificationId,
      'eventId': eventId,
      'userId': userId,
      'message': message,
      'isRead': isRead,
    };
  }
}