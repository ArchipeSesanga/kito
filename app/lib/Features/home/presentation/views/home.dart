import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/PickupCode/providers/my_pickup_codes_provider.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/collectors/presentation/providers/collector_requests_provider.dart';
import 'package:kito/Features/collectors/presentation/widgets/requests_tab.dart';
import 'package:kito/Features/home/presentation/widgets/my_children_tab.dart';
import 'package:kito/Features/home/presentation/widgets/badge_tab_label.dart';
import 'package:kito/Features/home/presentation/widgets/to_fetch_tab.dart';
import 'package:kito/Features/home/providers/my_children_provider.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/i18n/strings.g.dart';

/// How often Home asks the API for new requests and codes.
const homeRefreshEvery = Duration(seconds: 30);

class Home extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> {
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(homeRefreshEvery, (_) => _refresh());
    // Also straight away when the person comes back to the app
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  /// Loads both lists again. The old ones stay on screen meanwhile.
  void _refresh() {
    ref.invalidate(myChildrenProvider);
    ref.invalidate(myPickupCodesProvider);
    // A crèche may have added them since
    if (isNotLinked(ref.read(meProvider).value)) ref.invalidate(meProvider);
    // Not while a request is being answered, or the answer would be lost
    final requests = ref.read(collectorRequestsProvider).value ?? const [];
    if (!requests.any((r) => r.isBusy)) {
      ref.invalidate(collectorRequestsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final requests = ref.watch(collectorRequestsProvider).value?.length ?? 0;
    final codes = ref.watch(myPickupCodesProvider).value ?? const [];
    final toFetch = codes.where((c) => c.youCollect).length;
    return Scaffold(
      backgroundColor: night,
      appBar: const KitoAppBar(),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            TabBar(
              // Scrolls, so labels aren't cut off with large text
              isScrollable: true,
              tabAlignment: TabAlignment.center,
              labelColor: white,
              unselectedLabelColor: lineColor,
              indicatorColor: sparkOrange,
              tabs: [
                BadgeTabLabel(text: t.home.toFetch, count: toFetch),
                Tab(text: t.home.myChildren),
                BadgeTabLabel(text: t.home.requests, count: requests),
              ],
            ),
            // One page for each tab, in the same order
            const Expanded(
              child: TabBarView(
                children: [ToFetchTab(), MyChildrenTab(), RequestsTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
