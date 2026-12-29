import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_webrtc_zxing/flutter_webrtc_zxing.dart';

import 'qr_scanner_widget.dart';

QrScannerWidget createQrScanner({
  Key? key,
  required void Function(String rawValue, Uint8List? image) onScan,
  VoidCallback? onError,
}) {
  return _WebQrScanner(key: key, onScan: onScan, onError: onError);
}

class _WebQrScanner extends QrScannerWidget {
  const _WebQrScanner({
    super.key,
    required super.onScan,
    super.onError,
  });

  @override
  Widget build(BuildContext context) {
    return ReaderWidget(
    onScan: (Code code) {
      final raw = code.text?.trim() ?? '';
      if (raw.isNotEmpty) {
        onScan(raw, null);
        }
      },
      useFrontCamera: true,
      scanDelay: const Duration(milliseconds: 300),
      cropPercent: 1.0,
      tryHarder: true,
    );
  }
}