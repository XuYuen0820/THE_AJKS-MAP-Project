// Path: lib/features/answer_script_collection/viewmodels/answer_script_collection_viewmodel.dart
import 'package:flutter/foundation.dart';

import '../../../core/models/staff_user.dart';
import '../../collection_assignment/models/collection_area_assignment.dart';
import '../services/answer_script_collection_service.dart';

// Ref: 08_mvvm.md > ViewModel & ChangeNotifier | https://docs.flutter.dev/learn/pathway/tutorial/listenable-builder.md
class AnswerScriptCollectionViewModel extends ChangeNotifier {
  final AnswerScriptCollectionService _service;

  AnswerScriptCollectionViewModel(this._service);

  late StaffUser currentUser;
  String examId = 'exam003';

  ExamSessionInfo? examInfo;
  List<CollectionAreaAssignment> myAssignments = [];
  List<SeatStudent> _allStudents = [];

  String selectedSection = '';
  bool isLoading = false;
  String? errorMessage;
  final Set<String> _updatingStudentIds = {};

  bool get isAdmin => currentUser.role.trim().toLowerCase() == 'admin';

  bool get isLeadInvigilator =>
      currentUser.role.trim().toLowerCase() == 'lead invigilator';

  bool get canViewAllSections => isAdmin || isLeadInvigilator;

  bool get isDKHall => (examInfo?.hallType ?? '').toUpperCase() == 'DK';

  bool get isOngoingExam => (examInfo?.canAssignSeats ?? false) || isDKHall;

  bool get isDKAllTab => isDKHall && selectedSection == 'DK_ALL';

  bool get isAssignedZoneTab =>
      (isLeadInvigilator || !canViewAllSections) &&
      selectedSection == 'ASSIGNED';

  bool get canSubmitScripts => !isAdmin;

  /// Reads the assigned section for non-lead invigilators on upcoming BT/MPK exams
  /// directly from Firestore's `sectionInvigilators` map.
  String? get assignedSectionForUser {
    if (canViewAllSections || isOngoingExam) return null;

    final map = examInfo?.sectionInvigilators;
    if (map == null || map.isEmpty) return null;

    final myStaffId = currentUser.staffId.trim();
    for (final entry in map.entries) {
      if (entry.value.trim() == myStaffId) {
        return entry.key;
      }
    }
    return null;
  }

  Set<int>? get visibleSeatFilter {
    if (isOngoingExam && (!canViewAllSections || isAssignedZoneTab)) {
      final seats = <int>{};
      for (final z in myAssignments) {
        for (int s = z.seatStart; s <= z.seatEnd; s++) {
          seats.add(s);
        }
      }
      return seats;
    }
    return null;
  }

  void init({required StaffUser user, String targetExamId = 'exam003'}) {
    currentUser = user;
    examId = targetExamId;
  }

  String _normalizeSection(String raw) {
    final trimmed = raw.trim();
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isNotEmpty) {
      final numVal = int.tryParse(digits);
      if (numVal != null) return numVal.toString();
    }
    return trimmed;
  }

  /// Only returns the sections declared on the exam document itself
  /// (so e.g. BT 1 "5, 6" never leaks stray Section 3/4 student records).
  List<String> get availableSections {
    final set = <String>{};
    if (examInfo != null && examInfo!.section.trim().isNotEmpty) {
      for (final part in examInfo!.section.split(',')) {
        final normalized = _normalizeSection(part);
        if (normalized.isNotEmpty) set.add(normalized);
      }
      final list = set.toList()
        ..sort((a, b) {
          final na = int.tryParse(a);
          final nb = int.tryParse(b);
          if (na != null && nb != null) return na.compareTo(nb);
          return a.compareTo(b);
        });
      return list;
    }

    // Fallback only if examInfo.section is empty
    for (final s in _allStudents) {
      final normalized = _normalizeSection(s.section);
      if (normalized.isNotEmpty) set.add(normalized);
    }
    final list = set.toList()..sort();
    return list;
  }

  void setSectionFilter(String section) {
    selectedSection = section;
    notifyListeners();
  }

  List<SeatStudent> get visibleStudents {
    // 1. Lead Invigilator & Admin: unchanged
    if (canViewAllSections) {
      if (isAssignedZoneTab) {
        if (myAssignments.isEmpty) return [];
        return _allStudents
            .where(
              (s) => myAssignments.any((a) => a.containsSeat(s.seatNumber)),
            )
            .toList();
      }
      if (isDKAllTab || selectedSection.isEmpty) return _allStudents;
      final target = _normalizeSection(selectedSection);
      return _allStudents
          .where((s) => _normalizeSection(s.section) == target)
          .toList();
    }

    // 2. Non-lead Invigilator on Upcoming BT/MPK: show assigned section only
    if (!isOngoingExam) {
      final assignedSec = assignedSectionForUser;
      if (assignedSec != null) {
        final target = _normalizeSection(assignedSec);
        return _allStudents
            .where((s) => _normalizeSection(s.section) == target)
            .toList();
      }
      return [];
    }

    // 3. Non-lead Invigilator on Ongoing DK: show assigned collection zone
    if (myAssignments.isEmpty) return [];
    return _allStudents
        .where((s) => myAssignments.any((a) => a.containsSeat(s.seatNumber)))
        .toList();
  }

  int get seatStart {
    if (isOngoingExam && (!canViewAllSections || isAssignedZoneTab)) {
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
    if (isOngoingExam && (!canViewAllSections || isAssignedZoneTab)) {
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
    if (isOngoingExam && (!canViewAllSections || isAssignedZoneTab)) {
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

  bool isSeatInMyZone(int seatNumber) {
    return myAssignments.any((a) => a.containsSeat(seatNumber));
  }

  bool isUpdatingStudent(String studentDocId) {
    return _updatingStudentIds.contains(studentDocId);
  }

  SeatStudent? getStudentAtSeat(int seatNumber) {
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
      examInfo = (await _service.fetchExamInfo(examId)) as ExamSessionInfo?;
      if (!isAdmin) {
        myAssignments = (await _service.fetchMyAssignments(
          examId: examId,
          staffId: currentUser.staffId,
        )).cast<CollectionAreaAssignment>();
      } else {
        myAssignments = [];
      }
      _allStudents = (await _service.fetchExamStudents(examId)).cast<SeatStudent>();

      if (isDKHall) {
        if (!canViewAllSections) {
          selectedSection = 'ASSIGNED';
        } else if (selectedSection != 'DK_ALL' &&
            selectedSection != 'ASSIGNED') {
          selectedSection = 'DK_ALL';
        }
      } else if (canViewAllSections &&
          availableSections.isNotEmpty &&
          selectedSection != 'ASSIGNED' &&
          !availableSections.contains(selectedSection)) {
        selectedSection = availableSections.first;
      } else if (!canViewAllSections && assignedSectionForUser != null) {
        selectedSection = assignedSectionForUser!;
      }
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> setScriptCollected({
    required SeatStudent student,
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