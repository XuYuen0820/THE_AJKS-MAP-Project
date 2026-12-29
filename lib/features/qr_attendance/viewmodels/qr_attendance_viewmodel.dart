// Path: lib/features/qr_attendance/viewmodels/qr_attendance_viewmodel.dart
import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../attendance_record/models/attendance_model.dart';
import '../models/qr_scan_result.dart';
import '../services/qr_attendance_service.dart';

class QrAttendanceViewModel extends ChangeNotifier {
  final QrAttendanceService _service;
  QrAttendanceViewModel(this._service);

  String _sessionId = '';

  bool _isCameraReady = false;
  String? _cameraError;

  bool _isProcessing = false;
  bool _isConfirming = false;
  String? _errorMessage;
  QrScanResult? _scanResult;
  AttendanceRecord? _verifiedStudent;
  DateTime? _verifiedAt;

  String get sessionId => _sessionId;
  bool get isCameraReady => _isCameraReady;
  String? get cameraError => _cameraError;
  bool get isProcessing => _isProcessing;
  bool get isConfirming => _isConfirming;
  String? get errorMessage => _errorMessage;
  QrScanResult? get scanResult => _scanResult;
  AttendanceRecord? get verifiedStudent => _verifiedStudent;
  DateTime? get verifiedAt => _verifiedAt;

  void init(String sessionId) {
    _sessionId = sessionId;
    _reset();
    _isCameraReady = false;
    _cameraError = null;

    // Let the MobileScanner widget mount first, then mark camera as ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isCameraReady = true;
      notifyListeners();
    });
  }

  void _reset() {
    _isProcessing = false;
    _isConfirming = false;
    _errorMessage = null;
    _scanResult = null;
    _verifiedStudent = null;
    _verifiedAt = null;
    notifyListeners();
  }

  void resetToScan() {
    _reset();
  }

  void setCameraError(String? error) {
    _cameraError = error;
    _isCameraReady = error == null;
    notifyListeners();
  }

  void retryCamera() {
    _cameraError = null;
    _isCameraReady = false;
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isCameraReady = true;
      notifyListeners();
    });
  }

  Future<void> onQrScanned(String rawValue) async {
    if (_isProcessing || _scanResult != null || _verifiedStudent != null) return;

    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.findStudentByQr(
        sessionId: _sessionId,
        rawValue: rawValue,
      );

      if (result == null) {
        _errorMessage = 'Card not registered for this exam';
      } else if (result.isPresent) {
        _errorMessage = '${result.student.name} is already marked Present';
      } else {
        _scanResult = result;
      }
    } catch (e) {
      _errorMessage = 'Scan failed: $e';
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> confirmMarkPresent() async {
    final result = _scanResult;
    if (result == null || _isConfirming) return;

    _isConfirming = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final ts = await _service.markPresent(result);
      _verifiedAt = ts;
      _verifiedStudent = result.student;
      _scanResult = null;
    } catch (e) {
      _errorMessage = 'Failed to mark attendance: $e';
    } finally {
      _isConfirming = false;
      notifyListeners();
    }
  }

}