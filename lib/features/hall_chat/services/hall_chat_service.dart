// Path: lib/features/hall_chat/services/hall_chat_service.dart
import '../../../core/models/staff_user.dart';
import '../../collection_assignment/models/collection_area_assignment.dart';
import '../models/hall_chat_models.dart';

// Ref: 08_mvvm.md > Service Interfaces & Stream-based Services
abstract class HallChatService {
  Future<List<ExamSessionInfo>> fetchAllExams();
  Future<List<ExamSessionInfo>> fetchAssignedExams(String staffId);
  Future<ExamSessionInfo> fetchExamSession(String examId);
  Future<List<HallChatMember>> fetchAssignedMembers({
    required String examId,
    required List<String> assignedStaffIds,
  });
  Stream<List<HallChatMessage>> streamMessages(String examId);
  Stream<int> streamMessageCount(String examId);
  Future<void> sendMessage({
    required String examId,
    required StaffUser sender,
    required String text,
    EmergencyTagType? emergencyTag,
  });
  Future<void> editMessage({
    required String examId,
    required String messageId,
    required String newText,
  });
  Future<void> deleteMessage({
    required String examId,
    required String messageId,
  });
}
