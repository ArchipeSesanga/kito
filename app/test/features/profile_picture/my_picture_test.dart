import 'dart:async';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/profile_picture/data/picture_storage.dart';
import 'package:kito/Features/profile_picture/presentation/widgets/edit_my_avatar.dart';
import 'package:kito/Features/profile_picture/providers/my_picture_provider.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/fake_picture_storage.dart';
import '../../helpers/screen.dart';

/// Picks the same photo every time, without opening a camera.
class _FakePicker extends Fake implements ImagePicker {
  _FakePicker(this.photo);
  final Uint8List photo;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async => XFile.fromData(photo);
}

/// Remembers changes instead of saving them.
class _FakePicture extends MyPicture {
  _FakePicture(this.start);
  final Uint8List? start;
  final changes = <Uint8List?>[];

  @override
  Future<Uint8List?> build() async => start;
  @override
  Future<void> change(Uint8List jpeg) async => changes.add(jpeg);
  @override
  Future<void> remove() async => changes.add(null);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final first = Uint8List.fromList([1, 1, 1]);
  final second = Uint8List.fromList([2, 2, 2]);

  group('my picture', () {
    late AppDatabase db;
    late FakeAuthServices auth;
    late FakePictureStorage storage;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      auth = FakeAuthServices();
      storage = FakePictureStorage();
    });

    /// Starts the app, signed in, and waits for the picture.
    Future<ProviderContainer> start() async {
      final container = ProviderContainer.test(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          appDatabaseProvider.overrideWith((ref) => db),
          pictureStorageProvider.overrideWithValue(storage),
        ],
      );
      container.listen(myPictureProvider, (_, _) {});
      await container.read(myPictureProvider.future); // nobody yet
      auth.setSignedIn(true);
      await pumpEventQueue();
      await container.read(myPictureProvider.future);
      return container;
    }

    MyPicture controller(ProviderContainer c) =>
        c.read(myPictureProvider.notifier);
    Future<int> waiting() async =>
        (await db.select(db.outboxItems).get()).length;

    test('a new picture shows, is uploaded and leaves the outbox', () async {
      final container = await start();

      await controller(container).change(first);
      expect(container.read(myPictureProvider).value, first);
      await controller(container).uploadWaiting();

      expect(storage.files['uid-1'], first);
      expect(await waiting(), 0);
    });

    test('without signal it shows after a restart, then is sent', () async {
      storage.online = false;
      final before = await start();
      await controller(before).change(first);
      await controller(before).uploadWaiting();
      expect(await waiting(), 1);
      before.dispose();
      auth = FakeAuthServices();

      final after = await start();
      expect(after.read(myPictureProvider).value, first);
      expect(storage.files, isEmpty);

      storage.online = true;
      await controller(after).uploadWaiting();
      expect(storage.files['uid-1'], first);
      expect(await waiting(), 0);
    });

    test('changed again while uploading: the newest one wins', () async {
      final container = await start();
      storage.hold = Completer();
      await controller(container).change(first);
      await pumpEventQueue(); // the first upload is busy

      await controller(container).change(second);
      storage.hold!.complete();
      await controller(container).uploadWaiting();

      expect(storage.files['uid-1'], second);
      expect(await waiting(), 0);
    });

    test('removing it also removes it from Firebase', () async {
      final container = await start();
      await controller(container).change(first);
      await controller(container).uploadWaiting();

      await controller(container).remove();
      await controller(container).uploadWaiting();

      expect(container.read(myPictureProvider).value, isNull);
      expect(await db.select(db.profilePictures).get(), isEmpty);
      expect(storage.files, isEmpty);
    });

    test('on a new phone it is downloaded once, then kept', () async {
      storage.files['uid-1'] = first;
      final container = await start();
      expect(container.read(myPictureProvider).value, first);
      container.dispose();

      storage.online = false;
      auth = FakeAuthServices();
      final offline = await start();
      expect(offline.read(myPictureProvider).value, first);
    });

    test('after signing out there is no picture', () async {
      storage.files['uid-1'] = first;
      final container = await start();

      auth.setSignedIn(false);
      await pumpEventQueue();

      expect(await container.read(myPictureProvider.future), isNull);
    });
  });

  group('changing it on the Account screen', () {
    late _FakePicture controller;
    final photo = img.encodeJpg(img.Image(width: 60, height: 40));

    Future<void> openMenu(
      WidgetTester tester, {
      Uint8List? current,
      Uint8List? picked,
    }) async {
      controller = _FakePicture(current);
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            myPictureProvider.overrideWith(() => controller),
            imagePickerProvider.overrideWithValue(
              _FakePicker(picked ?? photo),
            ),
          ],
          child: const Scaffold(body: EditMyAvatar(placeholder: Text('T'))),
        ),
      );
      await tester.pump(); // lets the picture arrive
      await tester.tap(find.byType(EditMyAvatar));
      await tester.pumpAndSettle();
    }

    /// Picks from the gallery. Preparing the photo runs for real.
    Future<void> pick(WidgetTester tester) async {
      await tester.runAsync(() async {
        await tester.tap(find.text('Choose from gallery'));
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
    }

    testWidgets('without a picture there is nothing to remove', (tester) async {
      await openMenu(tester);

      expect(find.text('Take a photo'), findsOneWidget);
      expect(find.text('Remove picture'), findsNothing);
    });

    testWidgets('a chosen photo is prepared and saved', (tester) async {
      await openMenu(tester);
      await pick(tester);

      final saved = img.decodeJpg(controller.changes.single!)!;
      expect(saved.width, 400);
    });

    testWidgets('a file that is not a picture says so', (tester) async {
      await openMenu(tester, picked: first);
      await pick(tester);

      expect(find.text('That picture could not be used.'), findsOneWidget);
      expect(controller.changes, isEmpty);
    });

    testWidgets('Remove picture removes it', (tester) async {
      await openMenu(tester, current: photo);

      await tester.tap(find.text('Remove picture'));
      await tester.pumpAndSettle();

      expect(controller.changes, [null]);
    });
  });
}
