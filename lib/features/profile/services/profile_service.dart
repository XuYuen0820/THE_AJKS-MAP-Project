// Path: lib/features/profile/services/profile_service.dart
import 'dart:typed_data';

import '../../../core/models/staff_user.dart';

// Ref: 08_mvvm.md > Service Interfaces
abstract class ProfileService {
  Future<StaffUser> fetchCurrentProfile();
  Future<StaffUser> updateProfile({
    required StaffUser currentUser,
    required String newPassword,
    Uint8List? avatarBytes,
  });
}
