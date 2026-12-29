// Path: lib/features/attendance_record/widgets/attendance_list_layout.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart' as url_launcher;

import '../models/attendance_model.dart';
import '../../../core/utils/app_colors.dart';

class AttendanceListLayout extends StatelessWidget {
  final List<AttendanceRecord> records;
  final bool canEdit;
  final bool isAdmin;
  final Function(AttendanceRecord) onTapRecord;
  final void Function(AttendanceRecord record, AttendanceStatus status)?
      onSwipeStatus;

  const AttendanceListLayout({
    super.key,
    required this.records,
    required this.canEdit,
    required this.isAdmin,
    required this.onTapRecord,
    this.onSwipeStatus,
  });

  Future<void> _launchWhatsApp(String phone, String name) async {
    String formatted = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (formatted.startsWith('0')) {
      formatted = '6$formatted';
    } else if (!formatted.startsWith('60')) {
      formatted = '60$formatted';
    }
    final url = Uri.parse(
      'https://wa.me/$formatted?text=Hello $name, I am your invigilator.',
    );

    if (await url_launcher.canLaunchUrl(url)) {
      await url_launcher.launchUrl(
        url,
        mode: url_launcher.LaunchMode.externalApplication,
      );
    }
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final min = dt.minute.toString().padLeft(2, '0');
    return '$hour12:$min $ampm';
  }

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const Center(
        child: Text(
          'No students found.',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    final sortedRecords = List<AttendanceRecord>.from(records)
      ..sort((a, b) => a.rawSeatNumber.compareTo(b.rawSeatNumber));

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sortedRecords.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final record = sortedRecords[index];
        final isPresent = record.isPresent;

        final cardBgColor = isPresent ? const Color(0xFF4ADE80) : Colors.white;
        final textColor = isPresent ? const Color(0xFF111827) : Colors.black;
        final subtitleColor = isPresent
            ? const Color(0xFF374151)
            : AppColors.textMuted;

        return Dismissible(
          key: ValueKey(record.id),
          direction: canEdit && onSwipeStatus != null
              ? DismissDirection.horizontal
              : DismissDirection.none,
          background: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF16A34A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'PRESENT →',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          secondaryBackground: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFDC2626),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              '← ABSENT',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          confirmDismiss: (direction) async {
            final newStatus = direction == DismissDirection.startToEnd
                ? AttendanceStatus.present
                : AttendanceStatus.absent;
            onSwipeStatus?.call(record, newStatus);
            return false;
          },
          child: GestureDetector(
            onTap: canEdit ? () => onTapRecord(record) : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: cardBgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isPresent
                      ? Colors.transparent
                      : const Color(0xFFE5E7EB),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF312E81),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'SEAT',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          record.rawSeatNumber.toString().padLeft(2, '0'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.name.toUpperCase(),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${record.matricNumber} | SEC ${record.section} | ${record.phoneNumber}',
                          style: TextStyle(
                            fontSize: 10,
                            color: subtitleColor,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (isPresent)
                    Text(
                      _formatTime(record.updatedAt),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF065F46),
                      ),
                    )
                  else ...[
                    if (!isAdmin)
                      IconButton(
                        icon: const Icon(
                          Icons.chat_bubble_outline,
                          color: Color(0xFF312E81),
                          size: 20,
                        ),
                        onPressed: record.phoneNumber.isEmpty
                            ? null
                            : () => _launchWhatsApp(
                                record.phoneNumber,
                                record.name,
                              ),
                      ),
                    const Text(
                      'ABSENT',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}