// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pickup_code_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pickupCodeRepository)
final pickupCodeRepositoryProvider = PickupCodeRepositoryProvider._();

final class PickupCodeRepositoryProvider
    extends
        $FunctionalProvider<
          PickupCodeRepository,
          PickupCodeRepository,
          PickupCodeRepository
        >
    with $Provider<PickupCodeRepository> {
  PickupCodeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pickupCodeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pickupCodeRepositoryHash();

  @$internal
  @override
  $ProviderElement<PickupCodeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PickupCodeRepository create(Ref ref) {
    return pickupCodeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PickupCodeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PickupCodeRepository>(value),
    );
  }
}

String _$pickupCodeRepositoryHash() =>
    r'a95839407cb10df3367ab81a6aabb77a6d9e98af';
