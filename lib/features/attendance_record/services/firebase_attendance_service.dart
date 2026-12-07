import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/attendance_model.dart';

class FirebaseAttendanceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _studentsRef => _db.collection('student');

  Stream<List<AttendanceRecord>> watchExamAttendance(String sessionId) {
    return _studentsRef
        .where('examID', isEqualTo: sessionId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AttendanceRecord.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> setAttendanceStatus({
    required String sessionId,
    required String sectionId,
    required String studentId,
    required AttendanceStatus newStatus,
  }) async {
    await _studentsRef.doc(studentId).update({
      'attendanceStatus': newStatus == AttendanceStatus.present
          ? 'Present'
          : 'Absent',
    });
  }
}
