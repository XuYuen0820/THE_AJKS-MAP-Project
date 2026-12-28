// Path: lib/features/attendance_record/services/firebase_attendance_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/attendance_model.dart';
import 'attendance_service.dart';

class FirebaseAttendanceService implements AttendanceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference get _studentsRef => _db.collection('student');

  // Ref: .docs/firebase/firestore-listen.md > Get realtime updates with Cloud Firestore (snapshots())
  // Ref: 08_mvvm.md > Discussion #8 (Prefer Stream-based service interfaces for realtime updates)
  @override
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

  // Ref: .docs/firebase/firestore-get-data.md > Get data with Cloud Firestore (doc().get())
  @override
  Future<Map> fetchExamHallLayout(String sessionId) async {
    final examDoc = await _db.collection('exams').doc(sessionId).get();
    final examData = Map<String, dynamic>.from(examDoc.data() ?? {});

    final venueUpper = (examData['venue'] ?? '').toString().toUpperCase();
    final rawHallType = (examData['hallType'] ?? '')
        .toString()
        .trim()
        .toUpperCase();

    final hallType = rawHallType.isNotEmpty
        ? rawHallType
        : venueUpper.contains('DK')
        ? 'DK'
        : venueUpper.contains('MPK')
        ? 'MPK'
        : 'BT';

    final hallDoc = await _db.collection('exam_halls').doc(hallType).get();
    final hallData = hallDoc.data() ?? {};

    final defaultRows = hallType == 'DK' ? 20 : 10;
    final defaultCols = hallType == 'DK'
        ? 15
        : hallType == 'MPK'
        ? 7
        : 6;
    final defaultAisles = hallType == 'DK' ? const [5, 10, 15] : const [5];

    return {
      'hallType': hallType,
      'seatRows':
          (examData['seatRows'] ?? hallData['seatRows'] as num?)?.toInt() ??
          defaultRows,
      'seatColumns':
          (examData['seatColumns'] ?? hallData['seatColumns'] as num?)
              ?.toInt() ??
          defaultCols,
      'aisleAfterRows':
          (examData['aisleAfterRows'] ??
                  hallData['aisleAfterRows'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          defaultAisles,
    };
  }

  // Ref: .docs/firebase/firestore-add-data.md > Update a document (doc().update())
  @override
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
