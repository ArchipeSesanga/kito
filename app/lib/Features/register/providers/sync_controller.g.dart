// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Downloads a centre into the local database.
/// The state is true when the last attempt failed.

@ProviderFor(SyncController)
final syncControllerProvider = SyncControllerProvider._();

/// Downloads a centre into the local database.
/// The state is true when the last attempt failed.
final class SyncControllerProvider
    extends $NotifierProvider<SyncController, bool> {
  /// Downloads a centre into the local database.
  /// The state is true when the last attempt failed.
  SyncControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncControllerHash();

  @$internal
  @override
  SyncController create() => SyncController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$syncControllerHash() => r'1d5f31a40e361208f98af11d9e6f57eacabb3e76';

/// Downloads a centre into the local database.
/// The state is true when the last attempt failed.

abstract class _$SyncController extends $Notifier<bool> {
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
