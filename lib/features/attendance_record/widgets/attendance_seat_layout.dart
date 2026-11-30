import 'package:flutter/material.dart';
import '../models/attendance_model.dart';
import '../../../core/utils/app_colors.dart';

class AttendanceSeatLayout extends StatelessWidget {
  final List<AttendanceRecord> records;
  final bool canEdit;
  final Function(AttendanceRecord) onTapRecord;

  const AttendanceSeatLayout({
    super.key,
    required this.records,
    required this.canEdit,
    required this.onTapRecord,
  });

  int _seatNumberAtGridPosition({
    required int rowFromTop,
    required int colFromLeft,
    required int rowsPerCol,
    required int startSeat,
  }) {
    const int numCols = 5;
    final int colFromRight = (numCols - 1) - colFromLeft;
    final int rowFromBottom = (rowsPerCol - 1) - rowFromTop;
    return startSeat + (colFromRight * rowsPerCol) + rowFromBottom;
  }

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const Center(child: Text('No students found.', style: TextStyle(color: Colors.white)));
    }

    int minSeat = records.first.rawSeatNumber;
    int maxSeat = records.first.rawSeatNumber;
    Map<int, AttendanceRecord> seatMap = {};

    for (var r in records) {
      if (r.rawSeatNumber > 0) {
        seatMap[r.rawSeatNumber] = r;
        if (r.rawSeatNumber < minSeat) minSeat = r.rawSeatNumber;
        if (r.rawSeatNumber > maxSeat) maxSeat = r.rawSeatNumber;
      }
    }

    final int totalSeats = maxSeat - minSeat + 1;
    const int numCols = 5;
    final int rowsPerCol = (totalSeats / numCols).ceil();
    final int aisleAfterRow = (rowsPerCol * 0.625).round() - 1;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF38BDF8), width: 1.5),
        boxShadow: const [
          BoxShadow(color: Color(0x1A000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _LegendDot(color: const Color(0xFF4ADE80), label: 'Present'),
              const SizedBox(width: 8),
              _LegendDot(color: const Color(0xFFE5E7EB), label: 'Absent'),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            children: List.generate(rowsPerCol, (rowIndex) {
              return Padding(
                padding: EdgeInsets.only(bottom: rowIndex == aisleAfterRow ? 16.0 : 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(numCols, (colIndex) {
                    final gridPos = _seatNumberAtGridPosition(
                      rowFromTop: rowIndex,
                      colFromLeft: colIndex,
                      rowsPerCol: rowsPerCol,
                      startSeat: 1, 
                    );
                    
                    final actualSeatNum = minSeat + gridPos - 1;

                    if (actualSeatNum > maxSeat) {
                      return const Expanded(child: SizedBox());
                    }

                    final record = seatMap[actualSeatNum];
                    if (record == null) {
                      return const Expanded(child: SizedBox());
                    }

                    final isPresent = record.isPresent;
                    final avatarFill = isPresent ? const Color(0xFF4ADE80) : const Color(0xFFE5E7EB);
                    final badgeFill = isPresent ? const Color(0xFF4ADE80) : const Color(0xFFF3F4F6);

                    return Expanded(
                      child: GestureDetector(
                        onTap: canEdit ? () => onTapRecord(record) : null,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: avatarFill,
                                border: Border.all(color: const Color(0xFF111827), width: 1.3),
                              ),
                              child: isPresent 
                                ? const Icon(Icons.check, size: 12, color: Color(0xFF064E3B))
                                : null,
                            ),
                            const SizedBox(height: 2),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: badgeFill,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: const Color(0xFF111827), width: 1.3),
                              ),
                              child: Text(
                                record.seatNumber,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF111827),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF111827), width: 0.9),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
      ],
    );
  }
}