// Path: lib/features/dashboard/views/dashboard_view.dart
import 'package:flutter/material.dart';

import '../../../app/router.dart';
import '../../../core/models/staff_user.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/widgets/dashboard_action_item.dart';
import '../../../core/widgets/exora_logo.dart';
import '../../attendance_record/viewmodels/attendance_viewmodel.dart';
import '../../hall_chat/widgets/exam_hall_overview_section.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import 'dashboard_profile_card.dart';

/// Single role-based dashboard for Admin, Lead Invigilator, and Invigilator.
class DashboardView extends StatefulWidget {
  final StaffUser user;
  final DashboardViewModel viewModel;

  const DashboardView({
    super.key,
    required this.user,
    required this.viewModel,
  });

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  static const String _ongoingExamId = 'exam003';

  String get _roleLower => widget.viewModel.user.role.trim().toLowerCase();
  bool get _isAdmin => _roleLower == 'admin';
  bool get _isLead => _roleLower == 'lead invigilator';

  @override
  void initState() {
    super.initState();
    widget.viewModel.initUser(widget.user);
    widget.viewModel.refreshProfile();
    widget.viewModel.loadExams();
    if (!_isAdmin) {
      widget.viewModel.loadMyAssignedZones(examId: _ongoingExamId);
    }
  }

  @override
  void dispose() {
    // NOTE: This widget does NOT own the ViewModel — it is passed in by the
    // parent. Do not dispose it here.
    super.dispose();
  }

  Future<void> _openScriptTracking({String examId = _ongoingExamId}) async {
    await Navigator.pushNamed(
      context,
      AppRouter.answerScriptCollection,
      arguments: {'user': widget.viewModel.user, 'examId': examId},
    );
    if (!mounted) return;
    if (!_isAdmin) {
      widget.viewModel.loadMyAssignedZones(examId: _ongoingExamId);
    }
  }

