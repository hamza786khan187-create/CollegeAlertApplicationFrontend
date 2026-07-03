import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user_model.dart';
import '../models/category_model.dart';
import '../models/event_model.dart';
import '../models/notification_model.dart';
import '../models/reminder_model.dart';
import '../models/registration_model.dart';

/// Thrown when the API returns a non-success status code.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiService {
  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Future<dynamic> _get(String url) async {
    try {
      final res = await http.get(Uri.parse(url), headers: _headers);
      return _handleResponse(res);
    } catch (e) {
      throw ApiException('Could not connect to server. Check ApiConfig.baseUrl.\n$e');
    }
  }

  static Future<dynamic> _post(String url, Map<String, dynamic> body) async {
    try {
      final res = await http.post(Uri.parse(url), headers: _headers, body: jsonEncode(body));
      return _handleResponse(res);
    } catch (e) {
      throw ApiException('Could not connect to server. Check ApiConfig.baseUrl.\n$e');
    }
  }

  static Future<dynamic> _put(String url, Map<String, dynamic> body) async {
    try {
      final res = await http.put(Uri.parse(url), headers: _headers, body: jsonEncode(body));
      return _handleResponse(res);
    } catch (e) {
      throw ApiException('Could not connect to server. Check ApiConfig.baseUrl.\n$e');
    }
  }

  static Future<void> _delete(String url) async {
    try {
      final res = await http.delete(Uri.parse(url), headers: _headers);
      _handleResponse(res);
    } catch (e) {
      throw ApiException('Could not connect to server. Check ApiConfig.baseUrl.\n$e');
    }
  }

  static dynamic _handleResponse(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.body.isEmpty) return null;
      return jsonDecode(res.body);
    }
    String message = 'Something went wrong (${res.statusCode})';
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map && decoded['message'] != null) message = decoded['message'];
    } catch (_) {}
    throw ApiException(message, res.statusCode);
  }

  // ==================== USERS ====================
  static Future<List<UserModel>> getUsers() async {
    final data = await _get(ApiConfig.users) as List;
    return data.map((e) => UserModel.fromJson(e)).toList();
  }

  static Future<UserModel> getUserById(int id) async {
    final data = await _get(ApiConfig.userById(id));
    return UserModel.fromJson(data);
  }

  static Future<UserModel> createUser(UserModel user) async {
    final data = await _post(ApiConfig.users, user.toJson());
    return UserModel.fromJson(data);
  }

  static Future<UserModel> updateUser(UserModel user) async {
    final data = await _put(ApiConfig.userById(user.userId), user.toJson());
    return UserModel.fromJson(data);
  }

  static Future<void> deleteUser(int id) => _delete(ApiConfig.userById(id));

  // ==================== CATEGORIES ====================
  static Future<List<CategoryModel>> getCategories() async {
    final data = await _get(ApiConfig.categories) as List;
    return data.map((e) => CategoryModel.fromJson(e)).toList();
  }

  static Future<CategoryModel> createCategory(String name) async {
    final data = await _post(ApiConfig.categories, {'categoryName': name});
    return CategoryModel.fromJson(data);
  }

  static Future<CategoryModel> updateCategory(CategoryModel category) async {
    final data = await _put(ApiConfig.categoryById(category.categoryId), category.toJson());
    return CategoryModel.fromJson(data);
  }

  static Future<void> deleteCategory(int id) => _delete(ApiConfig.categoryById(id));

  // ==================== EVENTS ====================
  static Future<List<EventModel>> getEvents() async {
    final data = await _get(ApiConfig.events) as List;
    return data.map((e) => EventModel.fromJson(e)).toList();
  }

  static Future<List<EventModel>> getUpcomingEvents() async {
    final data = await _get(ApiConfig.upcomingEvents) as List;
    return data.map((e) => EventModel.fromJson(e)).toList();
  }

  static Future<EventModel> getEventById(int id) async {
    final data = await _get(ApiConfig.eventById(id));
    return EventModel.fromJson(data);
  }

  static Future<EventModel> createEvent(EventModel event) async {
    final data = await _post(ApiConfig.events, event.toJson());
    return EventModel.fromJson(data);
  }

  static Future<EventModel> updateEvent(EventModel event) async {
    final data = await _put(ApiConfig.eventById(event.eventId), event.toJson());
    return EventModel.fromJson(data);
  }

  static Future<void> deleteEvent(int id) => _delete(ApiConfig.eventById(id));

  // ==================== EVENT REGISTRATIONS ====================
  static Future<List<RegistrationModel>> getRegistrations() async {
    final data = await _get(ApiConfig.eventRegistrations) as List;
    return data.map((e) => RegistrationModel.fromJson(e)).toList();
  }

  static Future<RegistrationModel> registerForEvent(int eventId, int userId) async {
    final data = await _post(ApiConfig.eventRegistrations, {'eventId': eventId, 'userId': userId});
    return RegistrationModel.fromJson(data);
  }

  static Future<void> cancelRegistration(int registrationId) =>
      _delete(ApiConfig.registrationById(registrationId));

  // ==================== NOTIFICATIONS ====================
  static Future<List<NotificationModel>> getNotificationsForUser(int userId) async {
    final data = await _get(ApiConfig.notificationsByUser(userId)) as List;
    return data.map((e) => NotificationModel.fromJson(e)).toList();
  }

  static Future<void> markNotificationAsRead(int id) async {
    await _put(ApiConfig.notificationMarkRead(id), {});
  }

  static Future<NotificationModel> createNotification({
    required int eventId,
    required int userId,
    required String message,
  }) async {
    final data = await _post(ApiConfig.notifications, {
      'eventId': eventId,
      'userId': userId,
      'message': message,
      'isRead': false,
    });
    return NotificationModel.fromJson(data);
  }

  // ==================== REMINDERS ====================
  static Future<List<ReminderModel>> getReminders() async {
    final data = await _get(ApiConfig.reminders) as List;
    return data.map((e) => ReminderModel.fromJson(e)).toList();
  }

  static Future<ReminderModel> createReminder({
    required int eventId,
    required int userId,
    int remindBeforeMinutes = 60,
  }) async {
    final data = await _post(ApiConfig.reminders, {
      'eventId': eventId,
      'userId': userId,
      'remindBeforeMinutes': remindBeforeMinutes,
      'isActive': true,
    });
    return ReminderModel.fromJson(data);
  }

  static Future<void> deleteReminder(int id) => _delete(ApiConfig.reminderById(id));
}