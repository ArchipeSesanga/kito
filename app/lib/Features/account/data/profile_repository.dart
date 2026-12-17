import 'package:dio/dio.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_repository.g.dart';

/// The calls about the signed-in user's own profile.
class ProfileRepository {
  const new(this._dio);

  final Dio _dio;

  MeClient get _api => ApiClient(_dio).me;

  Future<MeResponse> me() => _api.getApiV1Me();

  /// Creates the profile. For one that exists, the API only reads "email
  /// verified" again from the login token.
  Future<void> save({required String displayName, required String appId}) =>
      _api.postApiV1Me(
        body: CreateMeRequest(displayName: displayName, appId: appId),
      );
}

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) =>
    ProfileRepository(ref.watch(dioProvider));
