import 'package:dio/dio.dart';
import 'package:kito/Features/manage/data/manage_repository.dart';
import 'package:kito/api/generated/api_client.dart';

CentreUser user(String id, String name, List<String> roles, [int kids = 0]) =>
    CentreUser(
      id: id,
      displayName: name,
      appId: name.split(' ').first.toLowerCase(),
      rolesHere: roles,
      childrenHere: kids,
    );

/// Stands in for the API. Filters and pages like the real one, and
/// remembers every change it was asked to make.
class FakeManageRepository implements ManageRepository {
  FakeManageRepository(this.all, {this.pageSize = 50});

  final List<CentreUser> all;
  final int pageSize;
  final calls = <String>[];
  final added = <AddChildRequest>[];
  final sent = <SendMessageRequest>[]; // every try, even a failed one

  /// Set to make every call fail as if there were no signal.
  bool offline = false;

  Future<void> _reach() async {
    if (offline) {
      throw DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      );
    }
  }

  @override
  Future<CentreUserPage> users(
    String centreId, {
    String search = '',
    UserListFilter filter = UserListFilter.all,
    int page = 1,
  }) async {
    await _reach();
    final staff = {'Practitioner', 'Admin'};
    final found = [
      for (final u in all)
        if (u.displayName.toLowerCase().contains(search.toLowerCase()) &&
            switch (filter) {
              UserListFilter.all => true,
              UserListFilter.parents => u.rolesHere.contains('Parent'),
              UserListFilter.staff => u.rolesHere.any(staff.contains),
              UserListFilter.notLinked => u.rolesHere.isEmpty,
            })
          u,
    ];
    final start = (page - 1) * pageSize;
    return CentreUserPage(
      users: found.skip(start).take(pageSize).toList(),
      page: page,
      hasMore: found.length > start + pageSize,
    );
  }

  @override
  Future<List<Family>> families(String centreId) async {
    await _reach();
    return const [
      Family(
        parentId: 'u1',
        displayName: 'Thandi Nkosi',
        appId: 'thandi',
        children: [
          FamilyChild(
            id: 'k1',
            firstName: 'Lesedi',
            lastName: 'Nkosi',
            classGroupId: 'g1',
            className: 'Sunflowers',
          ),
        ],
      ),
    ];
  }

  @override
  Future<List<CentreClass>> classes(String centreId) async {
    await _reach();
    return const [CentreClass(id: 'g1', name: 'Sunflowers')];
  }

  @override
  Future<FamilyChild> addChild(String centreId, AddChildRequest body) async {
    await _reach();
    added.add(body);
    return FamilyChild(
      id: body.id,
      firstName: body.firstName,
      lastName: body.lastName,
      classGroupId: body.classGroupId,
      className: 'Sunflowers',
    );
  }

  @override
  Future<void> linkParent(String centreId, String childId, String parentId) =>
      _reach().then((_) => calls.add('linkParent $childId $parentId'));

  @override
  Future<void> removeParent(String centreId, String userId) =>
      _reach().then((_) => calls.add('removeParent $userId'));

  @override
  Future<void> makeStaff(String centreId, String userId) =>
      _reach().then((_) => calls.add('makeStaff $userId'));

  @override
  Future<void> removeStaff(String centreId, String userId) =>
      _reach().then((_) => calls.add('removeStaff $userId'));

  @override
  Future<void> sendMessage(String centreId, SendMessageRequest body) {
    sent.add(body);
    return _reach();
  }
}
