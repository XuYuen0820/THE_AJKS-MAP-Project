import 'package:flutter/material.dart';

import '../../../core/models/staff_user.dart';
import '../../../core/utils/app_colors.dart';
import '../../collection_assignment/models/collection_area_assignment.dart';
import '../models/hall_chat_models.dart';

class DashboardExamHallCard extends StatelessWidget {
  final ExamSessionInfo exam;
  final StaffUser currentUser;
  final List<HallChatMember> assignedMembers;
  final Stream<int>? messageCountStream;
  final String status;
  final String? assignedRangeText;
  final VoidCallback onCardTap;
  final VoidCallback? onChatTap;

  const DashboardExamHallCard({
    super.key,
    required this.exam,
    required this.currentUser,
    required this.assignedMembers,
    this.messageCountStream,
    this.status = 'Ongoing',
    this.assignedRangeText,
    required this.onCardTap,
    this.onChatTap,
  });

  bool get _isUserAssigned =>
      exam.assignedStaffIds.contains(currentUser.staffId);

  @override
  Widget build(BuildContext context) {
    final sectionSuffix = exam.section.isNotEmpty ? ' - ${exam.section}' : '';
    final staffCount = assignedMembers.isNotEmpty
        ? assignedMembers.length
        : exam.assignedStaffIds.length;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        onTap: onCardTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Status badge + Optional Zone + Chat Icon with Badge
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D4ED8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (assignedRangeText != null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        assignedRangeText!,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ] else
                    const Spacer(),
                  if (_isUserAssigned && onChatTap != null)
                    _ChatBubbleButton(
                      messageCountStream: messageCountStream,
                      onTap: onChatTap!,
                    )
                  else
                    Tooltip(
                      message: 'Assigned hall invigilators only',
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 13,
                              color: Color(0xFF64748B),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Chat Restricted',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                exam.courseCode,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeadline,
                ),
              ),
              Text(
                '${exam.courseName.toUpperCase()}$sectionSuffix',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeadline,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${exam.date} | ${exam.time}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                exam.venue,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '$staffCount Assigned Invigilator${staffCount == 1 ? '' : 's'}',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF4338CA),
                ),
              ),
              const SizedBox(height: 6),
              if (assignedMembers.isEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: exam.assignedStaffIds
                      .map(
                        (id) => Chip(
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          backgroundColor: const Color(0xFFF5F3FF),
                          side: const BorderSide(color: Color(0xFFE0E7FF)),
                          label: Text(
                            id,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF312E81),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                )
              else
                Column(
                  children: assignedMembers.map((member) {
                    final u = member.user;
                    final isMe = u.staffId == currentUser.staffId;
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 5),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isMe
                            ? const Color(0xFFEEF2FF)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isMe
                              ? const Color(0xFFC7D2FE)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEDE9FE),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person_outline_rounded,
                              size: 14,
                              color: Color(0xFF6D28D9),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isMe ? '${u.name} (You)' : u.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          Text(
                            member.assignedZoneLabel ?? u.role,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatBubbleButton extends StatelessWidget {
  final Stream<int>? messageCountStream;
  final VoidCallback onTap;

  const _ChatBubbleButton({
    required this.messageCountStream,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Icon(
                Icons.chat_bubble_rounded,
                size: 20,
                color: Color(0xFF4338CA),
              ),
            ),
            if (messageCountStream != null)
              StreamBuilder<int>(
                stream: messageCountStream,
                builder: (context, snapshot) {
                  final count = snapshot.data ?? 0;
                  if (count <= 0) return const SizedBox.shrink();
                  return Positioned(
                    top: -3,
                    right: -3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
