import 'category_model.dart';

class EventModel {
  final int eventId;
  final String title;
  final String? description;
  final int? categoryId;
  final CategoryModel? category;
  final String? location;
  final DateTime eventDate;
  final String eventTime; // stored as "HH:mm:ss" string (TimeSpan on backend)
  final String? organizer;
  final int? createdBy;
  final DateTime? createdAt;

  EventModel({
    required this.eventId,
    required this.title,
    this.description,
    this.categoryId,
    this.category,
    this.location,
    required this.eventDate,
    required this.eventTime,
    this.organizer,
    this.createdBy,
    this.createdAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      eventId: json['eventId'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'],
      categoryId: json['categoryId'],
      category: json['category'] != null ? CategoryModel.fromJson(json['category']) : null,
      location: json['location'],
      eventDate: DateTime.tryParse(json['eventDate'] ?? '') ?? DateTime.now(),
      eventTime: _normalizeTime(json['eventTime']),
      organizer: json['organizer'],
      createdBy: json['createdBy'],
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }

  static String _normalizeTime(dynamic raw) {
    if (raw == null) return '00:00:00';
    final value = raw.toString();
    // Some serializers return "10:00:00" others "10:00:00.0000000"
    return value.length >= 8 ? value.substring(0, 8) : value;
  }

  /// e.g. "10:00 AM"
  String get formattedTime {
    final parts = eventTime.split(':');
    if (parts.length < 2) return eventTime;
    int hour = int.tryParse(parts[0]) ?? 0;
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:$minute $period';
  }

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'location': location,
      'eventDate': eventDate.toIso8601String().split('T').first,
      'eventTime': eventTime,
      'organizer': organizer,
      'createdBy': createdBy,
    };
  }
}