import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/register/presentation/widgets/status_filters.dart';
import 'package:kito/Features/register/presentation/widgets/pickup_alerts_banner.dart';
import 'package:kito/Features/register/presentation/widgets/register_row.dart';
import 'package:kito/Features/register/presentation/widgets/sync_badge.dart';
import 'package:kito/Features/register/providers/register_controller.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/Features/register/providers/sync_controller.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/i18n/strings.g.dart';

//TODO: later it must become Attendance 
/// The teacher's home: who is here today.
class Register extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<Register> createState() => _RegisterState();
}

class _RegisterState extends ConsumerState<Register> {
  late final AppLifecycleListener _lifecycle;

  /// The centre synced for this visit. Null while the screen is hidden.
  String? _openedFor;

  /// The chips that are switched on. None means show everyone.
  final _filters = <String>{};

  String? get _centreId =>
      ref.read(activeViewControllerProvider).value?.centreId;

  @override
  void initState() {
    super.initState();
    // Sync again when the app comes back to the front
    _lifecycle = AppLifecycleListener(
      onResume: () {
        final centreId = _centreId;
        if (centreId == null) return;
        // It may be a new day since the list was last read
        ref.invalidate(todayChildrenProvider(centreId));
        _sync(centreId);
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _sync(String centreId) =>
      ref.read(syncControllerProvider.notifier).sync(centreId);

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final centreId = ref.watch(activeViewControllerProvider).value?.centreId;

    // "Screen open": the tab is showing and we know which centre
    final open = TickerMode.valuesOf(context).enabled ? centreId : null;
    if (open != _openedFor) {
      _openedFor = open;
      // After this build: providers must not change while it runs
      if (open != null) {
        Future.microtask(() {
          if (mounted) _sync(open);
        });
      }
    }

    final children = centreId == null
        ? const <CachedChild>[]
        : ref.watch(todayChildrenProvider(centreId)).value ??
              const <CachedChild>[];
    final shown = _filters.isEmpty
        ? children
        : [
            for (final c in children)
              if (_filters.contains(c.todayStatus)) c,
          ];

    // The API doesn't say which class is the teacher's, so name it only
    // when the whole list is one class
    final classNames = {for (final c in children) c.className};
    final className = classNames.length == 1 ? classNames.first : t.register.allClasses;

    return Scaffold(
      backgroundColor: white,
      appBar: const KitoAppBar(),
      body: RefreshIndicator(
        color: gatePurple,
        backgroundColor: white,
        onRefresh: () async {
          if (centreId != null) await _sync(centreId);
        },
        child: ListView(
          // So pull to refresh works even when the list is short
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    t.register.title,
                    style: const TextStyle(
                      color: night,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // const Tooltip(
                //   message: 'Coming soon',
                //   child: OutlinedButton(
                //     onPressed: null, // not built yet
                //     child: Text('Scan enrolment form'),
                //   ),
                // ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Text(
                  '$className · ${saDate(ref.watch(clockProvider)())}',
                  style: const TextStyle(color: mutedColor),
                ),
                SyncBadge(centreId: centreId),
              ],
            ),
            const SizedBox(height: 16),
            PickupAlertsBanner(children: children),

            //Filter chips
            StatusFilters(
              children: children,
              selected: _filters,
              onChanged: (status, on) => setState(
                () => on ? _filters.add(status) : _filters.remove(status),
              ),
            ),
            const SizedBox(height: 16),

            //Body
            if (children.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  t.register.noneSynced,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: mutedColor),
                ),
              )
            else if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  t.register.noMatch,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: mutedColor),
                ),
              )
            else
              for (final (index, child) in shown.indexed) ...[
                // A heading above each class, when there is more than one
                if (classNames.length > 1 &&
                    (index == 0 ||
                        shown[index - 1].className != child.className))
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: Semantics(
                      header: true,
                      child: Text(
                        child.className,
                        style: const TextStyle(
                          color: gatePurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                RegisterRow(
                  key: ValueKey(child.id),
                  child: child,
                  onCheckIn: () => ref
                      .read(registerControllerProvider.notifier)
                      .checkIn(child.id),
                  onCheckOut: () => ref
                      .read(registerControllerProvider.notifier)
                      .checkOut(child.id),
                ),
              ],
          ],
        ),
      ),
    );
  }
}
