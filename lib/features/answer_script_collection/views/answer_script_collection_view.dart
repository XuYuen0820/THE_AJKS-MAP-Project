// Path: lib/features/answer_script_collection/views/answer_script_collection_view.dart
import 'package:flutter/material.dart';

import '../../../app/router.dart';
import '../../../core/models/staff_user.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/section_label_helper.dart';
import '../../../core/widgets/exam_seat_grid.dart';
import '../../../core/widgets/exora_logo.dart';
import '../../../core/widgets/responsive_layout.dart';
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
    this.examId = 'exam003',
  });

  @override
  State<AnswerScriptCollectionView> createState() =>
      _AnswerScriptCollectionViewState();
}

class _AnswerScriptCollectionViewState
    extends State<AnswerScriptCollectionView> {
  /// Used in landscape mode to show the student card on the right panel.
  int? _selectedSeatNum;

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

  bool _isOngoingExam(AnswerScriptCollectionViewModel vm) {
    final exam = vm.examInfo;
    if (exam == null) return false;
    return exam.canAssignSeats || exam.hallType.toUpperCase() == 'DK';
  }

  void _handleSeatTap({
    required ScriptSeatStudent? student,
    required int seatNum,
    required bool isLandscape,
  }) {
    if (isLandscape) {
      setState(() {
        // Tapping the same seat again closes the side panel
        _selectedSeatNum = (_selectedSeatNum == seatNum) ? null : seatNum;
      });
    } else {
      _showStudentScriptSheet(student, seatNum);
    }
  }

  Widget _buildStudentDetailContent({
    required AnswerScriptCollectionViewModel vm,
    required int seatNum,
    required VoidCallback? onClose,
    bool popSheetOnSubmit = false,
    BuildContext? sheetContext,
  }) {
    final bool isOngoing = _isOngoingExam(vm);
    final student = vm.getStudentAtSeat(seatNum);
    final bool isSubmitted = isOngoing && (student?.scriptCollected ?? false);
    final isSaving = student != null && vm.isUpdatingStudent(student.docId);
    final seatLabel = seatNum.toString().padLeft(2, '0');
    final canEditThisSeat =
        isOngoing && vm.canSubmitScripts && vm.isSeatInMyZone(seatNum);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                      isOngoing
                          ? (isSubmitted ? 'Submitted' : 'Pending')
                          : 'Upcoming',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isSubmitted
                            ? const Color(0xFF166534)
                            : const Color(0xFF4B5563),
                      ),
                    ),
                  ),
                if (onClose != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                  ),
                ],
              ],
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
                  'Section: ${student.section}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Attendance: ${student.attendanceStatus}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (canEditThisSeat) ...[
            const SizedBox(height: 14),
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
                            if (popSheetOnSubmit &&
                                sheetContext != null &&
                                sheetContext.mounted) {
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
                            'Submitted',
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
                      minimumSize: const Size(76, 44),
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
              !isOngoing
                  ? 'Upcoming exam — script submission is disabled until the exam starts.'
                  : vm.isAdmin
                  ? 'View-only mode: script submission is updated by invigilators.'
                  : 'Outside your assigned zone (${vm.myAssignments.isEmpty ? 'None' : vm.assignedRangesLabel}): monitoring view only.',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ] else
          const Text(
            'Unoccupied seat',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
      ],
    );
  }

  void _showStudentScriptSheet(ScriptSeatStudent? initialStudent, int seatNum) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                _buildStudentDetailContent(
                  vm: widget.viewModel,
                  seatNum: seatNum,
                  onClose: null,
                  popSheetOnSubmit: true,
                  sheetContext: sheetContext,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Map<int, ExamSeatItemData> _buildSeatMap(AnswerScriptCollectionViewModel vm) {
    final bool isOngoing = _isOngoingExam(vm);
    final Map<int, ExamSeatItemData> map = {};
    for (final student in vm.visibleStudents) {
      final seatNum = student.seatNumber;
      final bool isSubmitted = isOngoing && student.scriptCollected;
      final bool isSelected = _selectedSeatNum == seatNum;
      map[seatNum] = ExamSeatItemData(
        seatNumber: seatNum,
        label: seatNum.toString().padLeft(2, '0'),
        fillColor: isSubmitted
            ? const Color(0xFF4ADE80)
            : isSelected
            ? const Color(0xFFD9D6FE)
            : const Color(0xFFF3F4F6),
        borderColor: isSelected
            ? const Color(0xFF4F46E5)
            : const Color(0xFF111827),
        textColor: const Color(0xFF111827),
      );
    }
    return map;
  }

  Widget _buildTopBar(AnswerScriptCollectionViewModel vm) {
    return Row(
      children: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(44, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            '< Back',
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        const SizedBox(width: 4),
        const ExoraLogo(iconSize: 20, textHeight: 14),
        const Spacer(),
        IconButton(
          onPressed: vm.isLoading ? null : vm.loadData,
          icon: const Icon(
            Icons.refresh_rounded,
            color: Colors.white,
            size: 19,
          ),
          tooltip: 'Refresh',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              widget.user.role.toUpperCase(),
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
    );
  }

  Widget _buildCourseCard(AnswerScriptCollectionViewModel vm, bool isOngoing) {
    final exam = vm.examInfo;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  '${exam?.courseName.toUpperCase() ?? 'ARTIFICIAL INTELLIGENCE'} - ${exam?.section ?? '1'}',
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
            vm.isAdmin || !isOngoing ? 'View Only' : 'Script Collection',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionPillsRow(
    AnswerScriptCollectionViewModel vm,
    bool isOngoing,
    String hallType,
  ) {
    if (vm.isDKHall) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            if (vm.canViewAllSections) ...[
              _AdminSectionPill(
                label: 'SEC 1–5 ($hallType)',
                isSelected: vm.selectedSection == 'DK_ALL',
                onTap: () => vm.setSectionFilter('DK_ALL'),
              ),
              const SizedBox(width: 8),
            ],
            if (vm.isLeadInvigilator || !vm.canViewAllSections)
              _AdminSectionPill(
                label: 'ASSIGNED ZONE',
                icon: Icons.location_on_rounded,
                isSelected:
                    !vm.canViewAllSections || vm.selectedSection == 'ASSIGNED',
                onTap: () => vm.setSectionFilter('ASSIGNED'),
              ),
          ],
        ),
      );
    }

    if (vm.canViewAllSections && vm.availableSections.isNotEmpty) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ...vm.availableSections.map((sec) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _AdminSectionPill(
                  label: formatSectionWithVenue(sec, hallType),
                  isSelected: vm.selectedSection == sec,
                  onTap: () => vm.setSectionFilter(sec),
                ),
              );
            }),
            if (vm.isLeadInvigilator && isOngoing)
              _AdminSectionPill(
                label: 'ASSIGNED ZONE',
                icon: Icons.location_on_rounded,
                isSelected: vm.selectedSection == 'ASSIGNED',
                onTap: () => vm.setSectionFilter('ASSIGNED'),
              ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildZoneBanner(AnswerScriptCollectionViewModel vm) {
    final exam = vm.examInfo;
    if (vm.isLeadInvigilator && (exam?.canAssignSeats ?? false)) {
      return InkWell(
        onTap: _openZoneAssignment,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFD9D6FE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF4F46E5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.grid_view_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  vm.myAssignments.isEmpty
                      ? 'Zone Area Assignment • Tap to assign collector seat ranges'
                      : 'My Zone: ${vm.assignedRangesLabel} • Tap to manage all zones',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E1B4B),
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Color(0xFF1E1B4B),
              ),
            ],
          ),
        ),
      );
    }

    if (vm.isLeadInvigilator) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF59E0B)),
        ),
        child: const Text(
          'Upcoming exam — seat assignment is only available for ongoing exams (DK 1).',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF92400E),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildSeatGridCard({
    required AnswerScriptCollectionViewModel vm,
    required bool isOngoing,
    required String headerTitle,
    required String hallType,
    required int rows,
    required int cols,
    required List<int> aisles,
    required List<int> colAisles,
    required bool isLandscape,
  }) {
    final exam = vm.examInfo;
    final int displaySubmitted = isOngoing ? vm.collectedCount : 0;
    final int gridStartSeat = (!isOngoing && vm.visibleStudents.isNotEmpty)
        ? vm.visibleStudents
              .map((s) => s.seatNumber)
              .reduce((a, b) => a < b ? a : b)
        : (exam?.seatStart ?? 1);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF38BDF8), width: 1.5),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Submitted: $displaySubmitted/${vm.visibleStudents.length}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isOngoing
                      ? const Color(0xFF166534)
                      : AppColors.textMuted,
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
          const SizedBox(height: 10),
          ExamSeatGrid(
            rows: rows,
            columns: cols,
            startSeat: gridStartSeat,
            hallType: hallType,
            aisleAfterRows: aisles,
            aisleAfterColumns: colAisles,
            seatDataMap: _buildSeatMap(vm),
            visibleSeats: isOngoing ? vm.visibleSeatFilter : null,
            onSeatTap: (seatNum) {
              final student = vm.getStudentAtSeat(seatNum);
              _handleSeatTap(
                student: student,
                seatNum: seatNum,
                isLandscape: isLandscape,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitLayout({
    required AnswerScriptCollectionViewModel vm,
    required bool isOngoing,
    required bool showEmptyAssigned,
    required String headerTitle,
    required String hallType,
    required int rows,
    required int cols,
    required List<int> aisles,
    required List<int> colAisles,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(vm),
              const SizedBox(height: 10),
              _buildCourseCard(vm, isOngoing),
              const SizedBox(height: 10),
              _buildZoneBanner(vm),
              const SizedBox(height: 10),
              _buildSectionPillsRow(vm, isOngoing, hallType),
              const SizedBox(height: 10),
              if (showEmptyAssigned)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'No collection zone has been assigned to you yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                )
              else
                _buildSeatGridCard(
                  vm: vm,
                  isOngoing: isOngoing,
                  headerTitle: headerTitle,
                  hallType: hallType,
                  rows: rows,
                  cols: cols,
                  aisles: aisles,
                  colAisles: colAisles,
                  isLandscape: false,
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout({
    required AnswerScriptCollectionViewModel vm,
    required bool isOngoing,
    required bool showEmptyAssigned,
    required String headerTitle,
    required String hallType,
    required int rows,
    required int cols,
    required List<int> aisles,
    required List<int> colAisles,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTopBar(vm),
          const SizedBox(height: 8),
          // Full-width course bar across the top
          _buildCourseCard(vm, isOngoing),
          const SizedBox(height: 8),
          // Full-width filter & zone banner row
          Row(
            children: [
              Expanded(child: _buildSectionPillsRow(vm, isOngoing, hallType)),
              if (vm.isLeadInvigilator) ...[
                const SizedBox(width: 12),
                Flexible(child: _buildZoneBanner(vm)),
              ],
            ],
          ),
          const SizedBox(height: 10),
          // Seat grid (left) + Side detail card (right when a seat is tapped)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: _selectedSeatNum != null ? 7 : 10,
                  child: SingleChildScrollView(
                    child: showEmptyAssigned
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'No collection zone has been assigned to you yet.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                          )
                        : _buildSeatGridCard(
                            vm: vm,
                            isOngoing: isOngoing,
                            headerTitle: headerTitle,
                            hallType: hallType,
                            rows: rows,
                            cols: cols,
                            aisles: aisles,
                            colAisles: colAisles,
                            isLandscape: true,
                          ),
                  ),
                ),
                if (_selectedSeatNum != null) ...[
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 3,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF7C3AED),
                          width: 1.5,
                        ),
                      ),
                      child: SingleChildScrollView(
                        child: _buildStudentDetailContent(
                          vm: vm,
                          seatNum: _selectedSeatNum!,
                          onClose: () =>
                              setState(() => _selectedSeatNum = null),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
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
        final bool isOngoing = _isOngoingExam(vm);
        final bool isAssignedTab =
            isOngoing && (!vm.canViewAllSections || vm.isAssignedZoneTab);
        final bool showEmptyAssigned =
            isAssignedTab && vm.myAssignments.isEmpty;

        final int rows = exam?.seatRows ?? 10;
        final int cols = exam?.seatColumns ?? 7;
        final List<int> aisles = exam?.aisleAfterRows ?? const [5];
        final List<int> colAisles = exam?.aisleAfterColumns ?? const [0, 3];
        final String hallType = exam?.hallType ?? 'BT';

        final String headerTitle;
        if (isAssignedTab) {
          headerTitle = vm.myAssignments.isEmpty
              ? 'Assigned Zone (None)'
              : 'Assigned Zone (${vm.assignedRangesLabel})';
        } else if (!isOngoing && vm.assignedSectionForUser != null) {
          headerTitle = formatSectionWithVenue(
            vm.assignedSectionForUser!,
            hallType,
          );
        } else if (vm.isDKAllTab) {
          headerTitle = 'All Sections (1–5) • $hallType';
        } else if (vm.selectedSection.isNotEmpty) {
          headerTitle = formatSectionWithVenue(vm.selectedSection, hallType);
        } else {
          headerTitle = 'Section ${exam?.section ?? '1'}';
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
              child: vm.isLoading && exam == null
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : vm.errorMessage != null && exam == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Error loading ${vm.examId}:\n${vm.errorMessage}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: vm.loadData,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ResponsiveLayout(
                      portrait: _buildPortraitLayout(
                        vm: vm,
                        isOngoing: isOngoing,
                        showEmptyAssigned: showEmptyAssigned,
                        headerTitle: headerTitle,
                        hallType: hallType,
                        rows: rows,
                        cols: cols,
                        aisles: aisles,
                        colAisles: colAisles,
                      ),
                      landscape: _buildLandscapeLayout(
                        vm: vm,
                        isOngoing: isOngoing,
                        showEmptyAssigned: showEmptyAssigned,
                        headerTitle: headerTitle,
                        hallType: hallType,
                        rows: rows,
                        cols: cols,
                        aisles: aisles,
                        colAisles: colAisles,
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
