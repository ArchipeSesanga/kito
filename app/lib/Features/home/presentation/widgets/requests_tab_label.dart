import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// The "Requests" tab title with its badge.
class RequestsTabLabel extends StatelessWidget {
  const new({super.key, required this.count});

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
