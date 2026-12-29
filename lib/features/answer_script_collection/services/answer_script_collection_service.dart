// Path: lib/features/answer_script_collection/services/answer_script_collection_service.dart
import '../../collection_assignment/models/collection_area_assignment.dart';

// Ref: 08_mvvm.md > Service Interfaces
abstract class AnswerScriptCollectionService {
  Future<ExamSessionInfo?> fetchExamInfo(String examId);

  Future<List<CollectionAreaAssignment>> fetchMyAssignments({
    required String examId,
    required String staffId,
  });

  Future<List<SeatStudent>> fetchExamStudents(String examId);

  Future<void> updateScriptCollected({
    required String studentDocId,
    required bool scriptCollected,
  });
}
