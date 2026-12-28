// Path: lib/features/attendance_record/widgets/attendance_seat_layout.dart
import 'package:flutter/material.dart';

import '../../../core/widgets/exam_seat_grid.dart';
import '../models/attendance_model.dart';

class AttendanceSeatLayout extends StatelessWidget {
  final List<AttendanceRecord> records;
  final int rows;
  final int columns;
  final int startSeat;
  final String hallType;
  final List<int> aisleAfterRows;
  final List<int> aisleAfterColumns;
  final Set<int>? visibleSeats;
  final bool canEdit;
  final ValueChanged<AttendanceRecord> onTapRecord;

  const AttendanceSeatLayout({
    super.key,
    required this.records,
    required this.rows,
    required this.columns,
    this.startSeat = 1,
    this.hallType = 'BT',
    this.aisleAfterRows = const [],
    this.aisleAfterColumns = const [1, 4],
    this.visibleSeats,
    required this.canEdit,
    required this.onTapRecord,
  });

  int? _parseSeatNumber(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  @override
  Widget build(BuildContext context) {
    final Map<int, AttendanceRecord> recordBySeat = {};
    final Map<int, ExamSeatItemData> seatDataMap = {};

    for (final record in records) {
      final seatNum = _parseSeatNumber(record.seatNumber);
      if (seatNum == null) continue;

      recordBySeat[seatNum] = record;

      final status = record.status.name.toLowerCase();
      final bool isPresent = status == 'present';
      final bool isAbsent = status == 'absent';

      seatDataMap[seatNum] = ExamSeatItemData(
        seatNumber: seatNum,
        label: seatNum.toString().padLeft(2, '0'),
        fillColor: isPresent
            ? const Color(0xFF6EE7B7)
            : isAbsent
            ? const Color(0xFFFCA5A5)
            : const Color(0xFFE5E7EB),
        borderColor: const Color(0xFF111827),
        textColor: const Color(0xFF111827),
      );
    }

    return ExamSeatGrid(
      rows: rows,
      columns: columns,
      startSeat: startSeat,
      hallType: hallType,
      aisleAfterRows: aisleAfterRows,
      aisleAfterColumns: aisleAfterColumns,
      seatDataMap: seatDataMap,
      visibleSeats: visibleSeats,
      onSeatTap: (seatNum) {
        final record = recordBySeat[seatNum];
        if (record != null) {
          onTapRecord(record);
        }
      },
    );
  }
}
