import 'package:dio/dio.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'manage_repository.g.dart';

/// The filter chips on the Users tab.
enum UserListFilter {
  all('All'),
  parents('Parents'),
  staff('Staff'),
  notLinked('NotLinked');

  const UserListFilter(this.apiWord);

  /// How the API spells it in ?filter=
  final String apiWord;
}

/// The API calls behind the Manage tab. An interface, so tests can use a fake.
/// Every call needs signal: nothing here goes through the outbox.
abstract interface class ManageRepository {
  Future<CentreUserPage> users(
    String centreId, {
    String search = '',
    UserListFilter filter = UserListFilter.all,
    int page = 1,
  });
  Future<List<Family>> families(String centreId);
  Future<List<CentreClass>> classes(String centreId);
  Future<FamilyChild> addChild(String centreId, AddChildRequest body);
  Future<void> linkParent(String centreId, String childId, String parentId);
  Future<void> removeParent(String centreId, String userId);
  Future<void> makeStaff(String centreId, String userId);
  Future<void> removeStaff(String centreId, String userId);
  Future<void> sendMessage(String centreId, SendMessageRequest body);
}

class ApiManageRepository implements ManageRepository {
  ApiManageRepository(this._dio);
  final Dio _dio;

  ManageClient get _api => ApiClient(_dio).manage;

  @override
  Future<CentreUserPage> users(
    String centreId, {
    String search = '',
    UserListFilter filter = UserListFilter.all,
    int page = 1,
  }) async {
    // Called by hand: the generated client sends the filter as a number,
    // but the words ("Staff") are easier to read in logs and tests
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/centres/${Uri.encodeComponent(centreId)}/users',
      queryParameters: {
        if (search.isNotEmpty) 'search': search,
        'filter': filter.apiWord,
        'page': page,
      },
    );
    return CentreUserPage.fromJson(response.data!);
  }

  @override
  Future<List<Family>> families(String centreId) =>
      _api.getApiV1CentresByCentreIdFamilies(centreId: centreId);

  @override
  Future<List<CentreClass>> classes(String centreId) =>
      _api.getApiV1CentresByCentreIdClasses(centreId: centreId);

  @override
  Future<FamilyChild> addChild(String centreId, AddChildRequest body) =>
      _api.postApiV1CentresByCentreIdChildren(centreId: centreId, body: body);

  @override
  Future<void> linkParent(String centreId, String childId, String parentId) =>
      _api.postApiV1CentresByCentreIdChildrenByChildIdParents(
        centreId: centreId,
        childId: childId,
        body: LinkParentRequest(parentUserId: parentId),
      );

  @override
  Future<void> removeParent(String centreId, String userId) =>
      _api.deleteApiV1CentresByCentreIdParentsByUserId(
        centreId: centreId,
        userId: userId,
      );

  @override
  Future<void> makeStaff(String centreId, String userId) =>
      _api.postApiV1CentresByCentreIdStaff(
        centreId: centreId,
        body: AddStaffRequest(userId: userId),
      );

  @override
  Future<void> removeStaff(String centreId, String userId) =>
      _api.deleteApiV1CentresByCentreIdStaffByUserId(
        centreId: centreId,
        userId: userId,
      );

  @override
  Future<void> sendMessage(String centreId, SendMessageRequest body) =>
      ApiClient(_dio).messages.postApiV1CentresByCentreIdMessages(
        centreId: centreId,
        body: body,
      );
}

@Riverpod(keepAlive: true)
ManageRepository manageRepository(Ref ref) =>
    ApiManageRepository(ref.watch(dioProvider));
