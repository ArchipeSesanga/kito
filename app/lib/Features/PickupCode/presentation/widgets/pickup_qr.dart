import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// The child's name above their QR code.
class PickupQr extends StatelessWidget {
  const new({super.key, required this.childName, required this.qrData});

  final String childName;
  final String qrData;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          childName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.night,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        QrImageView(
          data: qrData,
          size: 240,
          semanticsLabel: 'Pickup QR code for $childName',
        ),
      ],
    );
  }
}
