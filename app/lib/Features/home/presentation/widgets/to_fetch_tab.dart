import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/PickupCode/providers/my_pickup_codes_provider.dart';
import 'package:kito/Features/home/presentation/widgets/card_list.dart';
import 'package:kito/Features/home/presentation/widgets/pickup_card.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/i18n/strings.g.dart';

/// The "To fetch" tab on Home: codes you show at the crèche yourself.
class ToFetchTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return CardList(
      emptyText: t.home.noOneToFetch,
      cards: ref
          .watch(myPickupCodesProvider)
          .whenData(
            (codes) => [
              for (final code in codes.where((c) => c.youCollect))
                PickupCard(
                  name: code.childFirstName,
                  crecheName: code.centreName,
                  detail: t.home.until(time: saClock(code.validUntil)),
                  onTap: () => context.push('/home/code/${code.id}'),
                ),
            ],
          ),
    );
  }
}
