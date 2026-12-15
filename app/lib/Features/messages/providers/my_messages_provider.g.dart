// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_messages_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The messages Kito sent me, newest first. Loads again by itself while
/// something shows it. The badge in the bottom bar always does.

@ProviderFor(myMessages)
final myMessagesProvider = MyMessagesProvider._();

/// The messages Kito sent me, newest first. Loads again by itself while
/// something shows it. The badge in the bottom bar always does.

final class MyMessagesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MyMessage>>,
          List<MyMessage>,
          FutureOr<List<MyMessage>>
        >
    with $FutureModifier<List<MyMessage>>, $FutureProvider<List<MyMessage>> {
  /// The messages Kito sent me, newest first. Loads again by itself while
  /// something shows it. The badge in the bottom bar always does.
  MyMessagesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myMessagesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myMessagesHash();

  @$internal
  @override
  $FutureProviderElement<List<MyMessage>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MyMessage>> create(Ref ref) {
    return myMessages(ref);
  }
}

String _$myMessagesHash() => r'efbc3a5c7cc3f05cfc07ab5162f740182db1aac6';

/// For the badge. 0 while the messages have not loaded.

@ProviderFor(unreadMessages)
final unreadMessagesProvider = UnreadMessagesProvider._();

/// For the badge. 0 while the messages have not loaded.

final class UnreadMessagesProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// For the badge. 0 while the messages have not loaded.
  UnreadMessagesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadMessagesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadMessagesHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadMessages(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadMessagesHash() => r'ad6ad89d28e68478cfac4203f85ca603226dbb3c';
