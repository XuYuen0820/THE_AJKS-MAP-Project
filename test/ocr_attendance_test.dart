import 'package:flutter_test/flutter_test.dart';
import 'package:map_app/features/attendance_record/models/attendance_model.dart';
import 'package:map_app/features/ocr_attendance/services/ocr_attendance_service.dart';

void main() {
  final sampleRoster = [
    AttendanceRecord(
      id: 'stu_1',
      name: 'KOR YEE HENG',
      matricNumber: 'A23CS0123',
      phoneNumber: '0123456789',
      section: '01',
      rawSeatNumber: 5,
      status: AttendanceStatus.absent,
    ),
    AttendanceRecord(
      id: 'stu_2',
      name: 'MUHAMMAD DANISH BIN AHMAD',
      matricNumber: 'A23CS0456',
      phoneNumber: '0198765432',
      section: '02',
      rawSeatNumber: 12,
      status: AttendanceStatus.absent,
    ),
  ];

  test('Tier 1: Exact UTM matric number match', () {
    const rawOcr = 'UNIVERSITI TEKNOLOGI MALAYSIA\nKOR YEE HENG\nA23CS0123\nFACULTY OF COMPUTING';
    final result = OcrAttendanceService.matchRoster(rawOcr, sampleRoster);

    expect(result.matricNumber, 'A23CS0123');
    expect(result.isMatched, true);
    expect(result.student?.id, 'stu_1');
  });

  test('Tier 2: Wrapped 2-line Malaysian name match when matric is unreadable', () {
    const rawOcr = 'UNIVERSITI TEKNOLOGI MALAYSIA\nMUHAMMAD DANISH\nBIN AHMAD\nFACULTY OF COMPUTING';
    final result = OcrAttendanceService.matchRoster(rawOcr, sampleRoster);

    expect(result.matricNumber, isNull);
    expect(result.isMatched, true);
    expect(result.student?.id, 'stu_2');
  });

  test('Tier 3: Fuzzy name match handles 1-character OCR typo', () {
    const rawOcr = 'UNIVERSITI TEKNOLOGI MALAYSIA\nMUHAMMAD DAN1SH BIN AHMAD';
    final result = OcrAttendanceService.matchRoster(rawOcr, sampleRoster);

    expect(result.isMatched, true);
    expect(result.student?.id, 'stu_2');
  });

  test('Returns unmatched when card is not in exam roster', () {
    const rawOcr = 'UNIVERSITI TEKNOLOGI MALAYSIA\nUNKNOWN PERSON NAME\nA23CS9999';
    final result = OcrAttendanceService.matchRoster(rawOcr, sampleRoster);

    expect(result.isMatched, false);
    expect(result.student, isNull);
  });
}
