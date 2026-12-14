// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dbKeyStore)
final dbKeyStoreProvider = DbKeyStoreProvider._();

final class DbKeyStoreProvider
    extends $FunctionalProvider<DbKeyStore, DbKeyStore, DbKeyStore>
    with $Provider<DbKeyStore> {
  DbKeyStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dbKeyStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dbKeyStoreHash();

  @$internal
  @override
  $ProviderElement<DbKeyStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DbKeyStore create(Ref ref) {
    return dbKeyStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DbKeyStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DbKeyStore>(value),
    );
  }
}

String _$dbKeyStoreHash() => r'2f59c07b5d0818101a5297b6e95f4ae393f6d036';

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'd413f8c4f2785eafaf7d46387c1c9333a697016f';
