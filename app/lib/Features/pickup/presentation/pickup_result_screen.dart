import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/Features/pickup/presentation/widgets/collector_card.dart';
import 'package:kito/Features/pickup/presentation/widgets/detail_row.dart';
import 'package:kito/Features/pickup/presentation/widgets/result_header.dart';
import 'package:kito/Features/pickup/providers/release_controller.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/router/app_shell.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/core/widgets/kito_button.dart';
import 'package:kito/i18n/strings.g.dart';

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
        (false, _) => t.pickup.reasons.alreadyUsed,
        (true, true) => t.pickup.released(name: details.collectorName),
        (true, false) =>
          '${t.pickup.released(name: details.collectorName)}. '
              '${t.pickup.outOfDate}',
      });
      navigator.pop(); // back to the scanner
    } catch (error) {
      debugPrint('Release failed: ${error.runtimeType}'); // no details
      if (!mounted) return;
      show(t.pickup.notSaved);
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
    final t = context.t;
    final result = widget.result;
    final isValid = result is Valid;

    return Scaffold(
      backgroundColor: white,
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
                          activeColor: gatePurple,
                          title: Text(t.pickup.idChecked),
                        ),
                        const SizedBox(height: 8),
                        KitoButton(
                          label: t.pickup.confirmRelease,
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
                          foregroundColor: night,
                          side: const BorderSide(color: night),
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: Text(
                          isValid ? t.common.cancel : t.pickup.scanAgain,
                        ),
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
        backgroundColor: white,
        indicatorColor: lineColor,
        selectedIndex: _scanTab,
        onDestinationSelected: _openTab,
        destinations: teacherDestinations(t),
      ),
    );
  }

  List<Widget> _validContent(PickupDetails details) => [
    ResultHeader(
      badge: CircleAvatar(
        radius: 36,
        backgroundColor: successColor,
        child: Icon(
          Icons.check,
          size: 40,
          color: white,
          semanticLabel: t.pickup.valid,
        ),
      ),
      title: t.pickup.validTitle,
      message: t.pickup.checkId,
      messageStyle: const TextStyle(fontSize: 14, color: mutedColor),
    ),
    const SizedBox(height: 24),
    CollectorCard(name: details.collectorName, role: t.pickup.namedOnCode),
    const SizedBox(height: 16),
    DetailRow(
      label: t.pickup.child,
      value: details.childName ?? t.pickup.childNotOnPhone,
    ),
    if (!details.childOnThisPhone)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          t.pickup.outOfDate,
          style: const TextStyle(
            color: dangerColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    DetailRow(
      label: t.pickup.valid,
      value: t.pickup.todayUntil(time: saClock(details.validUntil)),
    ),
    DetailRow(label: t.pickup.checked, value: t.pickup.onThisPhone),
  ];

  List<Widget> _refusedContent(Refused refused) => [
    ResultHeader(
      badge: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: dangerColor, width: 4),
        ),
        child: Icon(
          Icons.close,
          size: 40,
          color: dangerColor,
          semanticLabel: t.pickup.refused,
        ),
      ),
      title: t.pickup.doNotRelease,
      message: _explain(refused),
      messageStyle: const TextStyle(fontSize: 15, color: night),
    ),
  ];

  /// "14:00", or "Wed 16 Dec at 14:00" when it is not today.
  String _startTime(DateTime from) {
    final now = ref.read(clockProvider)();
    return sameSaDay(from, now)
        ? saClock(from)
        : t.pickup.dateAtTime(date: saDate(from), time: saClock(from));
  }

  String _explain(Refused refused) => switch (refused.reason) {
    RefusedReason.notSynced => t.pickup.reasons.notSynced,
    RefusedReason.invalidCode => t.pickup.reasons.invalidCode,
    RefusedReason.expired => t.pickup.reasons.expired,
    RefusedReason.notYetValid => switch (refused.validFrom) {
      final from? => t.pickup.reasons.validFrom(start: _startTime(from)),
      null => t.pickup.reasons.notYetValid,
    },
    RefusedReason.wrongCentre => t.pickup.reasons.wrongCentre,
    RefusedReason.cancelled => t.pickup.reasons.cancelled,
    RefusedReason.alreadyUsed => t.pickup.reasons.alreadyUsed,
    RefusedReason.typedCode => t.pickup.reasons.typedCode,
    RefusedReason.cannotCheck => t.pickup.reasons.cannotCheck,
  };
}
