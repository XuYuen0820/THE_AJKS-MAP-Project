// Path: lib/features/ocr_attendance/models/ocr_scan_result.dart
import '../../attendance_record/models/attendance_model.dart';

class OcrScanResult {
  final String? matricNumber;
  final AttendanceRecord? student;

  const OcrScanResult({this.matricNumber, this.student});

  bool get isMatched => student != null;
}
