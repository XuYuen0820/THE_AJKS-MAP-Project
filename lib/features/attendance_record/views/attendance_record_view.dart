import 'package:flutter/material.dart';

import '../../../core/models/staff_user.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/section_label_helper.dart';
import '../../../core/widgets/exora_logo.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../models/attendance_model.dart';
import '../viewmodels/attendance_viewmodel.dart';
import '../widgets/attendance_bottom_sheet.dart';
import '../widgets/attendance_list_layout.dart';
import '../widgets/attendance_seat_layout.dart';

class AttendanceRecordView extends StatefulWidget {
  final StaffUser user;
  final String sessionId;
  final String sectionId;
  final String sectionCode;
  final String courseCode;
  final AttendanceLayoutMode initialMode;

  const AttendanceRecordView({
    super.key,
    required this.user,
    required this.sessionId,
    required this.sectionId,
    required this.sectionCode,
    required this.courseCode,
    this.initialMode = AttendanceLayoutMode.seatLayout,
  });

  @override
  State<AttendanceRecordView> createState() => _AttendanceRecordViewState();
}

class _AttendanceRecordViewState extends State<AttendanceRecordView> {
  late AttendanceViewModel _viewModel;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = AttendanceViewModel();

    final isAdmin = widget.user.role.toLowerCase().contains('admin');

    _viewModel.init(
      sessionId: widget.sessionId,
      sectionId: widget.sectionId,
      sectionCode: widget.sectionCode,
      initialMode: isAdmin
          ? AttendanceLayoutMode.listLayout
          : widget.initialMode,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _showAttendanceSheet(AttendanceRecord record) {
    final roleStr = widget.user.role.toLowerCase();
    // Only non-admins on ongoing DK exams can edit attendance
    final canEdit = !roleStr.contains('admin') && _viewModel.isOngoingExam;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AttendanceBottomSheet(
        record: record,
        viewModel: _viewModel,
        canEdit: canEdit,
      ),
    );
  }

  Future<void> _handleSwipeStatus(
    AttendanceRecord record,
    AttendanceStatus status,
  ) async {
    final err = await _viewModel.setAttendanceStatus(record, status);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  int _getGridStartSeat(AttendanceViewModel vm) {
    final bool isDk = vm.hallType.toUpperCase() == 'DK';
    if (!isDk && vm.filteredRecords.isNotEmpty) {
      return vm.filteredRecords
          .map((r) => r.rawSeatNumber)
          .reduce((a, b) => a < b ? a : b);
    }
    return 1;
  }

  Widget _buildHeader() {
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

  Widget _buildUpcomingBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF59E0B)),
      ),
      child: const Text(
        'Upcoming exam — attendance cannot be marked until the exam is ongoing.',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFF92400E),
        ),
      ),
    );
  }

