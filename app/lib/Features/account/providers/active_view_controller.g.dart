// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_view_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(activeViewStore)
final activeViewStoreProvider = ActiveViewStoreProvider._();

final class ActiveViewStoreProvider
    extends
        $FunctionalProvider<ActiveViewStore, ActiveViewStore, ActiveViewStore>
    with $Provider<ActiveViewStore> {
  ActiveViewStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeViewStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeViewStoreHash();

  @$internal
  @override
  $ProviderElement<ActiveViewStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ActiveViewStore create(Ref ref) {
    return activeViewStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ActiveViewStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ActiveViewStore>(value),
    );
  }
}

String _$activeViewStoreHash() => r'd0a12c0dae7d8ab8c56bcce0c4fcc42ef2a05224';

/// Who am I right now? Null means "not known", which shows the parent screens.

@ProviderFor(ActiveViewController)
final activeViewControllerProvider = ActiveViewControllerProvider._();

/// Who am I right now? Null means "not known", which shows the parent screens.
final class ActiveViewControllerProvider
    extends $AsyncNotifierProvider<ActiveViewController, ActiveView?> {
  /// Who am I right now? Null means "not known", which shows the parent screens.
  ActiveViewControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeViewControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeViewControllerHash();

  @$internal
  @override
  ActiveViewController create() => ActiveViewController();
}

String _$activeViewControllerHash() =>
    r'c4df41662d6419e99d0f71a42ae09a0def316587';

/// Who am I right now? Null means "not known", which shows the parent screens.

abstract class _$ActiveViewController extends $AsyncNotifier<ActiveView?> {
  FutureOr<ActiveView?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ActiveView?>, ActiveView?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ActiveView?>, ActiveView?>,
              AsyncValue<ActiveView?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
