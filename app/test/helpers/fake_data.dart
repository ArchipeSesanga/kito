import 'package:kito/Features/register/providers/sync_controller.dart';
import 'package:kito/api/generated/me/models/me_response.dart';
import 'package:kito/api/generated/me/models/my_child.dart';
import 'package:kito/api/generated/me/models/my_membership.dart';
import 'package:kito/core/db/app_database.dart';

const teacherAt = MyMembership(
  centreId: 'c1',
  centreName: 'Little Stars',
  role: 'Practitioner',
);
const parentAt = MyMembership(
  centreId: 'c2',
  centreName: 'Happy Feet',
  role: 'Parent',
);

MeResponse me(List<MyMembership> memberships) => MeResponse(
  id: '1',
  displayName: 'Thandi Nkosi',
  appId: 'thandi1',
  memberships: memberships,
  children: const [MyChild(id: 'k1', firstName: 'Lesedi', centreId: 'c2')],
  collectors: const [],
);

CachedChild child(String id, String name, String status, [DateTime? at]) =>
    CachedChild(
      id: id,
      centreId: 'c1',
      firstName: name,
      lastName: 'Test',
      classGroupId: 'g1',
      className: 'Sunflowers',
      todayStatus: status,
      lastEventAt: at,
    );

/// Remembers which centres were synced instead of calling the API.
class FakeSync extends SyncController {
  final synced = <String>[];

  @override
  Future<void> sync(String centreId) async => synced.add(centreId);
}
