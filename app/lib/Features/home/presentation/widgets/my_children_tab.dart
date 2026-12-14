import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/home/presentation/widgets/card_list.dart';
import 'package:kito/Features/home/presentation/widgets/child_card.dart';

/// The "My children" tab on Home.
class MyChildrenTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CardList(
      emptyText: 'No children yet',
      cards: ref.watch(meProvider).whenData((me) {
        final creches = {
          for (final m in me?.memberships ?? const []) m.centreId: m.centreName,
        };
        return [
          for (final child in me?.children ?? const [])
            ChildCard(
              name: child.firstName,
              crecheName: creches[child.centreId] ?? '',
              onTap: () => context.push('/home/pickupCode/${child.id}'),
            ),
        ];
      }),
    );
  }
}
