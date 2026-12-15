import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/Features/pickup/presentation/widgets/collector_card.dart';
import 'package:kito/Features/pickup/presentation/widgets/detail_row.dart';
import 'package:kito/Features/pickup/presentation/widgets/result_header.dart';
import 'package:kito/Features/pickup/providers/release_controller.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/router/app_shell.dart';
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

  static final _scanTab = teacherPaths.indexOf('/scan');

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

  /// Closes this screen, which covers the whole app, then shows the tab.
  void _openTab(int index) {
    if (_isSaving) return; // let the release finish first
    final router = GoRouter.of(context); // before this screen is gone
    Navigator.of(context).pop();
    // Scan is already underneath
    if (index != _scanTab) router.go(teacherPaths[index]);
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
                        Refused() => _refusedContent(result),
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
        selectedIndex: _scanTab,
        onDestinationSelected: _openTab,
        destinations: teacherDestinations,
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

  List<Widget> _refusedContent(Refused refused) => [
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
      message: _explain(refused),
      messageStyle: const TextStyle(fontSize: 15, color: AppColors.night),
    ),
  ];

  /// "14:00", or "Wed 16 Dec at 14:00" when it is not today.
  String _startTime(DateTime from) {
    final now = ref.read(clockProvider)();
    return sameSaDay(from, now)
        ? saClock(from)
        : '${saDate(from)} at ${saClock(from)}';
  }

  String _explain(Refused refused) => switch (refused.reason) {
    RefusedReason.notSynced =>
      'This phone has not synced recently enough. Sync on the Register tab, '
          'or phone the parent.',
    RefusedReason.invalidCode => 'This is not a genuine Kito pickup code.',
    RefusedReason.expired => 'This code has expired.',
    RefusedReason.notYetValid => switch (refused.validFrom) {
      final from? => 'This code is only valid from ${_startTime(from)}.',
      null => 'This code is not valid yet.',
    },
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
}
