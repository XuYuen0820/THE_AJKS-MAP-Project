import 'package:flutter/foundation.dart';

import '../../../core/models/staff_user.dart';
import '../models/script_collection_models.dart';
import '../services/answer_script_collection_service.dart';

class AnswerScriptCollectionViewModel extends ChangeNotifier {
  final AnswerScriptCollectionService _service;

  AnswerScriptCollectionViewModel(this._service);

  late StaffUser currentUser;
  String examId = 'exam001';

  ScriptExamInfo? examInfo;
  List<ScriptZoneAssignment> myAssignments = [];
  List<ScriptSeatStudent> _allStudents = [];

  String selectedSection = 'ALL';
  bool isLoading = false;
  String? errorMessage;
  final Set<String> _updatingStudentIds = {};

  bool get isAdmin => currentUser.role.trim().toLowerCase() == 'admin';

  bool get isLeadInvigilator =>
      currentUser.role.trim().toLowerCase() == 'lead invigilator';

  bool get canViewAllSections => isAdmin || isLeadInvigilator;

  bool get isAssignedZoneTab =>
      isLeadInvigilator && selectedSection == 'ASSIGNED';

  bool get canSubmitScripts => !isAdmin;

  void init({required StaffUser user, String targetExamId = 'exam001'}) {
    currentUser = user;
    examId = targetExamId;
  }

  List<String> get availableSections {
    final set = <String>{};
    if (examInfo != null && examInfo!.section.isNotEmpty) {
      for (final part in examInfo!.section.split(',')) {
        final clean = part.trim();
        if (clean.isNotEmpty) set.add(clean);
      }
    }
    for (final s in _allStudents) {
      if (s.section.isNotEmpty) set.add(s.section.trim());
    }
    final list = set.toList()..sort();
    return list;
  }

  void setSectionFilter(String section) {
    selectedSection = section;
    notifyListeners();
  }

  List<ScriptSeatStudent> get visibleStudents {
    if (!canViewAllSections || isAssignedZoneTab) {
      if (myAssignments.isEmpty) return [];
      return _allStudents
          .where((s) => myAssignments.any((a) => a.containsSeat(s.seatNumber)))
          .toList();
    }
    if (selectedSection == 'ALL') return _allStudents;
    return _allStudents
        .where((s) => s.section.trim() == selectedSection)
        .toList();
  }

  int get seatStart {
    if (!canViewAllSections || isAssignedZoneTab) {
      if (myAssignments.isEmpty) return 1;
      return myAssignments
          .map((a) => a.seatStart)
          .reduce((a, b) => a < b ? a : b);
    }
    if (visibleStudents.isNotEmpty) {
      return visibleStudents
          .map((s) => s.seatNumber)
          .reduce((a, b) => a < b ? a : b);
    }
    return 1;
  }

  int get seatEnd {
    if (!canViewAllSections || isAssignedZoneTab) {
      if (myAssignments.isEmpty) return 0;
      return myAssignments
          .map((a) => a.seatEnd)
          .reduce((a, b) => a > b ? a : b);
    }
    if (visibleStudents.isNotEmpty) {
      return visibleStudents
          .map((s) => s.seatNumber)
          .reduce((a, b) => a > b ? a : b);
    }
    return 0;
  }

  int get totalVisibleSeats {
    if (!canViewAllSections || isAssignedZoneTab) {
      return myAssignments.fold(
        0,
        (sum, zone) => sum + (zone.seatEnd - zone.seatStart + 1),
      );
    }
    if (seatEnd < seatStart) return 0;
    return (seatEnd - seatStart) + 1;
  }

  int get collectedCount {
    return visibleStudents.where((s) => s.scriptCollected).length;
  }

  String get assignedRangesLabel {
    return myAssignments.map((z) => z.formattedRange).join(', ');
  }

  bool isSeatVisible(int seatNumber) {
    if (!canViewAllSections || isAssignedZoneTab) {
      return myAssignments.any((a) => a.containsSeat(seatNumber));
    }
    return seatNumber >= seatStart && seatNumber <= seatEnd;
  }

  bool isSeatInMyZone(int seatNumber) {
    return myAssignments.any((a) => a.containsSeat(seatNumber));
  }

  bool isUpdatingStudent(String studentDocId) {
    return _updatingStudentIds.contains(studentDocId);
  }

  ScriptSeatStudent? getStudentAtSeat(int seatNumber) {
    for (final s in visibleStudents) {
      if (s.seatNumber == seatNumber) return s;
    }
    return null;
  }

  Future<void> loadData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      examInfo = await _service.fetchExamInfo(examId);
      if (!isAdmin) {
        myAssignments = await _service.fetchMyAssignments(
          examId: examId,
          staffId: currentUser.staffId,
        );
      } else {
        myAssignments = [];
      }
      _allStudents = await _service.fetchExamStudents(examId);
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> setScriptCollected({
    required ScriptSeatStudent student,
    required bool collected,
  }) async {
    if (!canSubmitScripts) {
      return 'Admins have view-only access to script submission status.';
    }
    if (!isSeatInMyZone(student.seatNumber)) {
      return 'You can only update script submission for seats assigned to you.';
    }
    if (_updatingStudentIds.contains(student.docId)) return null;

    _updatingStudentIds.add(student.docId);
    notifyListeners();

    try {
      await _service.updateScriptCollected(
        studentDocId: student.docId,
        scriptCollected: collected,
      );

      final idx = _allStudents.indexWhere((s) => s.docId == student.docId);
      if (idx != -1) {
        _allStudents[idx] = _allStudents[idx].copyWith(
          scriptCollected: collected,
        );
      }
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      _updatingStudentIds.remove(student.docId);
      notifyListeners();
    }
  }
}
