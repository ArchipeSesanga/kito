import 'package:flutter/material.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/db/app_database.dart';

/// One chip for each status, with how many children have it. Switch chips on
/// to show only those children.
class StatusFilters extends StatelessWidget {
  const new({
    super.key,
    required this.children,
    required this.selected,
    required this.onChanged,
  });

  final List<CachedChild> children;
  final Set<String> selected;
  final void Function(String status, bool on) onChanged;

  static const _labels = {
    DayStatus.isIn: 'In',
    DayStatus.goneHome: 'Gone home',
    DayStatus.notHere: 'Not here yet',
  };

  @override
  Widget build(BuildContext context) {
    // Wrap moves chips to the next line on a narrow screen
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final MapEntry(key: status, value: label) in _labels.entries)
          FilterChip(
            label: Text(
              '$label (${children.where((c) => c.todayStatus == status).length})',
            ),
            selected: selected.contains(status),
            onSelected: (on) => onChanged(status, on),
            // Only the colour changes. A check mark would widen the chip and
            // push the others along
            showCheckmark: false,
            pressElevation: 0,
            backgroundColor: AppColors.mist,
            selectedColor: AppColors.gatePurple,
            labelStyle: TextStyle(
              color: selected.contains(status)
                  ? AppColors.white
                  : AppColors.night,
            ),
            side: const BorderSide(color: AppColors.line),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
      ],
    );
  }
}
