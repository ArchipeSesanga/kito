import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// A tab title with a number badge for what is waiting there.
class BadgeTabLabel extends StatelessWidget {
  const new({super.key, required this.text, required this.count});

  final String text;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Badge.count(
        count: count,
        isLabelVisible: count > 0, // hidden when there's nothing waiting
        backgroundColor: AppColors.sparkOrange,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(text),
        ),
      ),
    );
  }
}
