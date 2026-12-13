import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';

class QrCode extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.night,
      appBar: KitoAppBar(),
      body: Center(
        child: Text('QR code', style: TextStyle(color: AppColors.white)),
      ),
    );
  }
}
