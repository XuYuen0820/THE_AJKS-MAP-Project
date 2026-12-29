// Path: lib/features/qr_attendance/services/qr_attendance_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../attendance_record/models/attendance_model.dart';
import '../models/qr_scan_result.dart';

class QrAttendanceService {
  final FirebaseFirestore _firestore;

  QrAttendanceService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<QrScanResult?> findStudentByQr({
    required String sessionId,
    required String rawValue,
  }) async {
    final query = await _firestore
        .collection('student')
        .where('examID', isEqualTo: sessionId)
        .where('qrValue', isEqualTo: rawValue)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return null;

    final doc = query.docs.first;
    final data = doc.data();

    // Reuse existing fromFirestore parser
    final student = AttendanceRecord.fromFirestore(doc);

    return QrScanResult(
      rawValue: rawValue,
      examId: (data['examID'] ?? sessionId) as String,
      student: student,
      attendanceStatus: (data['attendanceStatus'] ?? 'Pending') as String,
      scriptCollected: (data['scriptCollected'] ?? false) as bool,
      docRef: doc.reference,
    );
  }

  Future<DateTime> markPresent(QrScanResult result) async {
    await result.docRef.update({
      'attendanceStatus': 'Present',
      'updatedAt': FieldValue.serverTimestamp(), // matches your model's updatedAt
      'verifiedPresentAt': FieldValue.serverTimestamp(),
    });
    return DateTime.now();
  }
}