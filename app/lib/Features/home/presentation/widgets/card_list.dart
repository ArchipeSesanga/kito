import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// The body of a Home tab: its cards, or why there are none.
class CardList extends StatelessWidget {
  const new({super.key, required this.cards, required this.emptyText});

  final AsyncValue<List<Widget>> cards;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final list = cards.value;
    if (list != null && list.isNotEmpty) return ListView(children: list);
    if (list == null && !cards.hasError) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Text(
        list == null ? t.home.couldNotLoad : emptyText,
        style: const TextStyle(color: white),
      ),
    );
  }
}
