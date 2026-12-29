import '../models/attendance_model.dart';

abstract class AttendanceService {
  Stream<List<AttendanceRecord>> watchExamAttendance(String sessionId);
  Future<Map> fetchExamHallLayout(String sessionId);
  Future<void> setAttendanceStatus({
    required String sessionId,
    required String sectionId,
    required String studentId,
    required AttendanceStatus newStatus,
  });
}
