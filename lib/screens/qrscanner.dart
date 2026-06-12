import 'package:flutter/material.dart';
import 'package:mine_tags/service/log_file_manager.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScannerScreen extends StatelessWidget {
  final Function(String) onScan;

  const QrScannerScreen({
    super.key,
    required this.onScan,
  });

  @override
  Widget build(BuildContext context) {
    bool isScanned = false;
    return Scaffold(
      body: MobileScanner(
        onDetect: (capture) {
          if (isScanned) return;
          isScanned = true;
          LogFileManager.writeLog("qrcalled");

          // Hardcoded QR value
          String scannedValue = "QR123456789";

          onScan(scannedValue);

          Navigator.pop(context);
        },
      ),
    );
  }
}