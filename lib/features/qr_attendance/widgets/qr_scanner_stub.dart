import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'qr_scanner_widget.dart';

QrScannerWidget createQrScanner({
  Key? key,
  required void Function(String rawValue, Uint8List? snapshotBytes) onScan,
  VoidCallback? onError,
}) {
  throw UnsupportedError('Cannot create QR scanner on this platform.');
}