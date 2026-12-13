import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// Lists the other reasons a code can be refused.
class ReasonsBox extends StatelessWidget {
  const new({super.key, required this.title, required this.reasons});

  final String title;
  final List<String> reasons;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: AppColors.night);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: style.copyWith(fontWeight: FontWeight.bold)),
          for (final reason in reasons)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ExcludeSemantics(child: Text('•', style: style)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(reason, style: style)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
