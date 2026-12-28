// Path: lib/features/hall_chat/services/firebase_hall_chat_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/models/staff_user.dart';
import '../../collection_assignment/models/collection_area_assignment.dart';
import '../models/hall_chat_models.dart';
import 'hall_chat_service.dart';

class FirebaseHallChatService implements HallChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ref: .docs/firebase/firestore-get-data.md — collection().get()
  @override
  Future<List<ExamSessionInfo>> fetchAllExams() async {
    final snap = await _firestore.collection('exams').get();
    final exams = snap.docs
        .map((doc) => ExamSessionInfo.fromMap(doc.data(), doc.id))
        .toList();
    exams.sort((a, b) => a.examId.compareTo(b.examId));
    return exams;
  }

  @override
  Future<List<ExamSessionInfo>> fetchAssignedExams(String staffId) async {
    final cleanId = staffId.trim();
    if (cleanId.isEmpty) return [];

    final snap = await _firestore
        .collection('exams')
        .where('assignedStaffIDs', arrayContains: cleanId)
        .get();

    final exams = snap.docs
        .map((doc) => ExamSessionInfo.fromMap(doc.data(), doc.id))
        .toList();
    exams.sort((a, b) => a.examId.compareTo(b.examId));
    return exams;
  }

  @override
  Future<ExamSessionInfo> fetchExamSession(String examId) async {
    final doc = await _firestore.collection('exams').doc(examId).get();
    if (!doc.exists || doc.data() == null) {
      throw Exception('Exam "$examId" was not found.');
    }
    return ExamSessionInfo.fromMap(doc.data()!, doc.id);
  }

  @override
  Future<List<HallChatMember>> fetchAssignedMembers({
    required String examId,
    required List<String> assignedStaffIds,
  }) async {
    if (assignedStaffIds.isEmpty) return [];

    final accountSnap = await _firestore.collection('account').get();
    final allStaff = accountSnap.docs
        .map((doc) => StaffUser.fromMap(doc.data(), doc.id))
        .toList();

    final Map<String, String> zoneByStaffId = {};
    try {
      final assignSnap = await _firestore
          .collection('collection_assignments')
          .where('examID', isEqualTo: examId)
          .get();
      for (final doc in assignSnap.docs) {
        final item = CollectionAreaAssignment.fromMap(doc.data(), doc.id);
        if (item.collectorStaffId.isNotEmpty && item.seatStart > 0) {
          final existing = zoneByStaffId[item.collectorStaffId];
          zoneByStaffId[item.collectorStaffId] = existing == null
              ? item.formattedRange
              : '$existing, ${item.formattedRange}';
        }
      }
    } catch (_) {}

    final members = <HallChatMember>[];
    for (final staffId in assignedStaffIds) {
      final cleanId = staffId.trim();
      final match = allStaff.where(
        (u) => u.staffId == cleanId || u.docId == cleanId,
      );
      if (match.isNotEmpty) {
        final user = match.first;
        members.add(
          HallChatMember(
            user: user,
            assignedZoneLabel: zoneByStaffId[user.staffId],
          ),
        );
      }
    }

    int roleRank(String role) {
      final lower = role.trim().toLowerCase();
      if (lower == 'lead invigilator') return 0;
      if (lower == 'invigilator') return 1;
      if (lower == 'assistant invigilator') return 2;
      return 3;
    }

    members.sort(
      (a, b) => roleRank(a.user.role).compareTo(roleRank(b.user.role)),
    );
    return members;
  }

  // Ref: .docs/firebase/firestore-listen.md — snapshots()
  @override
  Stream<List<HallChatMessage>> streamMessages(String examId) {
    return _firestore
        .collection('exams')
        .doc(examId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => HallChatMessage.fromFirestore(doc))
              .toList(),
        );
  }

  @override
  Stream<int> streamMessageCount(String examId) {
    return _firestore
        .collection('exams')
        .doc(examId)
        .collection('messages')
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  // Ref: .docs/firebase/firestore-add-data.md — collection().add()
  @override
  Future<void> sendMessage({
    required String examId,
    required StaffUser sender,
    required String text,
    EmergencyTagType? emergencyTag,
  }) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) {
      throw Exception('Message cannot be empty.');
    }

    final message = HallChatMessage(
      id: '',
      senderId: sender.staffId,
      senderName: sender.name,
      senderRole: sender.role,
      text: cleanText,
      emergencyTag: emergencyTag,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('exams')
        .doc(examId)
        .collection('messages')
        .add(message.toCreateMap());
  }

  @override
  Future<void> editMessage({
    required String examId,
    required String messageId,
    required String newText,
  }) async {
    final cleanText = newText.trim();
    if (cleanText.isEmpty) {
      throw Exception('Message cannot be empty.');
    }

    await _firestore
        .collection('exams')
        .doc(examId)
        .collection('messages')
        .doc(messageId)
        .update({
          'text': cleanText,
          'isEdited': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  // Ref: .docs/firebase/firestore-delete-data.md — doc().delete()
  @override
  Future<void> deleteMessage({
    required String examId,
    required String messageId,
  }) async {
    await _firestore
        .collection('exams')
        .doc(examId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }
}
