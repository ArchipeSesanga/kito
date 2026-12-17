// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_picture_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(savedPictureRepository)
final savedPictureRepositoryProvider = SavedPictureRepositoryProvider._();

final class SavedPictureRepositoryProvider
    extends
        $FunctionalProvider<
          SavedPictureRepository,
          SavedPictureRepository,
          SavedPictureRepository
        >
    with $Provider<SavedPictureRepository> {
  SavedPictureRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedPictureRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedPictureRepositoryHash();

  @$internal
  @override
  $ProviderElement<SavedPictureRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SavedPictureRepository create(Ref ref) {
    return savedPictureRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SavedPictureRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SavedPictureRepository>(value),
    );
  }
}

String _$savedPictureRepositoryHash() =>
    r'e499fa0db5b0e01e591afe2f08c9b7b319f2d1d1';
