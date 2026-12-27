import 'package:flutter/material.dart';

import '../../../app/router.dart';
import '../../../core/models/staff_user.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/widgets/dashboard_action_item.dart';
import '../../../core/widgets/exora_logo.dart';
import '../../hall_chat/widgets/exam_hall_overview_section.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import 'dashboard_profile_card.dart';

class InvigilatorDashboardView extends StatefulWidget {
  final StaffUser user;
  final DashboardViewModel viewModel;

  const InvigilatorDashboardView({
    super.key,
    required this.user,
    required this.viewModel,
  });

  @override
  State<InvigilatorDashboardView> createState() =>
      _InvigilatorDashboardViewState();
}

class _InvigilatorDashboardViewState extends State<InvigilatorDashboardView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.initUser(widget.user);
    widget.viewModel.refreshProfile();
    widget.viewModel.loadMyAssignedZones();
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _openMyCollectionArea({String examId = 'exam001'}) async {
    await Navigator.pushNamed(
      context,
      AppRouter.answerScriptCollection,
      arguments: {'user': widget.viewModel.user, 'examId': examId},
    );
    widget.viewModel.loadMyAssignedZones();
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
    final updatedUser = await Navigator.pushNamed(
      context,
      AppRouter.profile,
      arguments: widget.viewModel.user,
    ) as StaffUser?;

    if (!mounted) return;
    if (updatedUser != null) {
      widget.viewModel.updateUser(updatedUser);
    } else {
      widget.viewModel.refreshProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final user = widget.viewModel.user;
        final firstName = user.name.trim().split(' ').first.toUpperCase();

        return Scaffold(
          key: const Key('invigilator_page'),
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
                        Row(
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
                        ),
                        const SizedBox(height: 22),
                        Center(
                          child: Text.rich(
                            TextSpan(
                              text: 'WELCOME BACK, ',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              children: [
                                TextSpan(
                                  text: '$firstName.',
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
                          cardKey: const Key('invigilator_profile_card'),
                          onTap: _openProfile,
                        ),
                        const SizedBox(height: 24),

                        // 3 Main Function Action Items
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: DashboardActionItem(
                                icon: const Icon(
                                  Icons.qr_code_scanner_rounded,
                                  color: AppColors.primaryBlue,
                                  size: 28,
                                ),
                                label: 'QR Scan\nAttendance',
                                onTap: () {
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
                                },
                              ),
                            ),
                            Expanded(
                              child: DashboardActionItem(
                                icon: const Icon(
                                  Icons.account_box_rounded,
                                  color: Color(0xFF2563EB),
                                  size: 28,
                                ),
                                label: 'Attendance\nRecord',
                                onTap: () {
                                  // THIS IS THE FIX:
                                  Navigator.pushNamed(
                                    context,
                                    AppRouter.attendanceRecord,
                                    arguments: {
                                      'user': widget.viewModel.user,
                                      'sessionId': 'exam001',
                                      'sectionId': '5',
                                      'sectionCode': '05',
                                      'courseCode': 'SECJ 3553',
                                    },
                                  );
                                },
                              ),
                            ),
                            Expanded(
                              child: DashboardActionItem(
                                icon: const Icon(
                                  Icons.list_alt_rounded,
                                  color: Color(0xFF1D4ED8),
                                  size: 28,
                                ),
                                label: 'Answer Script\nTracking',
                                onTap: () =>
                                    _openMyCollectionArea(examId: 'exam001'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        // MY ASSIGNED COLLECTION AREA CARD
                        Container(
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                    onTap: () =>
                                        widget.viewModel.loadMyAssignedZones(),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.refresh_rounded,
                                          size: 16,
                                          color: widget.viewModel.loadingAssignments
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
                              if (widget.viewModel.loadingAssignments)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 6),
                                  child: LinearProgressIndicator(),
                                )
                              else if (widget.viewModel.myAssignments.isEmpty)
                                const Text(
                                  'No collection zone assigned to you yet. Tap Refresh after Lead Invigilator assigns your seats.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF374151),
                                  ),
                                )
                              else
                                ...widget.viewModel.myAssignments.map(
                                  (zone) => InkWell(
                                    onTap: () => _openMyCollectionArea(
                                      examId: zone.examId,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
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
                                                'View my assigned seats (${(zone.seatEnd - zone.seatStart) + 1} seats)',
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
                        ),
                        const SizedBox(height: 24),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Exam Hall',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                user.role.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E1B4B),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ExamHallOverviewSection(
                          currentUser: user,
                          refreshToken: widget.viewModel.examRefreshToken,
                          assignedRangeTextBuilder: (exam) {
                            final zones = widget.viewModel.myAssignments
                                .where((z) => z.examId == exam.examId)
                                .toList();
                            if (zones.isEmpty) return 'Not assigned yet';
                            return 'My Zone: ${zones.map((z) => z.formattedRange).join(', ')}';
                          },
                          onExamTap: (exam) =>
                              _openMyCollectionArea(examId: exam.examId),
                        ),
                        const SizedBox(height: 20),
                        Center(
                          child: TextButton(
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
}
