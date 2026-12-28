// Path: lib/features/attendance_record/viewmodels/attendance_viewmodel.dart
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/attendance_model.dart';
import '../services/attendance_service.dart';

enum AttendanceLayoutMode { seatLayout, listLayout }

// Ref: 08_mvvm.md > ViewModel & ChangeNotifier | https://docs.flutter.dev/learn/pathway/tutorial/listenable-builder.md
class AttendanceViewModel extends ChangeNotifier {
  final AttendanceService _service;

  AttendanceViewModel(this._service);

  String sessionId = '';
  String sectionId = '';

  bool isLoading = true;
  bool _layoutLoaded = false;
  bool _attendanceLoaded = false;
  String? error;
  List<AttendanceRecord> allRecords = [];
  AttendanceLayoutMode layoutMode = AttendanceLayoutMode.seatLayout;

  String selectedSection = '';
  List<String> availableSections = [];
  String searchQuery = '';

  String hallType = 'BT';
  int examRows = 10;
  int examColumns = 7;
  List<int> aisleAfterRows = const [];
  List<int> aisleAfterColumns = const [1, 4];

  StreamSubscription<List<AttendanceRecord>>? _subscription;

  bool get isDKHall => hallType.toUpperCase() == 'DK';

  /// Only ongoing DK exams can have attendance marked/updated.
  bool get isOngoingExam => isDKHall;

  void init({
    required String sessionId,
    required String sectionId,
    required String sectionCode,
    AttendanceLayoutMode initialMode = AttendanceLayoutMode.seatLayout,
  }) {
    this.sessionId = sessionId;
    this.sectionId = sectionId;
    layoutMode = initialMode;
    isLoading = true;
    _layoutLoaded = false;
    _attendanceLoaded = false;
    notifyListeners();

    _loadHallLayout();
    _listenToAttendance();
  }

  void _updateLoadingState() {
    if (_layoutLoaded && _attendanceLoaded) {
      isLoading = false;
    }
    notifyListeners();
  }

  Future<void> _loadHallLayout() async {
    try {
      final layout = await _service.fetchExamHallLayout(sessionId);
      final rawHallType = (layout['hallType'] as String?)?.trim().toUpperCase();
      hallType = (rawHallType != null && rawHallType.isNotEmpty)
          ? rawHallType
          : 'BT';

      examRows =
          (layout['seatRows'] as num?)?.toInt() ?? (hallType == 'DK' ? 20 : 10);
      examColumns =
          (layout['seatColumns'] as num?)?.toInt() ??
          (hallType == 'DK'
              ? 15
              : hallType == 'MPK'
              ? 8
              : 7);

      aisleAfterRows =
          (layout['aisleAfterRows'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [];

      aisleAfterColumns =
          (layout['aisleAfterColumns'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          (hallType == 'DK'
              ? const [4, 9]
              : hallType == 'MPK'
              ? const [1, 5] // 2 | 4 | 2
              : const [1, 4]); // 2 | 3 | 2

      if (isDKHall) {
        selectedSection = 'DK_ALL';
      }
    } catch (e) {
      debugPrint('Hall layout load error: $e');
    } finally {
      _layoutLoaded = true;
      _updateLoadingState();
    }
  }

  void _listenToAttendance() {
    try {
      _subscription?.cancel();
      _subscription = _service
          .watchExamAttendance(sessionId)
          .listen(
            (records) {
              allRecords = records;

              final sections = records
                  .map((r) => r.section)
                  .where((s) => s.isNotEmpty)
                  .toSet()
                  .toList();
              sections.sort();
              availableSections = sections;

              if (isDKHall) {
                selectedSection = 'DK_ALL';
              } else if (availableSections.isNotEmpty &&
                  !availableSections.contains(selectedSection)) {
                selectedSection = availableSections.first;
              }

              _attendanceLoaded = true;
              error = null;
              _updateLoadingState();
            },
            onError: (e) {
              error = e.toString();
              _attendanceLoaded = true;
              _updateLoadingState();
            },
          );
    } catch (e) {
      error = e.toString();
      _attendanceLoaded = true;
      _updateLoadingState();
    }
  }

  void setSectionFilter(String section) {
    if (selectedSection == section) return;
    selectedSection = section;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (searchQuery == query) return;
    searchQuery = query;
    notifyListeners();
  }

  void setLayoutMode(AttendanceLayoutMode mode) {
    if (layoutMode == mode) return;
    layoutMode = mode;
    notifyListeners();
  }

  List<AttendanceRecord> get filteredRecords {
    List<AttendanceRecord> list = allRecords;

    if (!isDKHall && selectedSection.isNotEmpty) {
      list = list.where((r) => r.section == selectedSection).toList();
    }

    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase().trim();
      final numericQuery = q.replaceAll(RegExp(r'[^0-9]'), '');
      final hasNumbers = numericQuery.isNotEmpty;

      list = list.where((r) {
        final nameMatch = r.name.toLowerCase().contains(q);
        final matricMatch = r.matricNumber.toLowerCase().contains(q);

        bool seatMatch = false;
        if (hasNumbers) {
          seatMatch = r.rawSeatNumber.toString() == numericQuery;
        } else {
          seatMatch = r.seatNumber.toLowerCase().contains(q);
        }

        return nameMatch || matricMatch || seatMatch;
      }).toList();
    }

    return list;
  }

  Future<String?> toggleAttendance(AttendanceRecord record) {
    final newStatus = record.isPresent
        ? AttendanceStatus.absent
        : AttendanceStatus.present;
    return setAttendanceStatus(record, newStatus);
  }

  Future<String?> setAttendanceStatus(
    AttendanceRecord record,
    AttendanceStatus newStatus,
  ) async {
    if (!isOngoingExam) {
      return 'Attendance can only be updated for ongoing exams (DK).';
    }
    if (record.status == newStatus) return null;

    final index = allRecords.indexWhere((r) => r.id == record.id);
    if (index != -1) {
      allRecords[index] = record.copyWith(status: newStatus);
      notifyListeners();
    }

    try {
      await _service.setAttendanceStatus(
        sessionId: sessionId,
        sectionId: record.section,
        studentId: record.id,
        newStatus: newStatus,
      );
      return null;
    } catch (e) {
      debugPrint('Update Attendance Error: $e');
      if (index != -1) {
        allRecords[index] = record;
        notifyListeners();
      }
      return e.toString();
    }
  }

  int get totalCandidates => filteredRecords.length;
  int get presentCandidates => filteredRecords.where((r) => r.isPresent).length;
  int get absentCandidates => filteredRecords.where((r) => !r.isPresent).length;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
