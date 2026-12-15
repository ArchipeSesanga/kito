import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kito/Features/profile_picture/domain/prepare_picture.dart';
import 'package:kito/Features/profile_picture/presentation/widgets/my_avatar.dart';
import 'package:kito/Features/profile_picture/providers/my_picture_provider.dart';
import 'package:kito/core/app_colors.dart';

/// Opens the camera or the gallery. A provider, so tests can use a fake.
final imagePickerProvider = Provider<ImagePicker>((ref) => ImagePicker());

enum _Choice { camera, gallery, remove }

/// My picture on the Account screen. Tap it to change or remove it.
class EditMyAvatar extends ConsumerStatefulWidget {
  const new({super.key, required this.placeholder});

  final Widget placeholder;

  @override
  ConsumerState<EditMyAvatar> createState() => _EditMyAvatarState();
}

class _EditMyAvatarState extends ConsumerState<EditMyAvatar> {
  bool _busy = false;

  Future<void> _edit() async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(myPictureProvider.notifier);
    final picker = ref.read(imagePickerProvider);
    void show(String message) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

    final choice = await _ask();
    if (choice == null || !mounted) return;

    setState(() => _busy = true);
    try {
      if (choice == _Choice.remove) return await controller.remove();

      final photo = await picker.pickImage(
        source: choice == _Choice.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        preferredCameraDevice: CameraDevice.front,
        // Smaller than the camera makes them, so preparing it is quick
        maxWidth: 1200,
        maxHeight: 1200,
        requestFullMetadata: false, // we don't need where it was taken
      );
      if (photo == null) return; // changed their mind

      // On another isolate, so the screen doesn't freeze
      final jpeg = await compute(preparePicture, await photo.readAsBytes());
      if (jpeg == null) return show('That picture could not be used.');
      await controller.change(jpeg);
    } catch (error) {
      debugPrint('Picture not changed: ${error.runtimeType}');
      show(
        'Your picture was not changed. Check that Kito may use your camera '
        'and photos.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<_Choice?> _ask() {
    final hasPicture = ref.read(myPictureProvider).value != null;

    return showModalBottomSheet<_Choice>(
      context: context,
      backgroundColor: AppColors.white,
      useRootNavigator: true, // above the bottom bar
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take a photo'),
                onTap: () => Navigator.pop(context, _Choice.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () => Navigator.pop(context, _Choice.gallery),
              ),
              if (hasPicture)
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  iconColor: AppColors.danger,
                  textColor: AppColors.danger,
                  title: const Text('Remove picture'),
                  onTap: () => Navigator.pop(context, _Choice.remove),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Change your picture',
      excludeSemantics: true,
      onTap: _edit,
      child: InkWell(
        onTap: _edit,
        customBorder: const CircleBorder(),
        child: Stack(
          children: [
            MyAvatar(radius: 40, placeholder: widget.placeholder),
            Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.night,
                foregroundColor: AppColors.white,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Icon(Icons.photo_camera, size: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
