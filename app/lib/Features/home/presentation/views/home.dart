import 'package:flutter/material.dart';
import 'package:kito/Features/home/presentation/widgets/kids_tab.dart';
import 'package:kito/Features/home/presentation/widgets/requests_tab_label.dart';
import 'package:kito/Features/home/presentation/widgets/sample_requests_tab.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';

class Home extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.night,
      appBar: const KitoAppBar(),
      body: const DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              labelColor: AppColors.white,
              unselectedLabelColor: AppColors.line,
              indicatorColor: AppColors.sparkOrange,
              tabs: [
                Tab(text: 'Kids'),
                RequestsTabLabel(count: 2), // sample number
              ],
            ),
            // One page for each tab, in the same order
            Expanded(
              child: TabBarView(children: [KidsTab(), SampleRequestsTab()]),
            ),
          ],
        ),
      ),
    );
  }
}
