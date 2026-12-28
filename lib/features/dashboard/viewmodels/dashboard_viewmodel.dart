// Path: lib/features/dashboard/viewmodels/dashboard_viewmodel.dart
import 'package:flutter/foundation.dart';

import '../../../core/models/staff_user.dart';
import '../../../core/services/auth_service.dart';
import '../../collection_assignment/models/collection_area_assignment.dart';
import '../../collection_assignment/services/collection_assignment_service.dart';
import '../../hall_chat/models/hall_chat_models.dart';
import '../../hall_chat/services/hall_chat_service.dart';
import '../../profile/services/profile_service.dart';

// Ref: 08_mvvm.md > ViewModel & ChangeNotifier | https://docs.flutter.dev/learn/pathway/tutorial/listenable-builder.md
class DashboardViewModel extends ChangeNotifier {
  static const String _ongoingExamId = 'exam003';

  final AuthService _authService;
  final ProfileService _profileService;
  final CollectionAssignmentService _assignmentService;
  final HallChatService _hallChatService;

  StaffUser? _user;
  String? _errorMessage;
  List<CollectionAreaAssignment> _myAssignments = [];
  bool _loadingAssignments = false;

  List<ExamSessionInfo> _exams = [];
  Map<String, List<HallChatMember>> _membersByExamId = {};
  bool _loadingExams = true;
  String? _examsError;

  StaffUser get user => _user!;
  String? get errorMessage => _errorMessage;
  List<CollectionAreaAssignment> get myAssignments => _myAssignments;
  bool get loadingAssignments => _loadingAssignments;

  List<ExamSessionInfo> get exams => _exams;
  Map<String, List<HallChatMember>> get membersByExamId => _membersByExamId;
  bool get loadingExams => _loadingExams;
  String? get examsError => _examsError;

  DashboardViewModel(
    this._authService,
    this._profileService,
    this._assignmentService,
    this._hallChatService,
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

  Future<void> loadMyAssignedZones({String examId = _ongoingExamId}) async {
    _loadingAssignments = true;
    notifyListeners();
    try {
      final allZones = await _assignmentService.fetchAssignments(
        examId: examId,
        currentUser: user,
      );
      _myAssignments = allZones
          .where(
            (z) => z.examId == examId && z.collectorStaffId == user.staffId,
          )
          .toList();
    } catch (_) {
    } finally {
      _loadingAssignments = false;
      notifyListeners();
    }
  }

  // Ref: 08_mvvm.md > Discussion #2 & #6 (Manage loading/data/error state in ViewModel + notifyListeners)
  Future<void> loadExams() async {
    _loadingExams = true;
    _examsError = null;
    notifyListeners();

    try {
      final role = user.role.trim().toLowerCase();
      final isAdminOrLead = role == 'admin' || role == 'lead invigilator';
      final myStaffId = user.staffId.trim();

      final fetchedExams = isAdminOrLead
          ? await _hallChatService.fetchAllExams()
          : await _hallChatService.fetchAssignedExams(myStaffId);

      final filteredExams = isAdminOrLead
          ? fetchedExams
          : fetchedExams.where((exam) {
              if (exam.examId == _ongoingExamId) return true;
              return exam.sectionInvigilators.values.any(
                (id) => id.trim() == myStaffId,
              );
            }).toList();

      filteredExams.sort((a, b) {
        final aOngoing = a.examId == _ongoingExamId;
        final bOngoing = b.examId == _ongoingExamId;
        if (aOngoing != bOngoing) return aOngoing ? -1 : 1;
        return a.examId.compareTo(b.examId);
      });

      final membersMap = <String, List<HallChatMember>>{};
      for (final exam in filteredExams) {
        membersMap[exam.examId] = await _hallChatService.fetchAssignedMembers(
          examId: exam.examId,
          assignedStaffIds: exam.assignedStaffIds,
        );
      }

      _exams = filteredExams;
      _membersByExamId = membersMap;
    } catch (e) {
      _examsError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _loadingExams = false;
      notifyListeners();
    }
  }

  // Ref: 08_mvvm.md > Discussion #8 (Expose Stream from Service through ViewModel to View)
  Stream<int> streamMessageCount(String examId) {
    return _hallChatService.streamMessageCount(examId);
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
