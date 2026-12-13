import 'package:flutter/material.dart';
import 'package:kito/Features/collectors/presentation/widgets/requests_tab.dart';
import 'package:kito/Features/home/widgets/child_card.dart';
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
                _RequestsTab(count: 3), // sample number
              ],
            ),
            // One page for each tab, in the same order
            Expanded(child: TabBarView(children: [_KidsTab(), RequestsTab()])),
          ],
        ),
      ),
    );
  }
}

class _KidsTab extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [
        // Sample data until the children come from the API
        ChildCard(
          name: 'Full Name',
          crecheName: 'Creche Name',
          checkedIn: '07:45',
        ),
      ],
    );
  }
}

class _RequestsTab extends StatelessWidget {
  const new({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Badge.count(
        count: count,
        isLabelVisible: count > 0, // hidden when there's nothing new
        backgroundColor: AppColors.sparkOrange,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Text('Requests'),
        ),
      ),
    );
  }
}