  Future<void> _handleLogout() async {
    final success = await widget.viewModel.signOut();
    if (!mounted) return;
    if (!success && widget.viewModel.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to log out: ${widget.viewModel.errorMessage}'),
        ),
      );
    }
  }

  Future<void> _openProfile() async {
    final result = await Navigator.pushNamed(
      context,
      AppRouter.profile,
      arguments: widget.viewModel.user,
    );

    if (!mounted) return;
    if (result is StaffUser) {
      widget.viewModel.updateUser(result);
    } else {
      widget.viewModel.refreshProfile();
    }
  }

  void _openAttendance() {
    Navigator.pushNamed(
      context,
      AppRouter.attendanceRecord,
      arguments: {
        'user': widget.viewModel.user,
        'sessionId': _ongoingExamId,
        'sectionId': '1',
        'sectionCode': '01',
        'courseCode': _isAdmin || _isLead ? 'SECJ 3553' : 'SECV 3104',
        'initialMode': _isAdmin
            ? AttendanceLayoutMode.listLayout
            : AttendanceLayoutMode.seatLayout,
      },
    );
  }

  void _openOcrScanner() {
    Navigator.pushNamed(
      context,
      AppRouter.ocrAttendance,
      arguments: {
        'user': widget.viewModel.user,
        'sessionId': 'exam001',
        'sectionId': '5',
        'courseCode': 'SECJ 3553',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ref: 08_mvvm.md > ListenableBuilder | https://docs.flutter.dev/learn/pathway/tutorial/listenable-builder.md
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final user = widget.viewModel.user;
        final firstName = user.name.trim().split(' ').first.toUpperCase();
        final greetingName = _isAdmin && user.staffId == 'admin123'
            ? 'MR ALI.'
            : '$firstName.';
        final roleBadge = _isAdmin
            ? 'ADMIN'
            : _isLead
            ? 'LEAD INVIGILATOR'
            : user.role.toUpperCase();

        return Scaffold(
          key: Key(
            _isAdmin
                ? 'admin_page'
                : _isLead
                ? 'lead_invigilator_page'
                : 'invigilator_page',
          ),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.75, 1.0],
                colors: [
                  AppColors.backgroundTop,
                  AppColors.backgroundBottom,
                  AppColors.backgroundBottom,
                ],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTopBar(),
                        const SizedBox(height: 22),
                        Center(
                          child: Text.rich(
                            TextSpan(
                              text: _isAdmin ? 'WELCOME, ' : 'WELCOME BACK, ',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              children: [
                                TextSpan(
                                  text: greetingName,
                                  style: const TextStyle(
                                    color: Color(0xFFD0BCFF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        DashboardProfileCard(
                          user: user,
                          cardKey: _isAdmin
                              ? const Key('admin_profile_card')
                              : null,
                          onTap: _openProfile,
                        ),
                        const SizedBox(height: 24),
                        _buildActionRow(),
                        if (!_isAdmin) ...[
                          const SizedBox(height: 22),
                          _buildAssignedZonesCard(),
                        ],
                        const SizedBox(height: 24),
                        ExamHallOverviewSection(
                          currentUser: user,
                          exams: widget.viewModel.exams,
                          membersByExamId: widget.viewModel.membersByExamId,
                          isLoading: widget.viewModel.loadingExams,
                          error: widget.viewModel.examsError,
                          onRetry: widget.viewModel.loadExams,
                          messageCountStreamBuilder:
                              widget.viewModel.streamMessageCount,
                          roleBadgeText: roleBadge,
                          assignedRangeTextBuilder: _isAdmin
                              ? null
                              : (exam) {
                                  final zones = widget.viewModel.myAssignments
                                      .where((z) => z.examId == exam.examId)
                                      .toList();
                                  if (zones.isEmpty) {
                                    return _isLead
                                        ? 'Manage Zones >'
                                        : 'Not assigned yet';
                                  }
                                  return 'My Zone: ${zones.map((z) => z.formattedRange).join(', ')}';
                                },
                          onExamTap: (exam) =>
                              _openScriptTracking(examId: exam.examId),
                          refreshToken: 0,
                          showAllExams: _isAdmin,
                        ),
                        const SizedBox(height: 20),
                        Center(
                          child: TextButton(
                            key: const Key('logout_button'),
                            onPressed: _handleLogout,
                            child: const Text(
                              'Log out',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4A4459),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(width: 36),
        const ExoraLogo(
          mainAxisAlignment: MainAxisAlignment.center,
          iconSize: 24,
          textHeight: 16,
        ),
        InkWell(
          onTap: _openProfile,
          borderRadius: BorderRadius.circular(20),
          child: const CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.person_rounded,
              size: 20,
              color: AppColors.primaryBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!_isAdmin)
          Expanded(
            child: DashboardActionItem(
              icon: const Icon(
                Icons.qr_code_scanner_rounded,
                color: AppColors.primaryBlue,
                size: 28,
              ),
              label: 'QR Scan\nAttendance',
              onTap: _openOcrScanner,
            ),
          ),
        Expanded(
          child: DashboardActionItem(
            itemKey: _isAdmin
                ? const Key('admin_action_attendance_record')
                : null,
            icon: Icon(
              Icons.account_box_rounded,
              color: _isAdmin ? AppColors.primaryBlue : const Color(0xFF2563EB),
              size: 28,
            ),
            label: 'Attendance\nRecord',
            onTap: _openAttendance,
          ),
        ),
        Expanded(
          child: DashboardActionItem(
            itemKey: _isAdmin
                ? const Key('admin_action_script_tracking')
                : null,
            icon: const Icon(
              Icons.list_alt_rounded,
              color: Color(0xFF1D4ED8),
              size: 28,
            ),
            label: 'Answer Script\nTracking',
            onTap: () => _openScriptTracking(examId: _ongoingExamId),
          ),
        ),
      ],
    );
  }

  Widget _buildAssignedZonesCard() {
    final vm = widget.viewModel;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFD9D6FE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'MY ASSIGNED COLLECTION AREA',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1B4B),
                ),
              ),
              InkWell(
                onTap: () => vm.loadMyAssignedZones(examId: _ongoingExamId),
                child: Row(
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      size: 16,
                      color: vm.loadingAssignments
                          ? Colors.grey
                          : const Color(0xFF1E1B4B),
                    ),
                    const SizedBox(width: 3),
                    const Text(
                      'Refresh',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E1B4B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (vm.loadingAssignments)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: LinearProgressIndicator(),
            )
          else if (vm.myAssignments.isEmpty)
            InkWell(
              onTap: _isLead
                  ? () => _openScriptTracking(examId: _ongoingExamId)
                  : null,
              child: Text(
                _isLead
                    ? 'No personal collection zone assigned to you yet. Tap here to assign zones.'
                    : 'No collection zone assigned to you yet. Tap Refresh after Lead Invigilator assigns your seats.',
                style: const TextStyle(fontSize: 12, color: Color(0xFF374151)),
              ),
            )
          else
            ...vm.myAssignments.map(
              (zone) => InkWell(
                onTap: () => _openScriptTracking(examId: zone.examId),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${zone.courseCode} • Seats ${zone.formattedRange}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827),
                            ),
                          ),
                          Text(
                            _isLead
                                ? 'Your zone (${(zone.seatEnd - zone.seatStart) + 1} seats) • Tap to track & manage zones'
                                : 'View my assigned seats (${(zone.seatEnd - zone.seatStart) + 1} seats)',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF374151),
                            ),
                          ),
                        ],
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 15,
                        color: Color(0xFF1E1B4B),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}