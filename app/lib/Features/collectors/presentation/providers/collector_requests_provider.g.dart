// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collector_requests_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The requests waiting for my answer.

@ProviderFor(CollectorRequests)
final collectorRequestsProvider = CollectorRequestsProvider._();

/// The requests waiting for my answer.
final class CollectorRequestsProvider
    extends $AsyncNotifierProvider<CollectorRequests, List<CollectorRequest>> {
  /// The requests waiting for my answer.
  CollectorRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'collectorRequestsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$collectorRequestsHash();

  @$internal
  @override
  CollectorRequests create() => CollectorRequests();
}

String _$collectorRequestsHash() => r'e18ac9d3f19bb5d49e213ccaa982cf5176162629';

/// The requests waiting for my answer.

abstract class _$CollectorRequests
    extends $AsyncNotifier<List<CollectorRequest>> {
  FutureOr<List<CollectorRequest>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<List<CollectorRequest>>, List<CollectorRequest>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<CollectorRequest>>,
                List<CollectorRequest>
              >,
              AsyncValue<List<CollectorRequest>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
