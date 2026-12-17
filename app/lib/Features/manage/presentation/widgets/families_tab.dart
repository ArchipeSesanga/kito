import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/core/widgets/initials_avatar.dart';
import 'package:kito/Features/manage/presentation/widgets/user_picker.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';
import 'package:kito/i18n/strings.g.dart';

/// Parents at the centre, each with their children underneath.
class FamiliesTab extends ConsumerWidget {
  const new({super.key, required this.centreId});

  final String centreId;

  /// Opens a search for the parent, then links them to the child.
  Future<void> _linkParent(
    BuildContext context,
    WidgetRef ref,
    FamilyChild child,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final parent = await showModalBottomSheet<CentreUser>(
      context: context,
      isScrollControlled: true,
      backgroundColor: white,
      builder: (context) => Padding(
        // Moves up above the keyboard
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t.manage.linkParentTo(name: child.firstName),
                style: const TextStyle(
                  color: night,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              UserPicker(
                centreId: centreId,
                onPicked: (user) => Navigator.pop(context, user),
              ),
            ],
          ),
        ),
      ),
    );
    if (parent == null) return;

    try {
      await ref.manage((api) => api.linkParent(centreId, child.id, parent.id));
      refreshManage(ref, centreId);
      messenger.showSnackBar(SnackBar(content: Text(t.manage.parentLinked)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(manageErrorText(error))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final online = ref.watch(manageSignalProvider);
    final families = ref.watch(familiesProvider(centreId));

    return RefreshIndicator(
      color: gatePurple,
      onRefresh: () async =>
          ref.refresh(familiesProvider(centreId).future).ignore(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          KitoButton(
            label: t.manage.addParentAndChild,
            onPressed: online ? () => context.push('/manage/add') : null,
          ),
          const SizedBox(height: 16),
          ...switch (families) {
            AsyncValue(:final value?) when value.isEmpty => [
              Text(
                t.manage.noFamilies,
                textAlign: TextAlign.center,
                style: const TextStyle(color: mutedColor),
              ),
            ],
            AsyncValue(:final value?) => [
              for (final family in value)
                _FamilyCard(
                  key: ValueKey(family.parentId),
                  family: family,
                  online: online,
                  onAddChild: () => context.push(
                    '/manage/add',
                    extra: (
                      id: family.parentId,
                      displayName: family.displayName,
                      appId: family.appId,
                    ),
                  ),
                  onLinkParent: (child) => _linkParent(context, ref, child),
                ),
            ],
            AsyncValue(:final error?) => [
              Text(
                manageErrorText(error),
                textAlign: TextAlign.center,
                style: const TextStyle(color: mutedColor),
              ),
            ],
            _ => [const Center(child: CircularProgressIndicator())],
          },
        ],
      ),
    );
  }
}

class _FamilyCard extends StatelessWidget {
  const _FamilyCard({
    super.key,
    required this.family,
    required this.online,
    required this.onAddChild,
    required this.onLinkParent,
  });

  final Family family;
  final bool online;
  final VoidCallback onAddChild;
  final ValueChanged<FamilyChild> onLinkParent;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final buttonStyle = TextButton.styleFrom(foregroundColor: gatePurple);
    return Card(
      color: white,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: lineColor),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: InitialsAvatar(name: family.displayName),
              title: Text(
                family.displayName,
                style: const TextStyle(
                  color: night,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text('@${family.appId}'),
            ),
            for (final child in family.children)
              ListTile(
                key: ValueKey(child.id),
                contentPadding: const EdgeInsets.only(left: 72, right: 8),
                title: Text('${child.firstName} ${child.lastName}'),
                subtitle: Text(
                  child.className,
                  style: const TextStyle(color: mutedColor),
                ),
                trailing: TextButton(
                  onPressed: online ? () => onLinkParent(child) : null,
                  style: buttonStyle,
                  child: Text(t.manage.linkAnotherParent),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 60),
                child: TextButton.icon(
                  onPressed: online ? onAddChild : null,
                  style: buttonStyle,
                  icon: const Icon(Icons.add),
                  label: Text(t.manage.addAnotherChild),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
