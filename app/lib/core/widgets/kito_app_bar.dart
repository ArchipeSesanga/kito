import 'package:flutter/material.dart';
import 'package:kito/Features/profile_picture/presentation/widgets/my_avatar.dart';
import 'package:kito/core/app_colors.dart';

/// The top bar of every signed-in screen: Kito logo and the user's avatar.
/// A back arrow appears by itself when there is a screen to go back to.
class KitoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const new({super.key});

  static const double _height = 72;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.night,
      foregroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: _height,
      centerTitle: false,
      // This logo's background is the same colour as the bar
      title: Image.asset(
        'assets/kitoLogo/colour/kito-horizontal-reversed.png',
        height: 40,
        semanticLabel: 'Kito',
      ),
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 16),
          child: MyAvatar(radius: 20, placeholder: Icon(Icons.person)),
        ),
      ],
    );
  }
}
