import 'package:flutter/material.dart';

import '../../../app/dependencies.dart';
import '../../../app/router.dart';
import '../../../core/models/staff_user.dart';
import '../../collection_assignment/models/collection_area_assignment.dart';
import '../models/hall_chat_models.dart';
import '../services/hall_chat_service.dart';
import 'dashboard_exam_hall_card.dart';

class ExamHallOverviewSection extends StatefulWidget {
  final StaffUser currentUser;
  final bool showAllExams;
  final int refreshToken;
  final String? Function(ExamSessionInfo exam)? assignedRangeTextBuilder;
  final void Function(ExamSessionInfo exam) onExamTap;
  final String? roleBadgeText;

  const ExamHallOverviewSection({
    super.key,
    required this.currentUser,
    required this.onExamTap,
    this.showAllExams = false,
    this.refreshToken = 0,
    this.assignedRangeTextBuilder,
    this.roleBadgeText,
  });

  @override
  State<ExamHallOverviewSection> createState() =>
      _ExamHallOverviewSectionState();
}

class _ExamHallOverviewSectionState extends State<ExamHallOverviewSection> {
  static const String _ongoingExamId = 'exam003';

  final HallChatService _chatService = dependency<HallChatService>();

  List<ExamSessionInfo> _exams = [];
  Map<String, List<HallChatMember>> _membersByExamId = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadExams();
  }

  @override
  void didUpdateWidget(covariant ExamHallOverviewSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken ||
        oldWidget.currentUser.staffId != widget.currentUser.staffId) {
      _loadExams();
    }
  }

  Future<void> _loadExams() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final role = widget.currentUser.role.trim().toLowerCase();
      final isAdminOrLead = role == 'admin' || role == 'lead invigilator';
      final myStaffId = widget.currentUser.staffId.trim();

      final fetchedExams = (widget.showAllExams && isAdminOrLead)
          ? await _chatService.fetchAllExams()
          : await _chatService.fetchAssignedExams(myStaffId);

      // For Invigilator / Assistant Invigilator:
      // - Ongoing (exam003 / DK): keep it
      // - Upcoming (BT / MPK): ONLY keep if their staffId is in sectionInvigilators
      final filteredExams = isAdminOrLead
          ? fetchedExams
          : fetchedExams.where((exam) {
              if (exam.examId == _ongoingExamId) return true;
              return exam.sectionInvigilators.values.any(
                (id) => id.trim() == myStaffId,
              );
            }).toList();

      // Put ongoing (exam003) first, then upcoming (exam001, exam002)
      final exams = List<ExamSessionInfo>.from(filteredExams)
        ..sort((a, b) {
          final aOngoing = a.examId == _ongoingExamId;
          final bOngoing = b.examId == _ongoingExamId;
          if (aOngoing != bOngoing) return aOngoing ? -1 : 1;
          return a.examId.compareTo(b.examId);
        });

      final Map<String, List<HallChatMember>> membersMap = {};
      for (final exam in exams) {
        membersMap[exam.examId] = await _chatService.fetchAssignedMembers(
          examId: exam.examId,
          assignedStaffIds: exam.assignedStaffIds,
        );
      }

      if (!mounted) return;
      setState(() {
        _exams = exams;
        _membersByExamId = membersMap;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _openHallChat(ExamSessionInfo exam) {
    if (!exam.assignedStaffIds.contains(widget.currentUser.staffId)) {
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
        'user': widget.currentUser,
        'examId': exam.examId,
        'exam': exam,
      },
    );
  }

  void _showMoreExamsSheet(List<ExamSessionInfo> upcomingExams) {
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
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: upcomingExams.isEmpty
                  ? const Center(
                      child: Text(
                        'No upcoming exams assigned to you.',
                        style: TextStyle(color: Color(0xFF6B7280)),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: upcomingExams.length,
                      itemBuilder: (_, index) {
                        final exam = upcomingExams[index];
                        final isAssigned = exam.assignedStaffIds.contains(
                          widget.currentUser.staffId,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DashboardExamHallCard(
                            exam: exam,
                            currentUser: widget.currentUser,
                            assignedMembers:
                                _membersByExamId[exam.examId] ?? const [],
                            status: 'Upcoming',
                            messageCountStream: isAssigned
                                ? _chatService.streamMessageCount(exam.examId)
                                : null,
                            assignedRangeText: widget.assignedRangeTextBuilder
                                ?.call(exam),
                            onCardTap: () {
                              Navigator.pop(sheetContext);
                              widget.onExamTap(exam);
                            },
                            onChatTap: isAssigned
                                ? () {
                                    Navigator.pop(sheetContext);
                                    _openHallChat(exam);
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

  Widget _buildHeader(List<ExamSessionInfo> upcomingExams) {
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
                onTap: () => _showMoreExamsSheet(upcomingExams),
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
          if (widget.roleBadgeText != null) ...[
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
                  widget.roleBadgeText!,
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
    if (_isLoading && _exams.isEmpty) {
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

    if (_error != null && _exams.isEmpty) {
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
                'Unable to load exams: $_error',
                style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626)),
              ),
            ),
            TextButton(onPressed: _loadExams, child: const Text('Retry')),
          ],
        ),
      );
    }

    final ongoingExams = _exams
        .where((e) => e.examId == _ongoingExamId)
        .toList();
    final upcomingExams = _exams
        .where((e) => e.examId != _ongoingExamId)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(upcomingExams),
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
              widget.currentUser.staffId,
            );
            return DashboardExamHallCard(
              exam: exam,
              currentUser: widget.currentUser,
              assignedMembers: _membersByExamId[exam.examId] ?? const [],
              status: 'Ongoing',
              messageCountStream: isAssigned
                  ? _chatService.streamMessageCount(exam.examId)
                  : null,
              assignedRangeText: widget.assignedRangeTextBuilder?.call(exam),
              onCardTap: () => widget.onExamTap(exam),
              onChatTap: isAssigned ? () => _openHallChat(exam) : null,
            );
          }),
      ],
    );
  }
}
