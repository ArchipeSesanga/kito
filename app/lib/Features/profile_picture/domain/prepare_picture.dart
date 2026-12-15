import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Width and height of a saved picture, in pixels.
const pictureSize = 400;

/// Turns a photo into a small square JPEG. Null if it isn't a picture.
///
/// Phones hide extra details in a photo, such as where it was taken. They are
/// removed here, so they never leave the phone.
Uint8List? preparePicture(Uint8List original) {
  try {
    final decoded = img.decodeImage(original);
    if (decoded == null) return null;

    // "This side up" is one of those hidden details, so turn the photo first
    final upright = img.bakeOrientation(decoded);
    final square = img.copyResizeCropSquare(upright, size: pictureSize);
    square.exif = img.ExifData();
    return img.encodeJpg(square, quality: 80);
  } catch (_) {
    return null; // a damaged file
  }
}
