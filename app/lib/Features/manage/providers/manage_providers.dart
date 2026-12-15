import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/manage/data/manage_repository.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'manage_providers.g.dart';

/// True when the call failed because the phone could not reach the API,
/// rather than because the API said no.
bool isNoSignal(Object error) =>
    error is DioException &&
    switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => true,
      // No answer at all, for example the network is off
      DioExceptionType.unknown => error.response == null,
      _ => false,
    };

/// Did the last Manage call reach the API? The Manage tab shows
/// "This needs signal" and disables its buttons while this is false.
@Riverpod(keepAlive: true)
class ManageSignal extends _$ManageSignal {
  @override
  bool build() => true;

  /// Runs one API call and remembers whether there was signal.
  Future<T> track<T>(Future<T> Function() call) async {
    try {
      final result = await call();
      state = true;
      return result;
    } catch (error) {
      if (isNoSignal(error)) state = false;
      rethrow;
    }
  }
}

/// Is the signed-in user an Admin at this centre? Only hides or shows
/// buttons: the API checks the role again on every call.
@riverpod
bool isAdminHere(Ref ref, String centreId) {
  final me = ref.watch(meProvider).value;
  return me?.memberships.any(
        (m) => m.centreId == centreId && m.role == 'Admin',
      ) ??
      false;
}

/// Parents at the centre and their children.
@riverpod
Future<List<Family>> families(Ref ref, String centreId) {
  final api = ref.watch(manageRepositoryProvider);
  return ref
      .read(manageSignalProvider.notifier)
      .track(() => api.families(centreId));
}

/// The classes, for the class dropdown.
@riverpod
Future<List<CentreClass>> centreClasses(Ref ref, String centreId) {
  final api = ref.watch(manageRepositoryProvider);
  return ref
      .read(manageSignalProvider.notifier)
      .track(() => api.classes(centreId));
}

/// The users loaded so far, for one search and filter.
class UserListState {
  const UserListState({
    required this.users,
    required this.page,
    required this.hasMore,
    this.loadingMore = false,
    this.loadFailed = false,
  });

  final List<CentreUser> users;

  /// The last page loaded.
  final int page;
  final bool hasMore;
  final bool loadingMore;

  /// The last "load more" failed. The list then waits for a tap on
  /// "Try again", instead of asking again and again.
  final bool loadFailed;
}

/// One list per search and filter. More pages are added as the list scrolls.
@riverpod
class UserList extends _$UserList {
  @override
  Future<UserListState> build(
    String centreId,
    String search,
    UserListFilter filter,
  ) async {
    final first = await _load(1);
    return UserListState(users: first.users, page: 1, hasMore: first.hasMore);
  }

  /// Adds the next page. Does nothing if there is none, or one is loading.
  Future<void> loadMore() async {
    final now = state.value;
    if (now == null || !now.hasMore || now.loadingMore) return;
    state = AsyncData(
      UserListState(
        users: now.users,
        page: now.page,
        hasMore: true,
        loadingMore: true,
      ),
    );
    try {
      final next = await _load(now.page + 1);
      state = AsyncData(
        UserListState(
          users: [...now.users, ...next.users],
          page: now.page + 1,
          hasMore: next.hasMore,
        ),
      );
    } catch (_) {
      // Keep what is shown. The banner says if it was the signal.
      state = AsyncData(
        UserListState(
          users: now.users,
          page: now.page,
          hasMore: true,
          loadFailed: true,
        ),
      );
    }
  }

  Future<CentreUserPage> _load(int page) {
    final api = ref.read(manageRepositoryProvider);
    return ref
        .read(manageSignalProvider.notifier)
        .track(
          () => api.users(centreId, search: search, filter: filter, page: page),
        );
  }
}

/// Calls the Manage API and remembers whether there was signal.
extension ManageCalls on WidgetRef {
  Future<T> manage<T>(Future<T> Function(ManageRepository api) call) =>
      read(manageSignalProvider.notifier)
          .track(() => call(read(manageRepositoryProvider)));
}

/// A short message for a failed Manage call. Never shows the raw error,
/// which could hold names.
String manageErrorText(Object error) {
  if (isNoSignal(error)) return 'This needs signal';
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map &&
        data['title'] is String &&
        error.response?.statusCode == 409) {
      return data['title'] as String;
    }
    if (data is Map && data['detail'] is String) {
      return data['detail'] as String;
    }
    if (error.response?.statusCode == 404) {
      return 'Not found. Pull down to refresh.';
    }
  }
  return 'Something went wrong. Try again.';
}

/// Loads the Users and Families tabs again, after a change.
void refreshManage(WidgetRef ref, String centreId) {
  ref.invalidate(familiesProvider(centreId));
  ref.invalidate(userListProvider);
}
