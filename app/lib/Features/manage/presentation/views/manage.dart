import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/manage/presentation/widgets/families_tab.dart';
import 'package:kito/Features/manage/presentation/widgets/needs_signal_banner.dart';
import 'package:kito/Features/manage/presentation/widgets/users_tab.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/i18n/strings.g.dart';

/// The teacher's Manage tab: Users and Families. Everything here talks to
/// the API straight away, so it needs signal.
class Manage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final centreId = ref.watch(activeViewControllerProvider).value?.centreId;

    return Scaffold(
      backgroundColor: white,
      appBar: const KitoAppBar(),
      body: centreId == null
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    labelColor: gatePurple,
                    unselectedLabelColor: mutedColor,
                    indicatorColor: gatePurple,
                    tabs: [
                      Tab(text: t.manage.users),
                      Tab(text: t.manage.families),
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
