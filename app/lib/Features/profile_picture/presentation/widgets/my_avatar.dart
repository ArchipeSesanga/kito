import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/profile_picture/providers/my_picture_provider.dart';
import 'package:kito/core/app_colors.dart';

/// The signed-in user's picture in a circle, or [placeholder] without one.
class MyAvatar extends ConsumerWidget {
  const new({super.key, required this.radius, required this.placeholder});

  final double radius;
  final Widget placeholder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final picture = ref.watch(myPictureProvider).value;

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.gatePurple,
      foregroundColor: AppColors.white,
      // Drawn over the placeholder, which stays if the picture can't be read
      foregroundImage: picture == null ? null : MemoryImage(picture),
      onForegroundImageError: picture == null ? null : (_, _) {},
      child: placeholder,
    );
  }
}
