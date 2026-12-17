import 'package:flutter/material.dart';
import 'package:kito/core/db/day_status.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/i18n/strings.g.dart';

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

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final labels = {
      DayStatus.isIn: t.register.here,
      DayStatus.goneHome: t.register.goneHome,
      DayStatus.notHere: t.register.notHere,
    };

    // Wrap moves chips to the next line on a narrow screen
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final MapEntry(key: status, value: label) in labels.entries)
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
            backgroundColor: mist,
            selectedColor: gatePurple,
            labelStyle: TextStyle(
              color: selected.contains(status) ? white : night,
            ),
            side: const BorderSide(color: lineColor),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
      ],
    );
  }
}