Widget _buildCourseCard(
    AttendanceViewModel vm,
    bool isAdmin, {
    bool showLayoutToggle = true,
  }) {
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
                  '${widget.courseCode} • ${vm.hallType}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  (isAdmin || !vm.isOngoingExam)
                      ? 'ATTENDANCE (VIEW ONLY)'
                      : 'ATTENDANCE RECORD',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textHeadline,
                  ),
                ),
              ],
            ),
          ),
          if (showLayoutToggle)
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  _LayoutTab(
                    label: 'Seat',
                    isActive: vm.layoutMode == AttendanceLayoutMode.seatLayout,
                    onTap: () =>
                        vm.setLayoutMode(AttendanceLayoutMode.seatLayout),
                  ),
                  _LayoutTab(
                    label: 'List',
                    isActive: vm.layoutMode == AttendanceLayoutMode.listLayout,
                    onTap: () =>
                        vm.setLayoutMode(AttendanceLayoutMode.listLayout),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(AttendanceViewModel vm) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => vm.setSearchQuery(val),
        decoration: InputDecoration(
          hintText: 'Search name, matric, or seat...',
          hintStyle: TextStyle(fontSize: 13, color: Colors.grey[500]),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF312E81),
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    vm.setSearchQuery('');
                    FocusScope.of(context).unfocus();
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSectionPills(AttendanceViewModel vm) {
    final bool isDk = vm.hallType.toUpperCase() == 'DK';
    if (isDk) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _SectionPill(
              label: 'SEC 1–5 (${vm.hallType})',
              isSelected: true,
              onTap: () {},
            ),
          ],
        ),
      );
    }

    if (vm.availableSections.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: vm.availableSections.map((sec) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _SectionPill(
              label: formatSectionWithVenue(sec, vm.hallType),
              isSelected: vm.selectedSection == sec,
              onTap: () => vm.setSectionFilter(sec),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSummaryCard(AttendanceViewModel vm) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF312E81),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            label: 'Total',
            value: vm.totalCandidates,
            color: Colors.white,
          ),
          _StatItem(
            label: 'Present',
            value: vm.presentCandidates,
            color: const Color(0xFF6EE7B7),
          ),
          _StatItem(
            label: 'Absent',
            value: vm.absentCandidates,
            color: const Color(0xFFF87171),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitLayout(
    AttendanceViewModel vm,
    bool canEdit,
    bool isAdmin,
  ) {
    final bool isDk = vm.hallType.toUpperCase() == 'DK';
    final int gridStartSeat = _getGridStartSeat(vm);
    final bool isSeatMode = vm.layoutMode == AttendanceLayoutMode.seatLayout;

    // Shared top header & controls
    final headerControls = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 12),
        _buildCourseCard(vm, isAdmin),
        if (!vm.isOngoingExam) ...[
          const SizedBox(height: 8),
          _buildUpcomingBanner(),
        ],
        const SizedBox(height: 10),
        _buildSearchBar(vm),
        const SizedBox(height: 10),
        if (isDk || vm.availableSections.isNotEmpty) ...[
          _buildSectionPills(vm),
          const SizedBox(height: 10),
        ],
        _buildSummaryCard(vm),
        const SizedBox(height: 14),
      ],
    );

    // 1. SEAT MODE: Static page + pinch-to-zoom / pan
    if (isSeatMode) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headerControls,
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: (vm.filteredRecords.isEmpty && !isDk)
                        ? const Center(
                            child: Text(
                              'No students found matching your search.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: InteractiveViewer(
                              minScale: 0.5,
                              maxScale: 4.0,
                              boundaryMargin: const EdgeInsets.all(60),
                              constrained: false,
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: AttendanceSeatLayout(
                                  records: vm.filteredRecords,
                                  rows: vm.examRows,
                                  columns: vm.examColumns,
                                  startSeat: gridStartSeat,
                                  hallType: vm.hallType,
                                  aisleAfterRows: vm.aisleAfterRows,
                                  aisleAfterColumns: vm.aisleAfterColumns,
                                  canEdit: canEdit,
                                  onTapRecord: _showAttendanceSheet,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 2. LIST MODE: Normal scrollable page
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headerControls,
              if (vm.filteredRecords.isEmpty && !isDk)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'No students found matching your search.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                )
              else
                AttendanceListLayout(
                  records: vm.filteredRecords,
                  canEdit: canEdit,
                  isAdmin: isAdmin,
                  onTapRecord: _showAttendanceSheet,
                  onSwipeStatus: _handleSwipeStatus,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLandscapeSplitLayout(
    AttendanceViewModel vm,
    bool canEdit,
    bool isAdmin,
  ) {
    final bool isDk = vm.hallType.toUpperCase() == 'DK';
    final int gridStartSeat = _getGridStartSeat(vm);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 10),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // LEFT: Dynamic Seat Grid (60%)
                Expanded(
                  flex: 6,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: AttendanceSeatLayout(
                        records: vm.filteredRecords,
                        rows: vm.examRows,
                        columns: vm.examColumns,
                        startSeat: gridStartSeat,
                        hallType: vm.hallType,
                        aisleAfterRows: vm.aisleAfterRows,
                        aisleAfterColumns: vm.aisleAfterColumns,
                        canEdit: canEdit,
                        onTapRecord: _showAttendanceSheet,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // RIGHT: Controls + List (40%)
                Expanded(
                  flex: 4,
                  child: Column(
                    children: [
                      _buildCourseCard(vm, isAdmin, showLayoutToggle: false),
                      if (!vm.isOngoingExam) ...[
                        const SizedBox(height: 8),
                        _buildUpcomingBanner(),
                      ],
                      const SizedBox(height: 8),
                      _buildSearchBar(vm),
                      const SizedBox(height: 8),
                      if (isDk || vm.availableSections.isNotEmpty) ...[
                        _buildSectionPills(vm),
                        const SizedBox(height: 8),
                      ],
                      _buildSummaryCard(vm),
                      const SizedBox(height: 8),
                      Expanded(
                        child: vm.filteredRecords.isEmpty
                            ? Container(
                                width: double.infinity,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Text(
                                  'No students found.',
                                  style: TextStyle(color: AppColors.textMuted),
                                ),
                              )
                            : SingleChildScrollView(
                                child: AttendanceListLayout(
                                  records: vm.filteredRecords,
                                  canEdit: canEdit,
                                  isAdmin: isAdmin,
                                  onTapRecord: _showAttendanceSheet,
                                  onSwipeStatus: _handleSwipeStatus,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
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
      listenable: _viewModel,
      builder: (context, _) {
        final vm = _viewModel;
        final roleStr = widget.user.role.toLowerCase();
        final isAdmin = roleStr.contains('admin');
        final canEdit = !isAdmin && vm.isOngoingExam;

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
              child: vm.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : vm.error != null
                  ? Center(
                      child: Text(
                        'Error: ${vm.error}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    )
                  : ResponsiveLayout(
                      portrait: _buildPortraitLayout(vm, canEdit, isAdmin),
                      landscape: _buildLandscapeSplitLayout(
                        vm,
                        canEdit,
                        isAdmin,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _LayoutTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _LayoutTab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF4F46E5) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.white : Colors.grey[600],
          ),
        ),
      ),
    );
  }
}

class _SectionPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SectionPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : const Color(0xFF1E1B4B),
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[400])),
        Text(
          '$value',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
