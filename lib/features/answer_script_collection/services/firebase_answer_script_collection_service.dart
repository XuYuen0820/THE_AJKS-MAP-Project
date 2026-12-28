// Path: lib/features/answer_script_collection/services/firebase_answer_script_collection_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../collection_assignment/models/collection_area_assignment.dart';
import 'answer_script_collection_service.dart';

class FirebaseAnswerScriptCollectionService
    implements AnswerScriptCollectionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ref: .docs/firebase/firestore-get-data.md > Get data with Cloud Firestore (doc().get())
  @override
  Future<ExamSessionInfo?> fetchExamInfo(String examId) async {
    final doc = await _firestore.collection('exams').doc(examId).get();
    if (!doc.exists || doc.data() == null) return null;

    final examData = Map<String, dynamic>.from(doc.data()!);
    final hallType = (examData['hallType'] ?? '')
        .toString()
        .trim()
        .toUpperCase();

    if (hallType.isNotEmpty) {
      final hallDoc = await _firestore
          .collection('exam_halls')
          .doc(hallType)
          .get();
      if (hallDoc.exists && hallDoc.data() != null) {
        final hallData = hallDoc.data()!;
        examData['seatRows'] ??= hallData['seatRows'];
        examData['seatColumns'] ??= hallData['seatColumns'];
        examData['aisleAfterRows'] ??= hallData['aisleAfterRows'];
      }
    }

    return ExamSessionInfo.fromMap(examData, doc.id);
  }

  // Ref: .docs/firebase/firestore-get-data.md > Get data with Cloud Firestore (collection().where().get())
  @override
  Future<List<CollectionAreaAssignment>> fetchMyAssignments({
    required String examId,
    required String staffId,
  }) async {
    final snap = await _firestore
        .collection('collection_assignments')
        .where('examID', isEqualTo: examId)
        .where('collectorStaffID', isEqualTo: staffId)
        .get();

    final list = snap.docs
        .map((doc) => CollectionAreaAssignment.fromMap(doc.data(), doc.id))
        .where((item) => item.seatStart > 0 && item.seatEnd >= item.seatStart)
        .toList();

    list.sort((a, b) => a.seatStart.compareTo(b.seatStart));
    return list;
  }

  // Ref: .docs/firebase/firestore-get-data.md > Get data with Cloud Firestore (collection().where().get())
  @override
  Future<List<SeatStudent>> fetchExamStudents(String examId) async {
    final snap = await _firestore
        .collection('student')
        .where('examID', isEqualTo: examId)
        .get();

    final students = snap.docs
        .map((doc) => SeatStudent.fromMap(doc.data(), doc.id))
        .toList();

    students.sort((a, b) => a.seatNumber.compareTo(b.seatNumber));
    return students;
  }

  // Ref: .docs/firebase/firestore-add-data.md > Update a document (doc().update())
  @override
  Future<void> updateScriptCollected({
    required String studentDocId,
    required bool scriptCollected,
  }) async {
    await _firestore.collection('student').doc(studentDocId).update({
      'scriptCollected': scriptCollected,
    });
  }
}
