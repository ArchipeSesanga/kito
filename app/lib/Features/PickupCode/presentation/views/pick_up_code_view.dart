import 'package:flutter/material.dart';
import 'package:kito/Features/PickupCode/presentation/widgets/backup_code.dart';
import 'package:kito/Features/PickupCode/presentation/widgets/pickup_qr.dart';
import 'package:kito/Features/PickupCode/presentation/widgets/valid_until.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/i18n/strings.g.dart';

/// The pickup code a collector shows at the crèche.
class PickUpCodeView extends StatelessWidget {
  const new({
    super.key,
    required this.childName,
    required this.qrData,
    required this.backupCode,
    required this.validUntil,
    this.title,
  });

  /// Null shows "Pickup code" in the app's language.
  final String? title;
  final String childName;

  /// The signed text that goes inside the QR code.
  final String qrData;

  /// Typed in by hand if the QR code can't be scanned.
  final String backupCode;

  /// Shown as it is, for example "18:00".
  final String validUntil;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      backgroundColor: night,
      appBar: const KitoAppBar(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                title ?? t.pickupCode.title,
                style: const TextStyle(
                  color: white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    PickupQr(childName: childName, qrData: qrData),
                    const SizedBox(height: 16),
                    BackupCode(code: backupCode),
                    const Divider(color: lineColor, height: 32),
                    ValidUntil(time: validUntil),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
