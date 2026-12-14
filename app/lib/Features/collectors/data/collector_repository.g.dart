// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collector_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(collectorRepository)
final collectorRepositoryProvider = CollectorRepositoryProvider._();

final class CollectorRepositoryProvider
    extends
        $FunctionalProvider<
          CollectorRepository,
          CollectorRepository,
          CollectorRepository
        >
    with $Provider<CollectorRepository> {
  CollectorRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'collectorRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$collectorRepositoryHash();

  @$internal
  @override
  $ProviderElement<CollectorRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CollectorRepository create(Ref ref) {
    return collectorRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CollectorRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CollectorRepository>(value),
    );
  }
}

String _$collectorRepositoryHash() =>
    r'c164c4143146ccf03983c4918ec85fe31a672145';
