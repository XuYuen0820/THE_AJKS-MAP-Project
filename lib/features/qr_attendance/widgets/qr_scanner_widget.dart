// Path: lib/features/qr_attendance/widgets/qr_scanner_widget.dart
import 'package:flutter/material.dart';

import 'qr_scanner_stub.dart'
    if (dart.library.io) 'qr_scanner_mobile.dart'
    if (dart.library.html) 'qr_scanner_web.dart';

abstract class QrScannerWidget extends StatelessWidget {
  final void Function(String rawValue) onScan;
  final VoidCallback? onError;

  const QrScannerWidget({
    super.key,
    required this.onScan,
    this.onError,
  });

  static QrScannerWidget create({
    Key? key,
    required void Function(String rawValue) onScan,
    VoidCallback? onError,
  }) {
    return createQrScanner(
      key: key,
      onScan: onScan,
      onError: onError,
    );
  }
}