import 'package:flutter/material.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// The child's name above their QR code.
class PickupQr extends StatelessWidget {
  const new({super.key, required this.childName, required this.qrData});

  final String childName;
  final String qrData;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      children: [
        Text(
          childName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: night,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        QrImageView(
          data: qrData,
          size: 240,
          semanticsLabel: t.pickupCode.qrLabel(name: childName),
        ),
      ],
    );
  }
}
