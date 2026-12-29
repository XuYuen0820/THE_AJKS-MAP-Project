// Path: lib/features/qr_attendance/views/qr_attendance_view.dart
import 'package:flutter/material.dart';

import '../../attendance_record/models/attendance_model.dart';
import '../viewmodels/qr_attendance_viewmodel.dart';
import '../widgets/qr_scanner_widget.dart';

class QrAttendanceView extends StatefulWidget {
  final String sessionId;
  final QrAttendanceViewModel viewModel;
  final VoidCallback? onOpenOcrScanner;

  const QrAttendanceView({
    super.key,
    required this.sessionId,
    required this.viewModel,
    this.onOpenOcrScanner,
  });

  @override
  State<QrAttendanceView> createState() => _QrAttendanceViewState();
}

class _QrAttendanceViewState extends State<QrAttendanceView> {
  static const _bg = Color(0xFF0D0E1B);
  static const _frameBorder = Color(0xFFA78BFA);
  static const _mint = Color(0xFF47E0A0);
  static const _purple = Color(0xFF7C3AED);
  static const _navyText = Color(0xFF1E1B4B);

  String? _lastRaw;
  DateTime? _lastTime;

  @override
  void initState() {
    super.initState();
    widget.viewModel.init(widget.sessionId);
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final confirmStudent = vm.scanResult?.student;
        final verifiedStudent = vm.verifiedStudent;

        return Scaffold(
          backgroundColor: _bg,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTopBar(
                    context,
                    vm,
                    showControls:
                        confirmStudent == null && verifiedStudent == null,
                  ),
                  if (confirmStudent != null)
                    _buildConfirmState(vm, confirmStudent)
                  else if (verifiedStudent != null)
                    _buildSuccessState(context, vm, verifiedStudent)
                  else
                    _buildScanningState(vm),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Top bar
  // ---------------------------------------------------------------------------
  Widget _buildTopBar(
    BuildContext context,
    QrAttendanceViewModel vm, {
    required bool showControls,
  }) {
    return Row(
      children: [
        TextButton.icon(
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: EdgeInsets.zero,
          ),
          icon: const Icon(Icons.chevron_left, size: 22),
          label: const Text('Back', style: TextStyle(fontSize: 16)),
        ),
        const Spacer(),
        if (showControls && widget.onOpenOcrScanner != null)
          TextButton.icon(
            onPressed: widget.onOpenOcrScanner,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white12,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            icon: const Icon(Icons.badge_outlined, size: 16),
            label: const Text('OCR Mode', style: TextStyle(fontSize: 12)),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Scanning state
  // ---------------------------------------------------------------------------
  Widget _buildScanningState(QrAttendanceViewModel vm) {
    return Column(
      children: [
        const SizedBox(height: 8),
        _statusPill(
          vm.isCameraReady ? 'Scan in Progress...' : 'Starting Camera...',
        ),
        const SizedBox(height: 18),
        _buildFrame(child: _buildLiveCamera(vm)),
        const SizedBox(height: 16),
        const Text(
          'Place the QR code within the scan area',
          style: TextStyle(color: Colors.white60, fontSize: 13),
        ),
        if (vm.errorMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            vm.errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFF87171), fontSize: 12),
          ),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Confirm state
  // ---------------------------------------------------------------------------
  Widget _buildConfirmState(QrAttendanceViewModel vm, AttendanceRecord student) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        const Text(
          'Confirm student',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Check that the name and student ID match the scanned card.',
          style: TextStyle(color: Colors.white60, fontSize: 13),
        ),
        const SizedBox(height: 16),
        _buildFrame(child: _buildLiveCamera(vm)),
        const SizedBox(height: 18),
        _buildStudentCard(
          student: student,
          isVerified: false,
          headerLeft: const Text(
            'QR DETAILS',
            style: TextStyle(
              color: _purple,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
        ),
        if (vm.errorMessage != null) ...[
          const SizedBox(height: 10),
          Text(
            vm.errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFF87171), fontSize: 12),
          ),
        ],
        const SizedBox(height: 18),
        _primaryButton(
          label: 'Confirm attendance',
          loading: vm.isConfirming,
          onPressed: vm.isConfirming ? null : vm.confirmMarkPresent,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 50,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white38),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: vm.isConfirming ? null : vm.resetToScan,
            child: const Text(
              'Scan again',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Success state
  // ---------------------------------------------------------------------------
  Widget _buildSuccessState(
    BuildContext context,
    QrAttendanceViewModel vm,
    AttendanceRecord student,
  ) {
    return Column(
      children: [
        const SizedBox(height: 8),
        _statusPill('Scan Success!'),
        const SizedBox(height: 18),
        _buildFrame(
          child: _buildLiveCamera(vm),
          overlay: Center(
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black38,
                border: Border.all(color: _mint, width: 3),
              ),
              child: const Icon(Icons.check, color: _mint, size: 46),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _buildStudentCard(
          student: student,
          isVerified: true,
          headerLeft: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _mint.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check, size: 14, color: Color(0xFF059669)),
                SizedBox(width: 4),
                Text(
                  'VERIFIED PRESENT',
                  style: TextStyle(
                    color: Color(0xFF059669),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (vm.verifiedAt != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'Verified at ${TimeOfDay.fromDateTime(vm.verifiedAt!).format(context)}',
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ),
        const SizedBox(height: 18),
        _primaryButton(label: 'Next Student', onPressed: vm.resetToScan),
        const SizedBox(height: 6),
        TextButton(
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          child: const Text(
            'Done',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Camera widget — centered + cover-fitted inside the frame
  // ---------------------------------------------------------------------------
  Widget _buildLiveCamera(QrAttendanceViewModel vm) {
    if (vm.cameraError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                vm.cameraError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: vm.retryCamera,
                child: const Text('Retry Camera'),
              ),
            ],
          ),
        ),
      );
    }

    if (!vm.isCameraReady) {
      return const Center(child: CircularProgressIndicator(color: _mint));
    }

    return Center(
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: 360,
            height: 480,
            child: QrScannerWidget.create(
              onScan: (raw) {
                if (!mounted) return;
                final vm = widget.viewModel;
                if (vm.isProcessing ||
                    vm.scanResult != null ||
                    vm.verifiedStudent != null) {
                  return;
                }

                final trimmed = raw.trim();
                if (trimmed.isEmpty) return;

                final now = DateTime.now();
                if (_lastRaw == trimmed &&
                    _lastTime != null &&
                    now.difference(_lastTime!) < const Duration(seconds: 2)) {
                  return;
                }
                _lastRaw = trimmed;
                _lastTime = now;

                vm.onQrScanned(trimmed);
              },
              onError: () =>
                  widget.viewModel.setCameraError('Camera unavailable'),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared widgets
  // ---------------------------------------------------------------------------
  Widget _primaryButton({
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _purple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onPressed,
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildFrame({required Widget child, Widget? overlay}) {
    return Center(
      child: SizedBox(
        width: 360,
        height: 480,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF151828),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _frameBorder, width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              fit: StackFit.expand,
              children: [
                child,
                ?overlay,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStudentCard({
    required AttendanceRecord student,
    required bool isVerified,
    required Widget headerLeft,
  }) {
    final secLabel = 'Sec ${student.section.padLeft(2, '0')}';
    final seatLabel = student.rawSeatNumber.toString().padLeft(3, '0');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FE),
        borderRadius: BorderRadius.circular(18),
        border: isVerified ? Border.all(color: _mint, width: 2) : null,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              headerLeft,
              Text(
                secLabel,
                style: const TextStyle(
                  color: _navyText,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: const TextStyle(
                        color: _navyText,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      student.matricNumber,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    isVerified ? 'Assigned Seat:' : 'Assigned seat',
                    style: const TextStyle(color: _navyText, fontSize: 12),
                  ),
                  Text(
                    seatLabel,
                    style: const TextStyle(
                      color: _navyText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
      decoration: BoxDecoration(
        color: _mint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: _bg,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}