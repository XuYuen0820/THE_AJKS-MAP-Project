import 'package:flutter/foundation.dart';

import '../../../core/models/staff_user.dart';
import '../../../core/services/auth_service.dart';
import '../../collection_assignment/models/collection_area_assignment.dart';
import '../../collection_assignment/services/collection_assignment_service.dart';
import '../../profile/services/profile_service.dart';

class DashboardViewModel extends ChangeNotifier {
  final AuthService _authService;
  final ProfileService _profileService;
  final CollectionAssignmentService _assignmentService;

  StaffUser? _user;
  String? _errorMessage;
  List<CollectionAreaAssignment> _myAssignments = [];
  bool _loadingAssignments = false;
  int _examRefreshToken = 0;

  StaffUser get user => _user!;
  String? get errorMessage => _errorMessage;
  List<CollectionAreaAssignment> get myAssignments => _myAssignments;
  bool get loadingAssignments => _loadingAssignments;
  int get examRefreshToken => _examRefreshToken;

  DashboardViewModel(
    this._authService,
    this._profileService,
    this._assignmentService,
  );

  void initUser(StaffUser initialUser) {
    _user = initialUser;
  }

  void updateUser(StaffUser updated) {
    _user = updated;
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    try {
      _user = await _profileService.fetchCurrentProfile();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadMyAssignedZones({String examId = 'exam001'}) async {
    _loadingAssignments = true;
    notifyListeners();
    try {
      final zones = await _assignmentService.fetchAssignments(
        examId: examId,
        currentUser: user,
      );
      _myAssignments = zones
          .where((z) => z.collectorStaffId == user.staffId)
          .toList();
    } catch (_) {
    } finally {
      _loadingAssignments = false;
      _examRefreshToken++;
      notifyListeners();
    }
  }

  Future<bool> signOut() async {
    _errorMessage = null;
    try {
      await _authService.signOut();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
