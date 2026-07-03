class RegistrationModel {
  final int registrationId;
  final int eventId;
  final int userId;
  final DateTime? registeredAt;

  RegistrationModel({
    required this.registrationId,
    required this.eventId,
    required this.userId,
    this.registeredAt,
  });

  factory RegistrationModel.fromJson(Map<String, dynamic> json) {
    return RegistrationModel(
      registrationId: json['registrationId'] ?? 0,
      eventId: json['eventId'] ?? 0,
      userId: json['userId'] ?? 0,
      registeredAt: json['registeredAt'] != null ? DateTime.tryParse(json['registeredAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'eventId': eventId, 'userId': userId};
  }
}