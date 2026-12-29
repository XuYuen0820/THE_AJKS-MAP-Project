// Path: lib/core/models/staff_user.dart
// Ref: 08_mvvm.md > Use Data Models (Dart class instead of raw Map)
class StaffUser {
  final String docId;
  final String staffId;
  final String name;
  final String email;
  final String role;
  final String faculty;
  final bool isActive;
  final String? lastLoginAt;
  final String? avatarPath;

  StaffUser({
    required this.docId,
    required this.staffId,
    required this.name,
    required this.email,
    required this.role,
    required this.faculty,
    this.isActive = true,
    this.lastLoginAt,
    this.avatarPath,
  });

  factory StaffUser.fromMap(Map<String, dynamic> map, String docId) {
    return StaffUser(
      docId: docId,
      staffId: (map['staffId'] ?? map['staffID'] ?? docId).toString().trim(),
      name: (map['name'] ?? '').toString().trim(),
      email: (map['email'] ?? '').toString().trim(),
      role: (map['role'] ?? 'Invigilator').toString().trim(),
      faculty: (map['Faculty'] ?? map['faculty'] ?? '').toString().trim(),
      isActive: map['isActive'] ?? true,
      lastLoginAt: map['lastLoginAt']?.toString(),
      avatarPath: map['avatarBase64'] ?? map['avatarPath'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'staffId': staffId,
      'name': name,
      'email': email,
      'role': role,
      'Faculty': faculty,
      'isActive': isActive,
      'lastLoginAt': lastLoginAt,
      'avatarBase64': avatarPath,
    };
  }
}
