import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/Features/pickup/presentation/widgets/collector_card.dart';
import 'package:kito/Features/pickup/presentation/widgets/detail_row.dart';
import 'package:kito/Features/pickup/presentation/widgets/result_header.dart';
import 'package:kito/Features/pickup/providers/release_controller.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/sa_time.dart';
import 'package:kito/core/widgets/kito_button.dart';

/// Shown when the child is not in this phone's register yet.
const outOfDateWarning = 'Synced children list is out of date: please sync';

/// What the teacher sees after a pickup code has been checked.
class PickupResultScreen extends ConsumerStatefulWidget {
  const new({super.key, required this.result});

  final PickupCheckResult result;

  @override
  ConsumerState<PickupResultScreen> createState() => _PickupResultScreenState();
}

class _PickupResultScreenState extends ConsumerState<PickupResultScreen> {
  bool _idChecked = false;
  bool _isSaving = false;

  /// Saves the release, then goes back to the scanner.
  Future<void> _release(PickupDetails details) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    void show(String message) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

    setState(() => _isSaving = true); // stops a second tap
    try {
      final saved = await ref
          .read(releaseControllerProvider)
          .confirm(
            codeId: details.codeId,
            childId: details.childId,
            idChecked: _idChecked,
          );
      if (!mounted) return;
      show(switch ((saved, details.childOnThisPhone)) {
        (false, _) => 'This code has already been used on this phone.',
        (true, true) => 'Released to ${details.collectorName}',
        (true, false) =>
          'Released to ${details.collectorName}. '
              '$outOfDateWarning',
      });
      navigator.pop(); // back to the scanner
    } catch (error) {
      debugPrint('Release failed: ${error.runtimeType}'); // no details
      if (!mounted) return;
      show('The release was not saved. Try again.');
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final isValid = result is Valid;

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
                      ...switch (result) {
                        Valid(:final details) => _validContent(details),
                        Refused(:final reason) => _refusedContent(reason),
                      },
                      const Spacer(),
                      const SizedBox(height: 24),
                      if (result case Valid(:final details)) ...[
                        CheckboxListTile(
                          value: _idChecked,
                          onChanged: (on) =>
                              setState(() => _idChecked = on ?? false),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                          activeColor: AppColors.gatePurple,
                          title: const Text('I have checked their ID'),
                        ),
                        const SizedBox(height: 8),
                        KitoButton(
                          label: 'Confirm release',
                          isLoading: _isSaving,
                          // Off until the ID has been checked
                          onPressed: _idChecked
                              ? () => _release(details)
                              : null,
                        ),
                      ],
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
        onDestinationSelected: (_) => _notBuiltYet(context, 'Not built yet'),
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
            icon: Icon(Icons.manage_accounts_outlined),
            label: 'Manage',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  List<Widget> _validContent(PickupDetails details) => [
    const ResultHeader(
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
      message: 'Check their ID matches this name before releasing',
      messageStyle: TextStyle(fontSize: 14, color: AppColors.muted),
    ),
    const SizedBox(height: 24),
    CollectorCard(
      name: details.collectorName,
      role: 'Named on the pickup code',
    ),
    const SizedBox(height: 16),
    DetailRow(label: 'Child', value: details.childName),
    if (!details.childOnThisPhone)
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          outOfDateWarning,
          style: TextStyle(
            color: AppColors.danger,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    DetailRow(
      label: 'Valid',
      value: 'Today until ${saClock(details.validUntil)}',
    ),
    const DetailRow(label: 'Checked', value: 'On this phone, offline'),
  ];

  List<Widget> _refusedContent(RefusedReason reason) => [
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
      message: _explain(reason),
      messageStyle: const TextStyle(fontSize: 15, color: AppColors.night),
    ),
  ];

  String _explain(RefusedReason reason) => switch (reason) {
    RefusedReason.notSynced =>
      'This phone has not synced recently enough. Sync on the Register tab, '
          'or phone the parent.',
    RefusedReason.invalidCode => 'This is not a genuine Kito pickup code.',
    RefusedReason.expired => 'This code has expired.',
    RefusedReason.notYetValid => 'This code is not valid yet.',
    RefusedReason.wrongCentre => 'This code is for a different centre.',
    RefusedReason.cancelled => 'The parent cancelled this code.',
    RefusedReason.alreadyUsed =>
      'This code has already been used on this phone.',
    RefusedReason.typedCode =>
      'Typed codes cannot be checked yet. Scan the QR code, or phone the '
          'parent.',
    RefusedReason.cannotCheck =>
      'This phone cannot check codes. Phone the parent.',
  };

  void _notBuiltYet(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
