import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'qr_scanner_widget.dart';

QrScannerWidget createQrScanner({
  Key? key,
  required void Function(String rawValue, Uint8List? snapshotBytes) onScan,
  VoidCallback? onError,
}) {
  return _MobileQrScanner(
    key: key,
    onScan: onScan,
    onError: onError,
  );
}

class _MobileQrScanner extends QrScannerWidget {
  const _MobileQrScanner({
    super.key,
    required super.onScan,
    super.onError,
  });

  @override
  Widget build(BuildContext context) {
    return _MobileQrScannerBody(
      onScan: onScan,
      onError: onError,
    );
  }
}

class _MobileQrScannerBody extends StatefulWidget {
  final void Function(String rawValue, Uint8List? snapshotBytes) onScan;
  final VoidCallback? onError;

  const _MobileQrScannerBody({
    required this.onScan,
    this.onError,
  });

  @override
  State<_MobileQrScannerBody> createState() => _MobileQrScannerBodyState();
}

class _MobileQrScannerBodyState extends State<_MobileQrScannerBody> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.unrestricted,
    facing: CameraFacing.back,
    formats: const [BarcodeFormat.qrCode],
    returnImage: true,
  );

  bool _isFrozen = false;
  Uint8List? _frozenImage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleDetect(BarcodeCapture capture) {
    if (_isFrozen) return;

    for (final barcode in capture.barcodes) {
      final rawValue = barcode.rawValue?.trim();
      if (rawValue != null && rawValue.isNotEmpty) {
        setState(() {
          _isFrozen = true;
          _frozenImage = capture.image;
        });

        _controller.stop();
        widget.onScan(rawValue, capture.image);
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isFrozen && _frozenImage != null) {
      return Image.memory(
        _frozenImage!,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      );
    }

    return MobileScanner(
      controller: _controller,
      onDetect: _handleDetect,
      errorBuilder: (context, error) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.onError?.call();
        });
        return const Center(
          child: Icon(Icons.error_outline, color: Colors.white54, size: 48),
        );
      },
    );
  }
}