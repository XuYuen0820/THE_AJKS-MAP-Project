// Path: lib/features/qr_attendance/widgets/qr_scanner_mobile.dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'qr_scanner_widget.dart';

QrScannerWidget createQrScanner({
  Key? key,
  required void Function(String rawValue) onScan,
  VoidCallback? onError,
}) {
  return _MobileQrScanner(key: key, onScan: onScan, onError: onError);
}

class _MobileQrScanner extends QrScannerWidget {
  const _MobileQrScanner({
    super.key,
    required super.onScan,
    super.onError,
  });

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      onDetect: (capture) {
        final raw = capture.barcodes.first.rawValue;
        if (raw != null && raw.isNotEmpty) {
          onScan(raw);
        }
      },
      errorBuilder: (context, error, child) {
        onError?.call();
        return const Center(child: Text('Camera error'));
      },
    );
  }
}