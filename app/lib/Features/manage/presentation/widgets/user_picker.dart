import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/manage/data/manage_repository.dart';
import 'package:kito/core/widgets/initials_avatar.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// A search box and the first matching users. Tap one to choose them.
/// Used to choose a parent in "Add parent & child" and "Link another parent".
class UserPicker extends ConsumerStatefulWidget {
  const new({super.key, required this.centreId, required this.onPicked});

  final String centreId;
  final ValueChanged<CentreUser> onPicked;

  @override
  ConsumerState<UserPicker> createState() => _UserPickerState();
}

class _UserPickerState extends ConsumerState<UserPicker> {
  String _search = '';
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
    final list = ref.watch(
      userListProvider(widget.centreId, _search, UserListFilter.all),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            labelText: t.manage.findParent,
            hintText: t.manage.nameOrAppId,
            border: const OutlineInputBorder(),
          ),
          onChanged: _onTyped,
        ),
        const SizedBox(height: 8),
        ...switch (list) {
          AsyncValue(:final value?) when value.users.isEmpty => [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                t.manage.nobodyFound,
                textAlign: TextAlign.center,
                style: const TextStyle(color: mutedColor),
              ),
            ),
          ],
          AsyncValue(:final value?) => [
            for (final user in value.users)
              ListTile(
                key: ValueKey(user.id),
                leading: InitialsAvatar(name: user.displayName, radius: 18),
                title: Text(user.displayName),
                subtitle: Text('@${user.appId}'),
                onTap: () => widget.onPicked(user),
              ),
            if (value.hasMore)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  t.manage.typeMore,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: mutedColor),
                ),
              ),
          ],
          AsyncValue(:final error?) => [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                manageErrorText(error),
                textAlign: TextAlign.center,
                style: const TextStyle(color: dangerColor),
              ),
            ),
          ],
          _ => [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        },
      ],
    );
  }
}
