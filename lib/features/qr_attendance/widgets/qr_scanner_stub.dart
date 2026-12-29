// Path: lib/features/qr_attendance/widgets/qr_scanner_stub.dart
import 'package:flutter/material.dart';

import 'qr_scanner_widget.dart';

QrScannerWidget createQrScanner({
  Key? key,
  required void Function(String rawValue) onScan,
  VoidCallback? onError,
}) {
  return _StubQrScanner(key: key, onScan: onScan, onError: onError);
}

class _StubQrScanner extends QrScannerWidget {
  const _StubQrScanner({
    super.key,
    required super.onScan,
    super.onError,
  });

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Scanner not supported'));
  }
}