import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/home/presentation/widgets/card_list.dart';
import 'package:kito/Features/home/presentation/widgets/child_card.dart';
import 'package:kito/Features/home/presentation/widgets/not_linked.dart';
import 'package:kito/Features/home/providers/my_children_provider.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/i18n/strings.g.dart';

/// The "My children" tab on Home.
class MyChildrenTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final me = ref.watch(meProvider).value;
    if (isNotLinked(me)) return const NotLinked();

    final creches = {
      for (final m in me?.memberships ?? const []) m.centreId: m.centreName,
    };
    // Null stays null, which the card shows as --:--
    String? clock(DateTime? at) => at == null ? null : saClock(at);

    return CardList(
      emptyText: t.home.noChildren,
      cards: ref
          .watch(myChildrenProvider)
          .whenData(
            (children) => [
              for (final child in children)
                ChildCard(
                  name: child.firstName,
                  crecheName: creches[child.centreId] ?? '',
                  checkedIn: clock(child.checkedInAt),
                  checkedOut: clock(child.checkedOutAt),
                  onTap: () => context.push('/home/pickupCode/${child.id}'),
                ),
            ],
          ),
    );
  }
}
