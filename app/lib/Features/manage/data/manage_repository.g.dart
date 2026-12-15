// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(manageRepository)
final manageRepositoryProvider = ManageRepositoryProvider._();

final class ManageRepositoryProvider
    extends
        $FunctionalProvider<
          ManageRepository,
          ManageRepository,
          ManageRepository
        >
    with $Provider<ManageRepository> {
  ManageRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'manageRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$manageRepositoryHash();

  @$internal
  @override
  $ProviderElement<ManageRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ManageRepository create(Ref ref) {
    return manageRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ManageRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ManageRepository>(value),
    );
  }
}

String _$manageRepositoryHash() => r'5b5f3a755de96646aaaa6566d8859a0e1b1de316';
