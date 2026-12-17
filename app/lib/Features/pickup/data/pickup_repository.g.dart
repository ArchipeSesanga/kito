// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pickup_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pickupRepository)
final pickupRepositoryProvider = PickupRepositoryProvider._();

final class PickupRepositoryProvider
    extends
        $FunctionalProvider<
          PickupRepository,
          PickupRepository,
          PickupRepository
        >
    with $Provider<PickupRepository> {
  PickupRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pickupRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pickupRepositoryHash();

  @$internal
  @override
  $ProviderElement<PickupRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PickupRepository create(Ref ref) {
    return pickupRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PickupRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PickupRepository>(value),
    );
  }
}

String _$pickupRepositoryHash() => r'2e28e90b74213f474dc4655cd6498de2d6f5140e';
