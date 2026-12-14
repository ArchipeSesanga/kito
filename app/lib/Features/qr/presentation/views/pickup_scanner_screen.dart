import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/pickup/presentation/pickup_result_screen.dart';
import 'package:kito/Features/qr/presentation/widgets/manual_code_dialog.dart';
import 'package:kito/Features/qr/presentation/widgets/scan_frame.dart';
import 'package:kito/Features/register/presentation/widgets/sync_badge.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// The teacher scans a collector's pickup code here.
class PickupScannerScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<PickupScannerScreen> createState() =>
      _PickupScannerScreenState();
}

class _PickupScannerScreenState extends ConsumerState<PickupScannerScreen> {
  /// True while a dialog or result is open, so one code is handled once.
  bool _busy = false;

  void _onDetect(BarcodeCapture capture) {
    if (_busy || capture.barcodes.firstOrNull?.rawValue == null) return;
    _showResult(context);
  }

  Future<void> _enterCode() async {
    if (_busy) return;
    _busy = true;
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const ManualCodeDialog(),
    );
    _busy = false;
    if (code != null && mounted) await _showResult(context);
  }

  Future<void> _showResult(
    BuildContext context, [
    PickupResultKind kind = PickupResultKind.valid,
  ]) async {
    _busy = true;
    // TODO(checker): check the scanned or typed code offline and show the real
    // result. For now every code gets the sample "valid" screen.
    // The root navigator covers the app's bottom bar, so only the result
    // screen's own bar shows.
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(builder: (_) => PickupResultScreen(kind: kind)),
    );
    _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    // Hidden tabs stay alive, so only run the camera while this one is shown
    final isVisible = TickerMode.valuesOf(context).enabled;
    final centreId = ref.watch(activeViewControllerProvider).value?.centreId;

    return Scaffold(
      backgroundColor: AppColors.night,
      appBar: const KitoAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: const Text(
                'Scan pickup code',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(child: SyncBadge(centreId: centreId)),
            const SizedBox(height: 12),
            const Text(
              'Point the camera at the QR code the collector shows you.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.line),
            ),
            const SizedBox(height: 16),
            Center(
              child: ScanFrame(
                child: isVisible
                    ? MobileScanner(
                        onDetect: _onDetect,
                        errorBuilder: (context, error) =>
                            _CameraProblem(error: error),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _enterCode,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.white),
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Enter code manually'),
            ),
            // DEV ONLY: delete once scanning checks real codes
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (final (label, kind) in [
                  ('Preview valid', PickupResultKind.valid),
                  ('Preview refused', PickupResultKind.refused),
                ])
                  TextButton(
                    onPressed: () => _showResult(context, kind),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.white,
                    ),
                    child: Text(label),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown in the camera area when the camera cannot start.
class _CameraProblem extends StatelessWidget {
  const new({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;

    return Center(
      // Scrolls when large text doesn't fit the square
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Text(
          denied
              ? 'Kito is not allowed to use the camera. Allow it in your '
                    "phone's settings, or enter the code manually."
              : 'The camera could not start. Enter the code manually.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.white),
        ),
      ),
    );
  }
}
