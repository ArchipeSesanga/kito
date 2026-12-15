// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Records arrivals and departures.
/// Each tap updates the child on the phone AND adds an outbox item,
/// in one transaction, then tries to upload.

@ProviderFor(RegisterController)
final registerControllerProvider = RegisterControllerProvider._();

/// Records arrivals and departures.
/// Each tap updates the child on the phone AND adds an outbox item,
/// in one transaction, then tries to upload.
final class RegisterControllerProvider
    extends $NotifierProvider<RegisterController, void> {
  /// Records arrivals and departures.
  /// Each tap updates the child on the phone AND adds an outbox item,
  /// in one transaction, then tries to upload.
  RegisterControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'registerControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$registerControllerHash();

  @$internal
  @override
  RegisterController create() => RegisterController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$registerControllerHash() =>
    r'b71fff536eaee1056cdcd79643a98cf61cb54bd5';

/// Records arrivals and departures.
/// Each tap updates the child on the phone AND adds an outbox item,
/// in one transaction, then tries to upload.

abstract class _$RegisterController extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
