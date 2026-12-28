// Path: lib/features/hall_chat/widgets/exam_hall_overview_section.dart
import 'package:flutter/material.dart';

import '../../../app/router.dart';
import '../../../core/models/staff_user.dart';
import '../../collection_assignment/models/collection_area_assignment.dart';
import '../models/hall_chat_models.dart';
import 'dashboard_exam_hall_card.dart';

class ExamHallOverviewSection extends StatelessWidget {
  static const String _ongoingExamId = 'exam003';

  final StaffUser currentUser;
  final List<ExamSessionInfo> exams;
  final Map<String, List<HallChatMember>> membersByExamId;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final Stream<int> Function(String examId) messageCountStreamBuilder;
  final String? Function(ExamSessionInfo exam)? assignedRangeTextBuilder;
  final void Function(ExamSessionInfo exam) onExamTap;
  final String? roleBadgeText;

  const ExamHallOverviewSection({
    super.key,
    required this.currentUser,
    required this.exams,
    required this.membersByExamId,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.messageCountStreamBuilder,
    required this.onExamTap,
    this.assignedRangeTextBuilder,
    this.roleBadgeText, required bool showAllExams, required int refreshToken,
  });

  void _openHallChat(BuildContext context, ExamSessionInfo exam) {
    if (!exam.assignedStaffIds.contains(currentUser.staffId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Only assigned hall invigilators can access this chat.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      AppRouter.hallChat,
      arguments: {
        'user': currentUser,
        'examId': exam.examId,
        'exam': exam,
      },
    );
  }

  void _showMoreExamsSheet(
    BuildContext context,
    List<ExamSessionInfo> upcomingExams,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF3F4F6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (_, scrollController) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Upcoming Exams',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E1B4B),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
            ),
            Expanded(
              child: upcomingExams.isEmpty
                  ? const Center(
                      child: Text(
                        'No upcoming exams assigned.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: upcomingExams.length,
                      itemBuilder: (_, index) {
                        final exam = upcomingExams[index];
                        final isAssigned = exam.assignedStaffIds.contains(
                          currentUser.staffId,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: DashboardExamHallCard(
                            exam: exam,
                            currentUser: currentUser,
                            assignedMembers:
                                membersByExamId[exam.examId] ?? const [],
                            status: 'Upcoming',
                            messageCountStream: isAssigned
                                ? messageCountStreamBuilder(exam.examId)
                                : null,
                            assignedRangeText: assignedRangeTextBuilder?.call(
                              exam,
                            ),
                            onCardTap: () {
                              Navigator.pop(sheetContext);
                              onExamTap(exam);
                            },
                            onChatTap: isAssigned
                                ? () {
                                    Navigator.pop(sheetContext);
                                    _openHallChat(context, exam);
                                  }
                                : null,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    List<ExamSessionInfo> upcomingExams,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Exam Hall',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _showMoreExamsSheet(context, upcomingExams),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Text(
                    'More Exams >',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (roleBadgeText != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  roleBadgeText!,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E1B4B),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading && exams.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Column(
          children: [
            LinearProgressIndicator(),
            SizedBox(height: 8),
            Text(
              'Loading assigned exam halls...',
              style: TextStyle(fontSize: 12, color: Color(0xFF475569)),
            ),
          ],
        ),
      );
    }

    if (error != null && exams.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Unable to load exams: $error',
                style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626)),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      );
    }

    final ongoingExams = exams
        .where((e) => e.examId == _ongoingExamId)
        .toList();
    final upcomingExams = exams
        .where((e) => e.examId != _ongoingExamId)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, upcomingExams),
        if (ongoingExams.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'No ongoing exam (exam003) found.',
              style: TextStyle(fontSize: 12.5, color: Color(0xFF475569)),
            ),
          )
        else
          ...ongoingExams.map((exam) {
            final isAssigned = exam.assignedStaffIds.contains(
              currentUser.staffId,
            );
            return DashboardExamHallCard(
              exam: exam,
              currentUser: currentUser,
              assignedMembers: membersByExamId[exam.examId] ?? const [],
              status: 'Ongoing',
              messageCountStream: isAssigned
                  ? messageCountStreamBuilder(exam.examId)
                  : null,
              assignedRangeText: assignedRangeTextBuilder?.call(exam),
              onCardTap: () => onExamTap(exam),
              onChatTap: isAssigned ? () => _openHallChat(context, exam) : null,
            );
          }),
      ],
    );
  }
}