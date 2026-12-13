import 'package:flutter/material.dart';
import 'package:kito/Features/pickup/presentation/widgets/collector_card.dart';
import 'package:kito/Features/pickup/presentation/widgets/detail_row.dart';
import 'package:kito/Features/pickup/presentation/widgets/reasons_box.dart';
import 'package:kito/Features/pickup/presentation/widgets/result_header.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';

enum PickupResultKind { valid, refused }

/// What the practitioner sees after scanning a pickup code.
/// All data is a hardcoded sample for now.
class PickupResultScreen extends StatelessWidget {
  const new({super.key, required this.kind});

  final PickupResultKind kind;

  @override
  Widget build(BuildContext context) {
    final isValid = kind == PickupResultKind.valid;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        // Fills the screen so the buttons sit at the bottom, and scrolls
        // when the content is taller than the screen
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...isValid ? _validContent() : _refusedContent(),
                      const Spacer(),
                      const SizedBox(height: 24),
                      KitoButton(
                        label: isValid ? 'Confirm release' : 'Call parent',
                        onPressed: () => _showSampleOnly(context),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.night,
                          side: const BorderSide(color: AppColors.night),
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: Text(isValid ? 'Cancel' : 'Scan again'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.line,
        selectedIndex: 1,
        onDestinationSelected: (_) => _showSampleOnly(context),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.how_to_reg_outlined),
            label: 'Register',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  List<Widget> _validContent() => const [
    ResultHeader(
      badge: CircleAvatar(
        radius: 36,
        backgroundColor: AppColors.success,
        child: Icon(
          Icons.check,
          size: 40,
          color: AppColors.white,
          semanticLabel: 'Valid',
        ),
      ),
      title: 'Code is valid',
      message: 'You may release this child',
      messageStyle: TextStyle(fontSize: 14, color: AppColors.muted),
    ),
    SizedBox(height: 24),
    CollectorCard(name: 'Myrsa Sesanga', role: 'Delegate · approved by parent'),
    SizedBox(height: 16),
    DetailRow(label: 'Child', value: 'Archipe Sesanga'),
    DetailRow(label: 'Parent', value: 'Philibert Sesanga'),
    DetailRow(label: 'Valid', value: 'Today until 18:00'),
    DetailRow(label: 'Checked', value: 'On this phone, offline'),
  ];

  List<Widget> _refusedContent() => [
    ResultHeader(
      badge: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.danger, width: 4),
        ),
        child: const Icon(
          Icons.close,
          size: 40,
          color: AppColors.danger,
          semanticLabel: 'Refused',
        ),
      ),
      title: 'Do not release',
      message: 'This code was already used today at 15:32 on this phone.',
      messageStyle: const TextStyle(fontSize: 15, color: AppColors.night),
    ),
    const SizedBox(height: 24),
    const ReasonsBox(
      title: 'The same screen shows when a code is:',
      reasons: [
        'already used',
        'expired, or not for today',
        'cancelled by the parent (known at last sync)',
        'for a child at another centre',
        'checked on a phone not synced for over 2 hours',
      ],
    ),
  ];

  void _showSampleOnly(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Sample only')));
  }
}
