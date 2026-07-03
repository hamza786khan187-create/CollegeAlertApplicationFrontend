// /// Central place for backend configuration.
// ///
// /// IMPORTANT:
// /// - Android Emulator  -> use 10.0.2.2 to reach your PC's localhost
// /// - Physical Device    -> use your PC's LAN IP (e.g. 192.168.1.10) and make
// ///                          sure phone + PC are on the same Wi-Fi
// /// - iOS Simulator      -> localhost works directly
// class ApiConfig {
//   ApiConfig._();

//   /// Change this to match how your ASP.NET Core API is hosted.
//   /// Example if running via `dotnet run` on https://localhost:5001
//   static const String baseUrl = "https://10.0.2.2:5001/api";

//   // ---------------- Endpoints ----------------
//   static const String users = "$baseUrl/users";
//   static const String categories = "$baseUrl/categories";
//   static const String events = "$baseUrl/events";
//   static const String upcomingEvents = "$baseUrl/events/upcoming";
//   static const String eventRegistrations = "$baseUrl/eventregistrations";
//   static const String notifications = "$baseUrl/notifications";
//   static const String reminders = "$baseUrl/reminders";

//   static String userById(int id) => "$users/$id";
//   static String categoryById(int id) => "$categories/$id";
//   static String eventById(int id) => "$events/$id";
//   static String registrationById(int id) => "$eventRegistrations/$id";
//   static String notificationById(int id) => "$notifications/$id";
//   static String notificationMarkRead(int id) => "$notifications/$id/mark-read";
//   static String notificationsByUser(int userId) => "$notifications/user/$userId";
//   static String reminderById(int id) => "$reminders/$id";
// }
/// Central place for backend configuration.
class ApiConfig {
  ApiConfig._();

  // ==========================================
  // Flutter Web (Chrome)
  // ==========================================
  static const String baseUrl = "https://localhost:7110/api";

  // ==========================================
  // USERS
  // ==========================================
  static const String users = "$baseUrl/Users";
  static String userById(int id) => "$users/$id";

  // ==========================================
  // CATEGORIES
  // ==========================================
  static const String categories = "$baseUrl/Categories";
  static String categoryById(int id) => "$categories/$id";

  // ==========================================
  // EVENTS
  // ==========================================
  static const String events = "$baseUrl/Events";
  static String eventById(int id) => "$events/$id";

  // GET: /api/Events/upcoming
  static const String upcomingEvents = "$events/upcoming";

  // ==========================================
  // EVENT REGISTRATIONS
  // ==========================================
  static const String eventRegistrations =
      "$baseUrl/EventRegistrations";

  static String registrationById(int id) =>
      "$eventRegistrations/$id";

  // ==========================================
  // NOTIFICATIONS
  // ==========================================
  static const String notifications =
      "$baseUrl/Notifications";

  static String notificationById(int id) =>
      "$notifications/$id";

  static String notificationsByUser(int userId) =>
      "$notifications/user/$userId";

  static String notificationMarkRead(int id) =>
      "$notifications/$id/read";

  // ==========================================
  // REMINDERS
  // ==========================================
  static const String reminders =
      "$baseUrl/Reminders";

  static String reminderById(int id) =>
      "$reminders/$id";
}