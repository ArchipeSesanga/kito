import 'package:dio/dio.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'delegate_repository.g.dart';

/// The calls behind the "Add delegate" tab. The API says "collector".
class DelegateRepository {
  const new(this._dio);

  final Dio _dio;

  CollectorsClient get _api => ApiClient(_dio).collectors;

  /// The people on my list.
  Future<List<MyCollector>> mine() => _api.getApiV1Collectors();

  /// Finds a Kito user by App ID or email.
  Future<CollectorLookupResponse> lookup(String query) => _api
      .postApiV1CollectorsLookup(body: CollectorLookupRequest(query: query));

  Future<void> invite(CreateCollectorRequest body) =>
      _api.postApiV1Collectors(body: body);
}

@Riverpod(keepAlive: true)
DelegateRepository delegateRepository(Ref ref) =>
    DelegateRepository(ref.watch(dioProvider));
