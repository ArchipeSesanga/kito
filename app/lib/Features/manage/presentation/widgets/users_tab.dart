import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/manage/data/manage_repository.dart';
import 'package:kito/Features/manage/presentation/widgets/user_actions_sheet.dart';
import 'package:kito/Features/manage/presentation/widgets/user_card.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// Everyone with a Kito account: search, filter, tap for actions.
/// More users load when scrolling to the end of the list.
class UsersTab extends ConsumerStatefulWidget {
  const new({super.key, required this.centreId});

  final String centreId;

  @override
  ConsumerState<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends ConsumerState<UsersTab> {
  String _search = '';
  UserListFilter _filter = UserListFilter.all;
  Timer? _wait;

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  // Waits for a pause in typing, so each letter isn't a call to the API
  void _onTyped(String text) {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _search = text.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final provider = userListProvider(widget.centreId, _search, _filter);
    final online = ref.watch(manageSignalProvider);
    final labels = {
      UserListFilter.all: t.manage.filterAll,
      UserListFilter.parents: t.manage.filterParents,
      UserListFilter.staff: t.manage.staff,
      UserListFilter.notLinked: t.manage.notLinked,
    };

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: t.manage.search,
              border: const OutlineInputBorder(),
            ),
            onChanged: _onTyped,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final MapEntry(key: filter, value: label) in labels.entries)
                ChoiceChip(
                  label: Text(label),
                  selected: _filter == filter,
                  onSelected: (_) => setState(() => _filter = filter),
                  showCheckmark: false,
                  backgroundColor: mist,
                  selectedColor: gatePurple,
                  labelStyle: TextStyle(
                    color: _filter == filter ? white : night,
                  ),
                  side: const BorderSide(color: lineColor),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: RefreshIndicator(
            color: gatePurple,
            onRefresh: () async => ref.refresh(provider.future).ignore(),
            child: switch (ref.watch(provider)) {
              AsyncValue(:final value?) when value.users.isEmpty => _Message(
                t.manage.nobodyHere,
              ),
              AsyncValue(:final value?) => ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                // One more row at the end while there are more pages
                itemCount: value.users.length + (value.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index < value.users.length) {
                    final user = value.users[index];
                    return UserCard(
                      key: ValueKey(user.id),
                      user: user,
                      onTap: () => showUserActions(
                        context,
                        centreId: widget.centreId,
                        user: user,
                      ),
                    );
                  }
                  // Reached the end: load the next page, unless the last
                  // try failed or there is no signal (then wait for a tap)
                  if (value.loadFailed || !online) {
                    return TextButton(
                      onPressed: () => ref.read(provider.notifier).loadMore(),
                      child: Text(t.common.tryAgain),
                    );
                  }
                  Future.microtask(
                    () => ref.read(provider.notifier).loadMore(),
                  );
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
              ),
              AsyncValue(:final error?) => _Message(manageErrorText(error)),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ),
      ],
    );
  }
}

/// A short line of text that can still be pulled down to refresh.
class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: mutedColor),
        ),
      ],
    );
  }
}
