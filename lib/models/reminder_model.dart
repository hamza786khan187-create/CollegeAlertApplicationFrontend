class ReminderModel {
  final int reminderId;
  final int eventId;
  final int userId;
  final int remindBeforeMinutes;
  final bool isActive;

  ReminderModel({
    required this.reminderId,
    required this.eventId,
    required this.userId,
    required this.remindBeforeMinutes,
    required this.isActive,
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      reminderId: json['reminderId'] ?? 0,
      eventId: json['eventId'] ?? 0,
      userId: json['userId'] ?? 0,
      remindBeforeMinutes: json['remindBeforeMinutes'] ?? 60,
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reminderId': reminderId,
      'eventId': eventId,
      'userId': userId,
      'remindBeforeMinutes': remindBeforeMinutes,
      'isActive': isActive,
    };
  }
}