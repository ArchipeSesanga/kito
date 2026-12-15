import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/api/generated/me/models/me_response.dart';
import 'package:kito/api/generated/me/models/my_membership.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'active_view_controller.g.dart';

// The "active view" only decides which screens are shown. NEVER use it to
// decide what someone is allowed to do: the API checks roles itself.

enum ViewRole { parent, practitioner }

/// One centre, seen as one role.
typedef ActiveView = ({String centreId, ViewRole role});

/// The API's role word as a view. Null for roles without screens (Admin).
ViewRole? viewRoleOf(String apiRole) => switch (apiRole) {
  'Parent' => ViewRole.parent,
  'Practitioner' => ViewRole.practitioner,
  _ => null,
};

/// True when no crèche has added this person yet. They can still collect
/// children for others. False while the profile has not loaded.
bool isNotLinked(MeResponse? me) =>
    me != null && !me.memberships.any((m) => viewRoleOf(m.role) != null);

/// Where the choice is remembered. An interface, so tests can use a fake.
abstract interface class ActiveViewStore {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> clear();
}

class SecureActiveViewStore implements ActiveViewStore {
  SecureActiveViewStore(this._storage);
  final FlutterSecureStorage _storage;
  static const _name = 'kito_active_view';

  @override
  Future<String?> read() => _storage.read(key: _name);
  @override
  Future<void> write(String value) => _storage.write(key: _name, value: value);
  @override
  Future<void> clear() => _storage.delete(key: _name);
}

@Riverpod(keepAlive: true)
ActiveViewStore activeViewStore(Ref ref) =>
    SecureActiveViewStore(const FlutterSecureStorage());

/// Who am I right now? Null means "not known", which shows the parent screens.
@Riverpod(keepAlive: true)
class ActiveViewController extends _$ActiveViewController {
  @override
  Future<ActiveView?> build() async {
    final store = ref.watch(activeViewStoreProvider);
    final auth = ref.watch(authServiceProvider);
    // Runs again when the profile arrives
    final me = ref.watch(meProvider).value;

    if (auth.currentUser == null) return null;

    final saved = _decode(await store.read());
    // No profile yet (or no signal): keep what was chosen last time
    if (me == null) return saved;

    final views = <ActiveView>[
      for (final m in me.memberships)
        if (viewRoleOf(m.role) case final role?)
          (centreId: m.centreId, role: role),
    ];
    if (views.contains(saved)) return saved;

    // Default: teacher first, otherwise the first membership
    final chosen =
        views.where((v) => v.role == ViewRole.practitioner).firstOrNull ??
        views.firstOrNull;
    if (chosen != null) await store.write(_encode(chosen));
    return chosen;
  }

  Future<void> switchTo(MyMembership membership) async {
    final role = viewRoleOf(membership.role);
    if (role == null) return;
    final view = (centreId: membership.centreId, role: role);
    state = AsyncData(view);
    await ref.read(activeViewStoreProvider).write(_encode(view));
  }

  /// Forgets the choice. Used when logging out.
  Future<void> clear() async {
    state = const AsyncData(null);
    await ref.read(activeViewStoreProvider).clear();
  }

  // Saved as "practitioner|<centreId>"
  String _encode(ActiveView view) => '${view.role.name}|${view.centreId}';

  ActiveView? _decode(String? text) {
    final parts = text?.split('|');
    if (parts == null || parts.length != 2) return null;
    final role = ViewRole.values.asNameMap()[parts[0]];
    return role == null ? null : (centreId: parts[1], role: role);
  }
}
