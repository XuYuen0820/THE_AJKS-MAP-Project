import '../models/script_collection_models.dart';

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
