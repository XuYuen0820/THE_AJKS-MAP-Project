// Path: lib/features/qr_attendance/models/qr_scan_result.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../attendance_record/models/attendance_model.dart';

class QrScanResult {
  final String rawValue;
  final String examId;
  final AttendanceRecord student;
  final String attendanceStatus;
  final bool scriptCollected;
  final DocumentReference docRef;

  const QrScanResult({
    required this.rawValue,
    required this.examId,
    required this.student,
    required this.attendanceStatus,
    required this.scriptCollected,
    required this.docRef,
  });

  bool get isPresent => attendanceStatus == 'Present';
}