import 'dart:async';

import 'package:flutter/material.dart';

import '../models/attendance_model.dart';
import '../services/firebase_attendance_service.dart';

enum AttendanceLayoutMode { seatLayout, listLayout }

class AttendanceViewModel extends ChangeNotifier {
  final FirebaseAttendanceService _service;

  AttendanceViewModel(this._service);

  String sessionId = '';
  String sectionId = '';

  bool isLoading = true;
  String? error;
  List<AttendanceRecord> allRecords = [];
  AttendanceLayoutMode layoutMode = AttendanceLayoutMode.seatLayout;

  String selectedSection = 'ALL';
  List<String> availableSections = [];
  String searchQuery = '';

  StreamSubscription<List<AttendanceRecord>>? _subscription;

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
    notifyListeners();

    _listenToAttendance();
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

              isLoading = false;
              error = null;
              notifyListeners();
            },
            onError: (e) {
              error = e.toString();
              isLoading = false;
              notifyListeners();
            },
          );
    } catch (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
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

    // 1. Section Filter
    if (selectedSection != 'ALL') {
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

  Future<String?> toggleAttendance(AttendanceRecord record) async {
    final newStatus = record.isPresent
        ? AttendanceStatus.absent
        : AttendanceStatus.present;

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
      debugPrint("Toggle Error: $e");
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
