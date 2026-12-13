import 'package:flutter/material.dart';
import 'package:kito/Features/pickup/presentation/pickup_result_screen.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrCode extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    // Hidden tabs stay alive, so only run the camera while this one is shown
    final isVisible = TickerMode.valuesOf(context).enabled;

    return Scaffold(
      backgroundColor: AppColors.night,
      appBar: const KitoAppBar(),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Scan pickup code',
              style: TextStyle(color: AppColors.white),
            ),
          ),
          Expanded(
            child: isVisible ? const MobileScanner() : const SizedBox.shrink(),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton(
              // Manual entry is not built yet
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.white),
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Enter code manually'),
            ),
          ),
          // DEV ONLY: delete once scanning calls the API
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => _preview(context, PickupResultKind.valid),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.white,
                    ),
                    child: const Text('Preview valid'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () =>
                        _preview(context, PickupResultKind.refused),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.white,
                    ),
                    child: const Text('Preview refused'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // DEV ONLY. The root navigator covers the app's bottom bar, so only the
  // result screen's own bar shows
  void _preview(BuildContext context, PickupResultKind kind) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(builder: (_) => PickupResultScreen(kind: kind)),
    );
  }
}
