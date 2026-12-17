import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/collectors/presentation/providers/collector_requests_provider.dart';
import 'package:kito/Features/collectors/presentation/widgets/collector_request_card.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// The Requests tab: loads the requests and answers them.
class RequestsTab extends ConsumerWidget {
  const new({super.key});

  Future<void> _answer(
    BuildContext context,
    Future<String?> Function() send,
  ) async {
    // Looked up before waiting, in case the tab closes meanwhile.
    final messenger = ScaffoldMessenger.of(context);
    final error = await send();
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
    // TODO: on success, refresh the Kids tab once it loads from the API.
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final requests = ref.watch(collectorRequestsProvider);
    final notifier = ref.read(collectorRequestsProvider.notifier);
    const textStyle = TextStyle(color: mutedColor);

    return requests.when(
      skipError: true, // a failed reload keeps the old list
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage(error), style: textStyle),
            TextButton(
              onPressed: () => ref.invalidate(collectorRequestsProvider),
              style: TextButton.styleFrom(foregroundColor: white),
              child: Text(t.common.tryAgain),
            ),
          ],
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return Center(child: Text(t.collectors.none, style: textStyle));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final request = items[index];
            return CollectorRequestCard(
              // Keeps each card's state with its own request.
              key: ValueKey(request.id),
              requesterName: request.parentName,
              sentAt: request.createdAt,
              isBusy: request.isBusy,
              onApprove: () =>
                  _answer(context, () => notifier.accept(request.id)),
              onDecline: () =>
                  _answer(context, () => notifier.decline(request.id)),
            );
          },
        );
      },
    );
  }
}
