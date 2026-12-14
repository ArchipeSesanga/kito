import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// A square for the camera, with a white mark in each corner.
class ScanFrame extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const side = BorderSide(color: AppColors.white, width: 4);

    Widget corner(Alignment at) => Align(
      alignment: at,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border(
            top: at.y < 0 ? side : BorderSide.none,
            bottom: at.y > 0 ? side : BorderSide.none,
            left: at.x < 0 ? side : BorderSide.none,
            right: at.x > 0 ? side : BorderSide.none,
          ),
        ),
      ),
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(child: child),
            // Decoration only: touches go through to the camera
            IgnorePointer(
              child: Stack(
                children: [
                  corner(Alignment.topLeft),
                  corner(Alignment.topRight),
                  corner(Alignment.bottomLeft),
                  corner(Alignment.bottomRight),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
