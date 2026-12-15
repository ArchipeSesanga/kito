import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/manage/presentation/widgets/initials_avatar.dart';
import 'package:kito/Features/manage/presentation/widgets/user_picker.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_button.dart';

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
      backgroundColor: AppColors.white,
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
                'Link another parent to ${child.firstName}',
                style: const TextStyle(
                  color: AppColors.night,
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
      messenger.showSnackBar(const SnackBar(content: Text('Parent linked')));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(manageErrorText(error))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(manageSignalProvider);
    final families = ref.watch(familiesProvider(centreId));

    return RefreshIndicator(
      color: AppColors.gatePurple,
      onRefresh: () async =>
          ref.refresh(familiesProvider(centreId).future).ignore(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          KitoButton(
            label: 'Add parent & child',
            onPressed: online ? () => context.push('/manage/add') : null,
          ),
          const SizedBox(height: 16),
          ...switch (families) {
            AsyncValue(:final value?) when value.isEmpty => [
              const Text(
                'No families yet.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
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
                style: const TextStyle(color: AppColors.muted),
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
    final buttonStyle = TextButton.styleFrom(
      foregroundColor: AppColors.gatePurple,
    );
    return Card(
      color: AppColors.white,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.line),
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
                  color: AppColors.night,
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
                  style: const TextStyle(color: AppColors.muted),
                ),
                trailing: TextButton(
                  onPressed: online ? () => onLinkParent(child) : null,
                  style: buttonStyle,
                  child: const Text('Link another parent'),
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
                  label: const Text('Add another child'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
