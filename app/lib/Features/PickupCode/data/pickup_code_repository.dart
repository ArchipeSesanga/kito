import 'package:dio/dio.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pickup_code_repository.g.dart';

/// The calls for making and listing pickup codes.
class PickupCodeRepository {
  const new(this._dio);

  final Dio _dio;

  PickupCodesClient get _api => ApiClient(_dio).pickupCodes;

  /// The codes I can use to fetch a child.
  Future<List<MyPickupCode>> mine() => _api.getApiV1PickupCodesMine();

  Future<PickupCodeResponse> create(CreatePickupCodeRequest body) =>
      _api.postApiV1PickupCodes(body: body);
}

@Riverpod(keepAlive: true)
PickupCodeRepository pickupCodeRepository(Ref ref) =>
    PickupCodeRepository(ref.watch(dioProvider));
