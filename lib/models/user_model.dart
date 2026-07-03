class UserModel {
  final int userId;
  final String name;
  final String email;
  final String password;
  final String? studentId;
  final String? department;
  final String? phone;
  final DateTime? createdAt;

  UserModel({
    required this.userId,
    required this.name,
    required this.email,
    required this.password,
    this.studentId,
    this.department,
    this.phone,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      studentId: json['studentId'],
      department: json['department'],
      phone: json['phone'],
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'password': password,
      'studentId': studentId,
      'department': department,
      'phone': phone,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? password,
    String? studentId,
    String? department,
    String? phone,
  }) {
    return UserModel(
      userId: userId,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      studentId: studentId ?? this.studentId,
      department: department ?? this.department,
      phone: phone ?? this.phone,
      createdAt: createdAt,
    );
  }
}