// Path: lib/features/answer_script_collection/services/answer_script_collection_service.dart
import '../models/script_collection_models.dart';

// Ref: 08_mvvm.md > Service Interfaces

abstract class AnswerScriptCollectionService {
  Future<ScriptExamInfo?> fetchExamInfo(String examId);

  Future<List<ScriptZoneAssignment>> fetchMyAssignments({
    required String examId,
    required String staffId,
  });

  Future<List<ScriptSeatStudent>> fetchExamStudents(String examId);

  Future<void> updateScriptCollected({
    required String studentDocId,
    required bool scriptCollected,
  });
}