import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/manage/presentation/widgets/families_tab.dart';
import 'package:kito/Features/manage/presentation/widgets/needs_signal_banner.dart';
import 'package:kito/Features/manage/presentation/widgets/users_tab.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';

/// The teacher's Manage tab: Users and Families. Everything here talks to
/// the API straight away, so it needs signal.
class Manage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final centreId = ref.watch(activeViewControllerProvider).value?.centreId;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const KitoAppBar(),
      body: centreId == null
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  const TabBar(
                    labelColor: AppColors.gatePurple,
                    unselectedLabelColor: AppColors.muted,
                    indicatorColor: AppColors.gatePurple,
                    tabs: [
                      Tab(text: 'Users'),
                      Tab(text: 'Families'),
                    ],
                  ),
                  NeedsSignalBanner(
                    onRetry: () => refreshManage(ref, centreId),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        UsersTab(centreId: centreId),
                        FamiliesTab(centreId: centreId),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
