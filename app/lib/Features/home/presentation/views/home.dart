import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/collectors/presentation/providers/collector_requests_provider.dart';
import 'package:kito/Features/collectors/presentation/widgets/requests_tab.dart';
import 'package:kito/Features/home/presentation/widgets/my_children_tab.dart';
import 'package:kito/Features/home/presentation/widgets/requests_tab_label.dart';
import 'package:kito/Features/home/presentation/widgets/to_fetch_tab.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';

class Home extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(collectorRequestsProvider).value?.length ?? 0;
    return Scaffold(
      backgroundColor: AppColors.night,
      appBar: const KitoAppBar(),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            TabBar(
              // Scrolls, so labels aren't cut off with large text
              isScrollable: true,
              tabAlignment: TabAlignment.center,
              labelColor: AppColors.white,
              unselectedLabelColor: AppColors.line,
              indicatorColor: AppColors.sparkOrange,
              tabs: [
                const Tab(text: 'To fetch'),
                const Tab(text: 'My children'),
                RequestsTabLabel(count: requests),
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
