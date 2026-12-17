// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delegate_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(delegateRepository)
final delegateRepositoryProvider = DelegateRepositoryProvider._();

final class DelegateRepositoryProvider
    extends
        $FunctionalProvider<
          DelegateRepository,
          DelegateRepository,
          DelegateRepository
        >
    with $Provider<DelegateRepository> {
  DelegateRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'delegateRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$delegateRepositoryHash();

  @$internal
  @override
  $ProviderElement<DelegateRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DelegateRepository create(Ref ref) {
    return delegateRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DelegateRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DelegateRepository>(value),
    );
  }
}

String _$delegateRepositoryHash() =>
    r'3f03a27ac228c2e3789895600df12aca726fe808';
