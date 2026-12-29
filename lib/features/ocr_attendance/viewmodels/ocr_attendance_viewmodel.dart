// Path: lib/features/ocr_attendance/viewmodels/ocr_attendance_viewmodel.dart
import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import '../../attendance_record/models/attendance_model.dart';
import '../../attendance_record/services/attendance_service.dart';
import '../models/ocr_scan_result.dart';
import '../services/ocr_attendance_service.dart';
import '../../attendance_record/services/firebase_attendance_service.dart';

// Ref: 08_mvvm.md > ViewModel & ChangeNotifier | https://docs.flutter.dev/learn/pathway/tutorial/listenable-builder.md
class OcrAttendanceViewModel extends ChangeNotifier {
  final OcrAttendanceService _ocr;
  final FirebaseAttendanceService _attendance;

  OcrAttendanceViewModel(this._ocr, this._attendance);

  String _sessionId = '';
  bool isQrMode = false;
  bool isProcessing = false;
  bool isConfirming = false;
  String? cameraError;
  String? errorMessage;

  List<AttendanceRecord> roster = [];
  OcrScanResult? scanResult;
  AttendanceRecord? verifiedStudent;
  String? capturedImagePath;

  StreamSubscription<List<AttendanceRecord>>? _rosterSub;
  Timer? _scanTimer;
  bool _disposed = false;

  CameraController? get cameraController => _ocr.camera;
  bool get isCameraReady => _ocr.isCameraReady;
  bool get isFlashOn => _ocr.isFlashOn;
  double get zoomLevel => _ocr.zoom;

  Future<void> init(String sessionId) async {
    _sessionId = sessionId;
    _rosterSub?.cancel();
    _rosterSub = _attendance.watchExamAttendance(sessionId).listen(
      (records) {
        roster = records;
        _notify();
      },
      onError: (e) {
        errorMessage = 'Failed to load roster: $e';
        _notify();
      },
    );
    await retryCamera();
  }

  Future<void> retryCamera() async {
    if (isQrMode) return;
    _stopAutoScan();
    cameraError = null;
    _notify();
    try {
      await _ocr.initCamera();
      _startAutoScan();
    } catch (e) {
      cameraError = e.toString().replaceFirst('Exception: ', '');
    }
    _notify();
  }

  void _startAutoScan() {
    _stopAutoScan();
    if (_disposed || isQrMode || !isCameraReady) return;
    _scanTimer = Timer.periodic(
      const Duration(milliseconds: 1200),
      (_) => _autoScanTick(),
    );
  }

  void _stopAutoScan() {
    _scanTimer?.cancel();
    _scanTimer = null;
  }

  Future<void> _autoScanTick() async {
    if (_disposed ||
        isQrMode ||
        isProcessing ||
        !isCameraReady ||
        scanResult != null ||
        verifiedStudent != null ||
        roster.isEmpty) {
      return;
    }

    isProcessing = true;
    try {
      final capture = await _ocr.captureAndRecognize();
      if (_disposed || isQrMode) return;

      final match = OcrAttendanceService.matchRoster(capture.text, roster);
      if (match.isMatched) {
        if (match.student!.isPresent) {
          errorMessage = '${match.student!.name} is already Present.';
          _notify();
          return;
        }
        _stopAutoScan();
        capturedImagePath = capture.imagePath;
        scanResult = match;
        errorMessage = null;
        _notify();
      }
    } catch (_) {
    } finally {
      isProcessing = false;
    }
  }

  Future<void> setQrMode(bool qrMode) async {
    if (isQrMode == qrMode) return;
    isQrMode = qrMode;
    scanResult = null;
    verifiedStudent = null;
    capturedImagePath = null;
    errorMessage = null;
    _stopAutoScan();
    _notify();

    if (qrMode) {
      await _ocr.disposeCamera();
      _notify();
    } else {
      await retryCamera();
    }
  }

  Future<void> toggleFlash() async {
    try {
      await _ocr.toggleFlash();
      _notify();
    } catch (_) {}
  }

  Future<void> setZoom(double level) async {
    try {
      await _ocr.setZoom(level);
      _notify();
    } catch (_) {}
  }

  Future<void> disposeCamera() async {
  _stopAutoScan();
  await _ocr.disposeCamera();
}

  Future<void> confirmMarkPresent() async {
    final student = scanResult?.student;
    if (student == null || isConfirming) return;

    if (student.isPresent) {
      verifiedStudent = student;
      scanResult = null;
      _notify();
      return;
    }

    isConfirming = true;
    errorMessage = null;
    _notify();
    try {
      await _attendance.setAttendanceStatus(
        sessionId: _sessionId,
        sectionId: student.section,
        studentId: student.id,
        newStatus: AttendanceStatus.present,
      );
      verifiedStudent = student.copyWith(status: AttendanceStatus.present);
      scanResult = null;
    } catch (e) {
      errorMessage = 'Update failed: $e';
    } finally {
      isConfirming = false;
      _notify();
    }
  }

  void resetToScan() {
    scanResult = null;
    verifiedStudent = null;
    capturedImagePath = null;
    errorMessage = null;
    _notify();
    _startAutoScan();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stopAutoScan();
    _rosterSub?.cancel();
    _ocr.dispose();
    super.dispose();
  }
}
