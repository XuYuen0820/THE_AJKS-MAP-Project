import 'package:flutter/material.dart';

import '../../../app/router.dart';
import '../../../core/models/staff_user.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/widgets/exora_logo.dart';
import '../models/script_collection_models.dart';
import '../viewmodels/answer_script_collection_viewmodel.dart';

class AnswerScriptCollectionView extends StatefulWidget {
  final StaffUser user;
  final AnswerScriptCollectionViewModel viewModel;
  final String examId;

  const AnswerScriptCollectionView({
    super.key,
    required this.user,
    required this.viewModel,
    this.examId = 'exam001',
  });

  @override
  State<AnswerScriptCollectionView> createState() =>
      _AnswerScriptCollectionViewState();
}

class _AnswerScriptCollectionViewState
    extends State<AnswerScriptCollectionView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.init(user: widget.user, targetExamId: widget.examId);
    widget.viewModel.loadData();
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.errorRed : const Color(0xFF16A34A),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openZoneAssignment() async {
    await Navigator.pushNamed(
      context,
      AppRouter.collectionAssignment,
      arguments: {'user': widget.user, 'examId': widget.examId},
    );
    if (!mounted) return;
    await widget.viewModel.loadData();
  }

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

  void _showStudentScriptCard(ScriptSeatStudent? initialStudent, int seatNum) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          final student = vm.getStudentAtSeat(seatNum) ?? initialStudent;
          final isSubmitted = student?.scriptCollected ?? false;
          final isSaving =
              student != null && vm.isUpdatingStudent(student.docId);
          final seatLabel = 'S${seatNum.toString().padLeft(2, '0')}';
          final canEditThisSeat =
              vm.canSubmitScripts && vm.isSeatInMyZone(seatNum);

          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Seat $seatLabel',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E1B4B),
                      ),
                    ),
                    if (student != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSubmitted
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSubmitted
                                ? const Color(0xFF16A34A)
                                : const Color(0xFF9CA3AF),
                          ),
                        ),
                        child: Text(
                          isSubmitted ? 'Submitted' : 'Pending',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isSubmitted
                                ? const Color(0xFF166534)
                                : const Color(0xFF4B5563),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (student != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.studentName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textHeadline,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Matric No: ${student.matricNo}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Section: ${student.section}  •  Attendance: ${student.attendanceStatus}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canEditThisSeat) ...[
                    const SizedBox(height: 16),
                    if (!isSubmitted)
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  final err = await vm.setScriptCollected(
                                    student: student,
                                    collected: true,
                                  );
                                  if (!mounted) return;
                                  if (err != null) {
                                    _showSnackBar(err, isError: true);
                                  } else {
                                    if (sheetContext.mounted) {
                                      Navigator.pop(sheetContext);
                                    }
                                    _showSnackBar(
                                      'Seat $seatLabel marked as Submitted.',
                                    );
                                  }
                                },
                          icon: isSaving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check_circle_outline_rounded),
                          label: Text(
                            isSaving ? 'Saving...' : 'Submit',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: Color(0xFF166534),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Script Submitted',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF166534),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: isSaving
                                ? null
                                : () async {
                                    final err = await vm.setScriptCollected(
                                      student: student,
                                      collected: false,
                                    );
                                    if (!mounted) return;
                                    if (err != null) {
                                      _showSnackBar(err, isError: true);
                                    } else {
                                      _showSnackBar(
                                        'Seat $seatLabel reverted to Pending.',
                                      );
                                    }
                                  },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(84, 44),
                              foregroundColor: AppColors.textMuted,
                              side: const BorderSide(color: Color(0xFFD1D5DB)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Undo'),
                          ),
                        ],
                      ),
                  ] else ...[
                    const SizedBox(height: 12),
                    Text(
                      vm.isAdmin
                          ? 'View-only mode: script submission is updated by invigilators.'
                          : 'Outside your assigned zone (${vm.myAssignments.isEmpty ? 'None' : vm.assignedRangesLabel}): monitoring view only.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ] else
                  const Text(
                    'Unoccupied seat',
                    style: TextStyle(fontSize: 14, color: AppColors.textMuted),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final exam = vm.examInfo;
        final totalStart = vm.seatStart;
        final totalEnd = vm.seatEnd;
        final hasSeats = (!vm.canViewAllSections || vm.isAssignedZoneTab)
            ? vm.myAssignments.isNotEmpty
            : vm.visibleStudents.isNotEmpty;
        final spanSeats = !hasSeats
            ? 0
            : ((totalEnd - totalStart) + 1).clamp(1, 300);
        const int numCols = 5;
        final int rowsPerCol = spanSeats == 0
            ? 0
            : (spanSeats / numCols).ceil();
        final int aisleAfterRow = (rowsPerCol * 0.625).round() - 1;

        final String headerTitle;
        if (!vm.canViewAllSections || vm.isAssignedZoneTab) {
          headerTitle = vm.myAssignments.isEmpty
              ? 'Assigned Zone (None)'
              : 'Assigned Zone (${vm.assignedRangesLabel})';
        } else if (vm.selectedSection == 'ALL') {
          headerTitle = 'All Students (Section ${exam?.section ?? '5, 6'})';
        } else {
          headerTitle = 'Section ${vm.selectedSection}';
        }

        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.backgroundTop, AppColors.backgroundBottom],
              ),
            ),
            child: SafeArea(
              child: vm.isLoading && !hasSeats
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Center(
                                child: ExoraLogo(iconSize: 22, textHeight: 15),
                              ),
                              const SizedBox(height: 12),

                              // Back & Role Badge Row
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(50, 32),
                                    ),
                                    child: const Text(
                                      '< Back',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        onPressed: vm.isLoading
                                            ? null
                                            : vm.loadData,
                                        icon: const Icon(
                                          Icons.refresh_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        tooltip: 'Refresh',
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          widget.user.role.toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1E1B4B),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Course Info Card
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            exam?.courseCode ?? 'SECJ 3553',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                          Text(
                                            '${exam?.courseName.toUpperCase() ?? 'ARTIFICIAL INTELLIGENCE'} - ${exam?.section ?? '5, 6'}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textHeadline,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      vm.isAdmin
                                          ? 'View Only'
                                          : 'Script Collection',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryBlue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),

                              if (vm.isLeadInvigilator) ...[
                                InkWell(
                                  onTap: _openZoneAssignment,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 11,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD9D6FE),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(7),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF4F46E5),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.grid_view_rounded,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Zone Area Assignment',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF1E1B4B),
                                                ),
                                              ),
                                              Text(
                                                vm.myAssignments.isEmpty
                                                    ? 'Assign, edit, or swap collector seat ranges'
                                                    : 'My Zone: ${vm.assignedRangesLabel} • Tap to manage all zones',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Color(0xFF374151),
                                                ),
                                              ),
                                            ],
                                          ),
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
                                const SizedBox(height: 10),
                              ],

                              if (vm.canViewAllSections &&
                                  vm.availableSections.isNotEmpty) ...[
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _AdminSectionPill(
                                        label: 'ALL',
                                        isSelected: vm.selectedSection == 'ALL',
                                        onTap: () => vm.setSectionFilter('ALL'),
                                      ),
                                      const SizedBox(width: 8),
                                      ...vm.availableSections.map((sec) {
                                        final padded = sec.padLeft(2, '0');
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            right: 8,
                                          ),
                                          child: _AdminSectionPill(
                                            label: 'SEC $padded',
                                            isSelected:
                                                vm.selectedSection == sec,
                                            onTap: () =>
                                                vm.setSectionFilter(sec),
                                          ),
                                        );
                                      }),
                                      if (vm.isLeadInvigilator)
                                        _AdminSectionPill(
                                          label: 'ASSIGNED ZONE',
                                          icon: Icons.location_on_rounded,
                                          isSelected:
                                              vm.selectedSection == 'ASSIGNED',
                                          onTap: () =>
                                              vm.setSectionFilter('ASSIGNED'),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],

                              if (vm.errorMessage != null) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.errorRed,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        color: AppColors.errorRed,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          vm.errorMessage!,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.errorRed,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: vm.loadData,
                                        child: const Text('Retry'),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],

                              if (!hasSeats)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    (!vm.canViewAllSections ||
                                            vm.isAssignedZoneTab)
                                        ? 'No collection zone has been assigned to you yet. Tap "Zone Area Assignment" above to assign your seats.'
                                        : 'No student seat records found for this exam session.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: const Color(0xFF38BDF8),
                                      width: 1.5,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x1A000000),
                                        blurRadius: 12,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              headerTitle,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF1E1B4B),
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Text(
                                            '${vm.visibleStudents.length}/${vm.totalVisibleSeats} Students',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Submitted: ${vm.collectedCount}/${vm.visibleStudents.length}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF166534),
                                            ),
                                          ),
                                          const Row(
                                            children: [
                                              _ScriptStatusLegend(
                                                color: Color(0xFF4ADE80),
                                                label: 'Submitted',
                                              ),
                                              SizedBox(width: 10),
                                              _ScriptStatusLegend(
                                                color: Color(0xFFE5E7EB),
                                                label: 'Pending',
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),

                                      Column(
                                        children: List.generate(rowsPerCol, (
                                          rowIndex,
                                        ) {
                                          return Padding(
                                            padding: EdgeInsets.only(
                                              bottom: rowIndex == aisleAfterRow
                                                  ? 16.0
                                                  : 8.0,
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: List.generate(numCols, (
                                                colIndex,
                                              ) {
                                                final seatNum =
                                                    _seatNumberAtGridPosition(
                                                      rowFromTop: rowIndex,
                                                      colFromLeft: colIndex,
                                                      rowsPerCol: rowsPerCol,
                                                      startSeat: totalStart,
                                                    );

                                                if (seatNum > totalEnd ||
                                                    !vm.isSeatVisible(
                                                      seatNum,
                                                    )) {
                                                  return const Expanded(
                                                    child: SizedBox(),
                                                  );
                                                }

                                                final student = vm
                                                    .getStudentAtSeat(seatNum);
                                                final isSubmitted =
                                                    student?.scriptCollected ??
                                                    false;

                                                final Color avatarFill =
                                                    isSubmitted
                                                    ? const Color(0xFF4ADE80)
                                                    : const Color(0xFFE5E7EB);
                                                final Color badgeFill =
                                                    isSubmitted
                                                    ? const Color(0xFF4ADE80)
                                                    : const Color(0xFFF3F4F6);

                                                return Expanded(
                                                  child: GestureDetector(
                                                    onTap: () =>
                                                        _showStudentScriptCard(
                                                          student,
                                                          seatNum,
                                                        ),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Container(
                                                          width: 18,
                                                          height: 18,
                                                          decoration: BoxDecoration(
                                                            shape:
                                                                BoxShape.circle,
                                                            color: avatarFill,
                                                            border: Border.all(
                                                              color:
                                                                  const Color(
                                                                    0xFF111827,
                                                                  ),
                                                              width: 1.3,
                                                            ),
                                                          ),
                                                          child: isSubmitted
                                                              ? const Icon(
                                                                  Icons.check,
                                                                  size: 12,
                                                                  color: Color(
                                                                    0xFF064E3B,
                                                                  ),
                                                                )
                                                              : null,
                                                        ),
                                                        const SizedBox(
                                                          height: 2,
                                                        ),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 7,
                                                                vertical: 2,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: badgeFill,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  4,
                                                                ),
                                                            border: Border.all(
                                                              color:
                                                                  const Color(
                                                                    0xFF111827,
                                                                  ),
                                                              width: 1.3,
                                                            ),
                                                          ),
                                                          child: Text(
                                                            'S${seatNum.toString().padLeft(2, '0')}',
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 10,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Color(
                                                                    0xFF111827,
                                                                  ),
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
                                ),
                              const SizedBox(height: 16),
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

class _AdminSectionPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _AdminSectionPill({
    required this.label,
    this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final contentColor = isSelected ? Colors.white : const Color(0xFF1E1B4B);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF4F46E5)
              : Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: contentColor),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: contentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScriptStatusLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _ScriptStatusLegend({required this.color, required this.label});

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
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
