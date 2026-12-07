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

  const ExamHallOverviewSection({
    super.key,
    required this.currentUser,
    required this.onExamTap,
    this.showAllExams = false,
    this.refreshToken = 0,
    this.assignedRangeTextBuilder,
  });

  @override
  State<ExamHallOverviewSection> createState() =>
      _ExamHallOverviewSectionState();
}

class _ExamHallOverviewSectionState extends State<ExamHallOverviewSection> {
  final HallChatService _chatService = dependency<HallChatService>();

  /// Keep only the complete primary exam session for demo purposes.
  static const String _primaryDemoExamId = 'exam001';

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
      final fetchedExams = widget.showAllExams
          ? await _chatService.fetchAllExams()
          : await _chatService.fetchAssignedExams(widget.currentUser.staffId);

      final exams = fetchedExams
          .where((exam) => exam.examId == _primaryDemoExamId)
          .toList();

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

    if (_exams.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'No exam halls are currently assigned to your staff ID.',
          style: TextStyle(fontSize: 12.5, color: Color(0xFF475569)),
        ),
      );
    }

    return Column(
      children: _exams.map((exam) {
        final isAssigned = exam.assignedStaffIds.contains(
          widget.currentUser.staffId,
        );
        return DashboardExamHallCard(
          exam: exam,
          currentUser: widget.currentUser,
          assignedMembers: _membersByExamId[exam.examId] ?? const [],
          messageCountStream: isAssigned
              ? _chatService.streamMessageCount(exam.examId)
              : null,
          assignedRangeText: widget.assignedRangeTextBuilder?.call(exam),
          onCardTap: () => widget.onExamTap(exam),
          onChatTap: isAssigned ? () => _openHallChat(exam) : null,
        );
      }).toList(),
    );
  }
}
