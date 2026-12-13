// DEV ONLY: a temporary way to look at the scan result screens.
// Delete this file once they are reachable from the real app.
//
// Run with: flutter run -t lib/dev/preview_screen.dart
import 'package:flutter/material.dart';
import 'package:kito/Features/pickup/presentation/pickup_result_screen.dart';
import 'package:kito/core/widgets/kito_button.dart';

void main() => runApp(const MaterialApp(home: PreviewScreen()));

class PreviewScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DEV ONLY preview')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            KitoButton(
              label: 'Valid result',
              onPressed: () => _open(context, PickupResultKind.valid),
            ),
            const SizedBox(height: 12),
            KitoButton(
              label: 'Refused result',
              onPressed: () => _open(context, PickupResultKind.refused),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, PickupResultKind kind) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => PickupResultScreen(kind: kind)),
    );
  }
}
