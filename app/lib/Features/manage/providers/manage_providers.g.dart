// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Did the last Manage call reach the API? The Manage tab shows
/// "This needs signal" and disables its buttons while this is false.

@ProviderFor(ManageSignal)
final manageSignalProvider = ManageSignalProvider._();

/// Did the last Manage call reach the API? The Manage tab shows
/// "This needs signal" and disables its buttons while this is false.
final class ManageSignalProvider extends $NotifierProvider<ManageSignal, bool> {
  /// Did the last Manage call reach the API? The Manage tab shows
  /// "This needs signal" and disables its buttons while this is false.
  ManageSignalProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'manageSignalProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$manageSignalHash();

  @$internal
  @override
  ManageSignal create() => ManageSignal();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$manageSignalHash() => r'1e7c10d2adc1b057ea3dc01d94d64c09c3a216bf';

/// Did the last Manage call reach the API? The Manage tab shows
/// "This needs signal" and disables its buttons while this is false.

abstract class _$ManageSignal extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Is the signed-in user an Admin at this centre? Only hides or shows
/// buttons: the API checks the role again on every call.

@ProviderFor(isAdminHere)
final isAdminHereProvider = IsAdminHereFamily._();

/// Is the signed-in user an Admin at this centre? Only hides or shows
/// buttons: the API checks the role again on every call.

final class IsAdminHereProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Is the signed-in user an Admin at this centre? Only hides or shows
  /// buttons: the API checks the role again on every call.
  IsAdminHereProvider._({
    required IsAdminHereFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'isAdminHereProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isAdminHereHash();

  @override
  String toString() {
    return r'isAdminHereProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as String;
    return isAdminHere(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is IsAdminHereProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isAdminHereHash() => r'bc4886bdc1eed318a482267b98000627aea62130';

/// Is the signed-in user an Admin at this centre? Only hides or shows
/// buttons: the API checks the role again on every call.

final class IsAdminHereFamily extends $Family
    with $FunctionalFamilyOverride<bool, String> {
  IsAdminHereFamily._()
    : super(
        retry: null,
        name: r'isAdminHereProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Is the signed-in user an Admin at this centre? Only hides or shows
  /// buttons: the API checks the role again on every call.

  IsAdminHereProvider call(String centreId) =>
      IsAdminHereProvider._(argument: centreId, from: this);

  @override
  String toString() => r'isAdminHereProvider';
}

/// Parents at the centre and their children.

@ProviderFor(families)
final familiesProvider = FamiliesFamily._();

/// Parents at the centre and their children.

final class FamiliesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Family>>,
          List<Family>,
          FutureOr<List<Family>>
        >
    with $FutureModifier<List<Family>>, $FutureProvider<List<Family>> {
  /// Parents at the centre and their children.
  FamiliesProvider._({
    required FamiliesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'familiesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$familiesHash();

  @override
  String toString() {
    return r'familiesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Family>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Family>> create(Ref ref) {
    final argument = this.argument as String;
    return families(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FamiliesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$familiesHash() => r'41af1e8c95bb1d0e6d1a17465bdd9d9c52588d95';

/// Parents at the centre and their children.

final class FamiliesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Family>>, String> {
  FamiliesFamily._()
    : super(
        retry: null,
        name: r'familiesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Parents at the centre and their children.

  FamiliesProvider call(String centreId) =>
      FamiliesProvider._(argument: centreId, from: this);

  @override
  String toString() => r'familiesProvider';
}

/// The classes, for the class dropdown.

@ProviderFor(centreClasses)
final centreClassesProvider = CentreClassesFamily._();

/// The classes, for the class dropdown.

final class CentreClassesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CentreClass>>,
          List<CentreClass>,
          FutureOr<List<CentreClass>>
        >
    with
        $FutureModifier<List<CentreClass>>,
        $FutureProvider<List<CentreClass>> {
  /// The classes, for the class dropdown.
  CentreClassesProvider._({
    required CentreClassesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'centreClassesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$centreClassesHash();

  @override
  String toString() {
    return r'centreClassesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<CentreClass>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CentreClass>> create(Ref ref) {
    final argument = this.argument as String;
    return centreClasses(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CentreClassesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$centreClassesHash() => r'5d83f575d2a5787f03c8c87c7c61c072629c6a66';

/// The classes, for the class dropdown.

final class CentreClassesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<CentreClass>>, String> {
  CentreClassesFamily._()
    : super(
        retry: null,
        name: r'centreClassesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The classes, for the class dropdown.

  CentreClassesProvider call(String centreId) =>
      CentreClassesProvider._(argument: centreId, from: this);

  @override
  String toString() => r'centreClassesProvider';
}

/// One list per search and filter. More pages are added as the list scrolls.

@ProviderFor(UserList)
final userListProvider = UserListFamily._();

/// One list per search and filter. More pages are added as the list scrolls.
final class UserListProvider
    extends $AsyncNotifierProvider<UserList, UserListState> {
  /// One list per search and filter. More pages are added as the list scrolls.
  UserListProvider._({
    required UserListFamily super.from,
    required (String, String, UserListFilter) super.argument,
  }) : super(
         retry: null,
         name: r'userListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$userListHash();

  @override
  String toString() {
    return r'userListProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  UserList create() => UserList();

  @override
  bool operator ==(Object other) {
    return other is UserListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$userListHash() => r'64031b1ad4fee886a929e041eb4e0230a0900e5c';

/// One list per search and filter. More pages are added as the list scrolls.

final class UserListFamily extends $Family
    with
        $ClassFamilyOverride<
          UserList,
          AsyncValue<UserListState>,
          UserListState,
          FutureOr<UserListState>,
          (String, String, UserListFilter)
        > {
  UserListFamily._()
    : super(
        retry: null,
        name: r'userListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One list per search and filter. More pages are added as the list scrolls.

  UserListProvider call(
    String centreId,
    String search,
    UserListFilter filter,
  ) => UserListProvider._(argument: (centreId, search, filter), from: this);

  @override
  String toString() => r'userListProvider';
}

/// One list per search and filter. More pages are added as the list scrolls.

abstract class _$UserList extends $AsyncNotifier<UserListState> {
  late final _$args = ref.$arg as (String, String, UserListFilter);
  String get centreId => _$args.$1;
  String get search => _$args.$2;
  UserListFilter get filter => _$args.$3;

  FutureOr<UserListState> build(
    String centreId,
    String search,
    UserListFilter filter,
  );
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<UserListState>, UserListState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<UserListState>, UserListState>,
              AsyncValue<UserListState>,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(_$args.$1, _$args.$2, _$args.$3),
    );
  }
}
