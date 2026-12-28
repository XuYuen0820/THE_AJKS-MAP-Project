// Path: lib/features/authentication/viewmodels/auth_viewmodel.dart
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/models/staff_user.dart';
import '../../../../core/services/auth_service.dart';

// Ref: 08_mvvm.md > ViewModel & ChangeNotifier | https://docs.flutter.dev/learn/pathway/tutorial/listenable-builder.md
class AuthViewModel extends ChangeNotifier {
  final AuthService _authService;
  StreamSubscription<User?>? _authSub;

  StaffUser? currentUser;
  bool isLoading = true;
  String? errorMessage;

  AuthViewModel(this._authService) {
    _listenToAuthState();
  }

  void _listenToAuthState() {
    _authSub = _authService.authStateChanges.listen((firebaseUser) async {
      final email = firebaseUser?.email;
      if (firebaseUser == null || email == null || email.isEmpty) {
        currentUser = null;
        errorMessage = null;
        isLoading = false;
        notifyListeners();
        return;
      }

      isLoading = true;
      errorMessage = null;
      notifyListeners();

      // Ref: 08_mvvm.md > Discussion #3 (Catch service exceptions in ViewModel and map to UI state)
      try {
        final staff = await _authService.fetchStaffProfile(email);
        if (!staff.isActive) {
          errorMessage = 'This staff account has been deactivated.';
          currentUser = null;
        } else {
          currentUser = staff;
        }
      } catch (e) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        currentUser = null;
      } finally {
        isLoading = false;
        notifyListeners();
      }
    });
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  // Ref: 08_mvvm.md > Discussion #6 (Cancel StreamSubscription on dispose)
  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
