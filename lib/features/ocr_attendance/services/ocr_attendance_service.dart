import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../attendance_record/models/attendance_model.dart';
import '../models/ocr_scan_result.dart';

class OcrAttendanceService {
  CameraController? _camera;
  bool _flashOn = false;
  double _zoom = 1.0;
  TextRecognizer? _recognizer;

  static final _matricRegex = RegExp(r'\b[A-Z]\d{2}[A-Z]{2}\d{4}\b');

  CameraController? get camera => _camera;
  bool get isCameraReady => _camera?.value.isInitialized ?? false;
  bool get isFlashOn => _flashOn;
  double get zoom => _zoom;

  Future<void> initCamera() async {
    await disposeCamera();
    final cameras = await availableCameras();
    if (cameras.isEmpty) throw Exception('No camera found on this device.');

    final back = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    final ctrl = CameraController(
      back,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await ctrl.initialize();
    _camera = ctrl;
    _zoom = 1.0;
  }

  Future<bool> toggleFlash() async {
    if (!isCameraReady) return false;
    _flashOn = !_flashOn;
    await _camera!.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
    return _flashOn;
  }

  Future<double> setZoom(double level) async {
    if (!isCameraReady) return _zoom;
    final minZ = await _camera!.getMinZoomLevel();
    final maxZ = await _camera!.getMaxZoomLevel();
    await _camera!.setZoomLevel(level.clamp(minZ, maxZ));
    _zoom = level;
    return _zoom;
  }

  Future<({String text, String imagePath})> captureAndRecognize() async {
    if (!isCameraReady) throw Exception('Camera is not ready.');
    if (_camera!.value.isTakingPicture) {
      throw Exception('Capture already in progress.');
    }

    final photo = await _camera!.takePicture();
    _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);
    final result = await _recognizer!.processImage(
      InputImage.fromFilePath(photo.path),
    );
    return (text: result.text, imagePath: photo.path);
  }

  static OcrScanResult matchRoster(
    String rawText,
    List<AttendanceRecord> roster,
  ) {
    final upper = rawText.toUpperCase();
    final matric = _matricRegex.firstMatch(upper)?.group(0);

    if (roster.isEmpty || rawText.trim().isEmpty) {
      return OcrScanResult(matricNumber: matric);
    }

    if (matric != null) {
      for (final s in roster) {
        if (s.matricNumber.trim().toUpperCase() == matric) {
          return OcrScanResult(matricNumber: matric, student: s);
        }
      }
    }

    final normFull = _normalize(upper);
    for (final s in roster) {
      final normName = _normalize(s.name);
      if (normName.isNotEmpty && normFull.contains(normName)) {
        return OcrScanResult(matricNumber: matric, student: s);
      }
    }

    final ocrTokens = normFull.split(' ').where((t) => t.length >= 2).toSet();
    AttendanceRecord? best;
    double bestScore = 0;

    for (final s in roster) {
      final tokens = _normalize(s.name)
          .split(' ')
          .where((t) => t.length >= 2)
          .toList();
      if (tokens.isEmpty) continue;
      final hits = tokens
          .where(
            (t) => ocrTokens.any(
              (o) => o == t || (t.length >= 4 && _isOneEditAway(o, t)),
            ),
          )
          .length;
      final score = hits / tokens.length;
      if (score > bestScore) {
        bestScore = score;
        best = s;
      }
    }

    return OcrScanResult(
      matricNumber: matric,
      student: best != null && bestScore >= 0.6 ? best : null,
    );
  }

  static String _normalize(String s) => s
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9\s]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static bool _isOneEditAway(String a, String b) {
    if ((a.length - b.length).abs() > 1) return false;
    int i = 0, j = 0, edits = 0;
    while (i < a.length && j < b.length) {
      if (a[i] == b[j]) {
        i++;
        j++;
      } else {
        if (++edits > 1) return false;
        if (a.length > b.length) {
          i++;
        } else if (b.length > a.length) {
          j++;
        } else {
          i++;
          j++;
        }
      }
    }
    return edits + (a.length - i) + (b.length - j) <= 1;
  }

  Future<void> disposeCamera() async {
    final ctrl = _camera;
    _camera = null;
    _flashOn = false;
    _zoom = 1.0;
    await ctrl?.dispose();
  }

  Future<void> dispose() async {
    await disposeCamera();
    await _recognizer?.close();
    _recognizer = null;
  }
}
