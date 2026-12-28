// Path: lib/core/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';

import '../models/staff_user.dart';

// Ref: 08_mvvm.md > Service Interfaces & Stream-based Services
abstract class AuthService {
  Stream<User?> get authStateChanges;
  Future<void> configureWebPersistence();
  Future<void> login({required String email, required String password});
  Future<void> sendPasswordResetEmail(String email);
  Future<StaffUser> fetchStaffProfile(String email);
  Future<void> signOut();
}
