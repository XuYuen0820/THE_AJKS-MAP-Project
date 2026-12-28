// Path: lib/features/ocr_attendance/views/ocr_attendance_view.dart
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../attendance_record/models/attendance_model.dart';
import '../viewmodels/ocr_attendance_viewmodel.dart';

class OcrAttendanceView extends StatefulWidget {
  final String sessionId;
  final OcrAttendanceViewModel viewModel;
  final VoidCallback? onOpenQrScanner;

  const OcrAttendanceView({
    super.key,
    required this.sessionId,
    required this.viewModel,
    this.onOpenQrScanner,
  });

  @override
  State<OcrAttendanceView> createState() => _OcrAttendanceViewState();
}

class _OcrAttendanceViewState extends State<OcrAttendanceView> {
  static const _bg = Color(0xFF0D0E1B);
  static const _frameBorder = Color(0xFFA78BFA);
  static const _mint = Color(0xFF47E0A0);
  static const _purple = Color(0xFF7C3AED);
  static const _navyText = Color(0xFF1E1B4B);

  @override
  void initState() {
    super.initState();
    widget.viewModel.init(widget.sessionId);
  }

  @override
  void dispose() {
    // NOTE: if the parent owns the ViewModel, do NOT dispose here.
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

        final showControls =
            confirmStudent == null && verifiedStudent == null;

        return Scaffold(
          backgroundColor: _bg,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildTopBar(context, vm, showControls: showControls),
                  if (vm.isQrMode)
                    _buildQrHandoff(vm)
                  else if (confirmStudent != null)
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

  Widget _buildTopBar(
    BuildContext context,
    OcrAttendanceViewModel vm, {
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
        if (showControls) ...[
          if (!vm.isQrMode && vm.isCameraReady)
            IconButton(
              onPressed: vm.toggleFlash,
              icon: Icon(
                vm.isFlashOn ? Icons.flash_on : Icons.flash_off,
                color: Colors.white,
              ),
            ),
          TextButton.icon(
            onPressed: () async {
              await vm.disposeCamera();
              widget.onOpenQrScanner?.call();
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white12,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            icon: Icon(
              vm.isQrMode ? Icons.badge_outlined : Icons.qr_code_scanner,
              size: 16,
            ),
            label: Text(
              vm.isQrMode ? 'OCR Mode' : 'QR Mode',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildScanningState(OcrAttendanceViewModel vm) {
    return Column(
      children: [
        const SizedBox(height: 8),
        _statusPill(
          vm.isCameraReady ? 'Scan in Progress...' : 'Starting Camera...',
        ),
        const SizedBox(height: 18),
        _buildFrame(
          child: _buildLiveCamera(vm),
          overlay: Center(
            child: Container(
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: _mint,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: _mint.withValues(alpha: 0.8),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Place the matric card within the scan area',
          style: TextStyle(color: Colors.white60, fontSize: 13),
        ),
        const SizedBox(height: 16),
        _buildZoomRow(vm),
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

  Widget _buildConfirmState(
    OcrAttendanceViewModel vm,
    AttendanceRecord student,
  ) {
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
        _buildFrame(child: _buildFrozenPreview(vm)),
        const SizedBox(height: 18),
        _buildStudentCard(
          student: student,
          isVerified: false,
          headerLeft: const Text(
            'EXTRACTED DETAILS',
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

  Widget _buildSuccessState(
    BuildContext context,
    OcrAttendanceViewModel vm,
    AttendanceRecord student,
  ) {
    return Column(
      children: [
        const SizedBox(height: 8),
        _statusPill('Scan Success!'),
        const SizedBox(height: 18),
        _buildFrame(
          child: _buildFrozenPreview(vm),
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
    return AspectRatio(
      aspectRatio: 0.92,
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
    );
  }

  Widget _buildLiveCamera(OcrAttendanceViewModel vm) {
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
    return CameraPreview(vm.cameraController!);
  }

  Widget _buildFrozenPreview(OcrAttendanceViewModel vm) {
    if (vm.capturedImagePath != null) {
      return Image.file(File(vm.capturedImagePath!), fit: BoxFit.cover);
    }
    return _buildLiveCamera(vm);
  }

  Widget _buildZoomRow(OcrAttendanceViewModel vm) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [1.0, 2.0].map((level) {
        final active = (vm.zoomLevel - level).abs() < 0.1;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: GestureDetector(
            onTap: () => vm.setZoom(level),
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? Colors.white12 : Colors.transparent,
                border: Border.all(
                  color: active ? _frameBorder : Colors.white38,
                  width: 1.5,
                ),
              ),
              child: Text(
                '${level.toInt()}x',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }).toList(),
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
                    style: const TextStyle(
                      color: _navyText,
                      fontSize: 12,
                    ),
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

  Widget _buildQrHandoff(OcrAttendanceViewModel vm) {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF151828),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _frameBorder),
        ),
        child: Column(
          children: [
            const Icon(Icons.qr_code_2_rounded, size: 56, color: _mint),
            const SizedBox(height: 12),
            const Text(
              'QR Scan',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            _primaryButton(
              label: 'Switch to OCR Mode',
              onPressed: () => vm.setQrMode(false),
            ),
          ],
        ),
      ),
    );
  }
}