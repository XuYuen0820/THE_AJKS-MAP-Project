import 'package:flutter/material.dart';
import '../../../core/models/staff_user.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/widgets/exora_logo.dart';
import '../viewmodels/attendance_viewmodel.dart';
import '../widgets/attendance_seat_layout.dart';
import '../widgets/attendance_list_layout.dart';
import '../widgets/attendance_bottom_sheet.dart';
import '../models/attendance_model.dart';

class AttendanceRecordView extends StatefulWidget {
  final StaffUser user;
  final String sessionId;
  final String sectionId;
  final String sectionCode;
  final String courseCode;
  final AttendanceViewModel viewModel;
  final AttendanceLayoutMode initialMode;

  const AttendanceRecordView({
    super.key,
    required this.user,
    required this.sessionId,
    required this.sectionId,
    required this.sectionCode,
    required this.courseCode,
    required this.viewModel,
    this.initialMode = AttendanceLayoutMode.seatLayout,
  });

  @override
  State<AttendanceRecordView> createState() => _AttendanceRecordViewState();
}

class _AttendanceRecordViewState extends State<AttendanceRecordView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    final isAdmin = widget.user.role.toLowerCase().contains('admin');

    widget.viewModel.init(
      sessionId: widget.sessionId,
      sectionId: widget.sectionId,
      sectionCode: widget.sectionCode,
      initialMode: isAdmin ? AttendanceLayoutMode.listLayout : widget.initialMode,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  void _showAttendanceSheet(AttendanceRecord record) {
    final roleStr = widget.user.role.toLowerCase();
    final canEdit = !roleStr.contains('admin');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AttendanceBottomSheet(
        record: record,
        viewModel: widget.viewModel,
        canEdit: canEdit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final roleStr = widget.user.role.toLowerCase();
        final canEdit = !roleStr.contains('admin');
        final isAdmin = roleStr.contains('admin');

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
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : vm.error != null
                      ? Center(child: Text('Error: ${vm.error}', style: const TextStyle(color: Colors.white)))
                      : SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('< Back', style: TextStyle(color: Colors.white)),
                                      ),
                                      const ExoraLogo(iconSize: 22, textHeight: 15),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(20),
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
                                  const SizedBox(height: 12),

                                  // Info & Layout Switcher
                                  Container(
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
                                                widget.courseCode,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textMuted,
                                                ),
                                              ),
                                              const Text(
                                                'ATTENDANCE RECORD',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.textHeadline,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!isAdmin)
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
                                                  onTap: () => vm.setLayoutMode(AttendanceLayoutMode.seatLayout),
                                                ),
                                                _LayoutTab(
                                                  label: 'List',
                                                  isActive: vm.layoutMode == AttendanceLayoutMode.listLayout,
                                                  onTap: () => vm.setLayoutMode(AttendanceLayoutMode.listLayout),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  // SEARCH BAR
                                  Container(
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
                                        prefixIcon: const Icon(Icons.search, color: Color(0xFF312E81), size: 20),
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
                                  ),
                                  const SizedBox(height: 10),

                                  // SECTION FILTER PILLS
                                  if (vm.availableSections.isNotEmpty) ...[
                                    SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: [
                                          _SectionPill(
                                            label: 'ALL',
                                            isSelected: vm.selectedSection == 'ALL',
                                            onTap: () => vm.setSectionFilter('ALL'),
                                          ),
                                          const SizedBox(width: 8),
                                          ...vm.availableSections.map((sec) {
                                            return Padding(
                                              padding: const EdgeInsets.only(right: 8),
                                              child: _SectionPill(
                                                label: 'SEC ${sec.padLeft(2, '0')}',
                                                isSelected: vm.selectedSection == sec,
                                                onTap: () => vm.setSectionFilter(sec),
                                              ),
                                            );
                                          }),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                  ],

                                  // Summary Card
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF312E81),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      children: [
                                        _StatItem(label: 'Total', value: vm.totalCandidates, color: Colors.white),
                                        _StatItem(label: 'Present', value: vm.presentCandidates, color: const Color(0xFF6EE7B7)),
                                        _StatItem(label: 'Absent', value: vm.absentCandidates, color: const Color(0xFFF87171)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),

                                  // Active Layout
                                  if (vm.filteredRecords.isEmpty)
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
                                  else if (vm.layoutMode == AttendanceLayoutMode.seatLayout)
                                    AttendanceSeatLayout(
                                      records: vm.filteredRecords,
                                      canEdit: canEdit,
                                      onTapRecord: _showAttendanceSheet,
                                    )
                                  else
                                    AttendanceListLayout(
                                      records: vm.filteredRecords,
                                      canEdit: canEdit,
                                      isAdmin: isAdmin,
                                      onTapRecord: _showAttendanceSheet,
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

class _LayoutTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _LayoutTab({required this.label, required this.isActive, required this.onTap});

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

  const _SectionPill({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4F46E5) : Colors.white.withValues(alpha: 0.85),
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

  const _StatItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[400])),
        Text('$value', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}