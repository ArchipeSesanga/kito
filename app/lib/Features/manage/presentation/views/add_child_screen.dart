import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/core/widgets/initials_avatar.dart';
import 'package:kito/Features/manage/presentation/widgets/needs_signal_banner.dart';
import 'package:kito/Features/manage/presentation/widgets/user_picker.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/Features/register/providers/sync_controller.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/helpers/ids.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/core/widgets/kito_button.dart';
import 'package:kito/i18n/strings.g.dart';

/// The parent a child is added for.
typedef ChosenParent = ({String id, String displayName, String appId});

/// "Add parent & child" on one screen: choose the parent (unless already
/// chosen), type the child's name, pick the class, tap Add.
class AddChildScreen extends ConsumerStatefulWidget {
  const new({super.key, this.parent});

  /// Set when opened from a user card or a family. The search is then skipped.
  final ChosenParent? parent;

  @override
  ConsumerState<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends ConsumerState<AddChildScreen> {
  // Made once for this screen. If the answer is lost and Add is tapped
  // again, the API sees the same id and does not add the child twice.
  final _childId = newId();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  late ChosenParent? _parent = widget.parent;
  String? _classId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Rebuild as the names are typed, so the Add button turns on
    _firstName.addListener(_changed);
    _lastName.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    super.dispose();
  }

  Future<void> _add(String centreId) async {
    final parent = _parent!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref.manage(
        (api) => api.addChild(
          centreId,
          AddChildRequest(
            id: _childId,
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            classGroupId: _classId!,
            parentUserId: parent.id,
          ),
        ),
      );
      refreshManage(ref, centreId);
      // So the new child is in the register. Not awaited: it can take a while
      unawaited(ref.read(syncControllerProvider.notifier).sync(centreId));
      messenger.showSnackBar(SnackBar(content: Text(t.manage.childAdded)));
      if (mounted) context.pop();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(manageErrorText(error))));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final centreId = ref.watch(activeViewControllerProvider).value?.centreId;
    if (centreId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final online = ref.watch(manageSignalProvider);
    final classes = ref.watch(centreClassesProvider(centreId)).value;
    // With one class only, it is chosen already
    if (_classId == null && classes?.length == 1) _classId = classes!.single.id;

    final ready =
        _parent != null &&
        _firstName.text.trim().isNotEmpty &&
        _lastName.text.trim().isNotEmpty &&
        _classId != null;

    const heading = TextStyle(
      color: night,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    );

    return Scaffold(
      backgroundColor: white,
      appBar: const KitoAppBar(),
      body: Column(
        children: [
          NeedsSignalBanner(onRetry: () => refreshManage(ref, centreId)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  t.manage.addParentAndChild,
                  style: const TextStyle(
                    color: night,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(t.manage.stepParent, style: heading),
                const SizedBox(height: 8),
                if (_parent case final parent?)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: InitialsAvatar(name: parent.displayName),
                    title: Text(parent.displayName),
                    subtitle: Text('@${parent.appId}'),
                    // Only when the parent was chosen on this screen
                    trailing: widget.parent == null
                        ? TextButton(
                            onPressed: () => setState(() => _parent = null),
                            child: Text(t.manage.change),
                          )
                        : null,
                  )
                else
                  UserPicker(
                    centreId: centreId,
                    onPicked: (user) => setState(
                      () => _parent = (
                        id: user.id,
                        displayName: user.displayName,
                        appId: user.appId,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                Text(t.manage.stepChild, style: heading),
                const SizedBox(height: 8),
                TextField(
                  controller: _firstName,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: t.manage.firstName,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _lastName,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: t.manage.lastName,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _classId,
                  decoration: InputDecoration(
                    labelText: t.manage.className,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final c in classes ?? const <CentreClass>[])
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (id) => setState(() => _classId = id),
                ),
                const SizedBox(height: 24),
                KitoButton(
                  label: t.common.add,
                  isLoading: _saving,
                  onPressed: ready && online ? () => _add(centreId) : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
