// Path: lib/features/attendance_record/services/attendance_service.dart
import '../models/attendance_model.dart';

// Ref: 08_mvvm.md > Service Interfaces & Stream-based Services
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
