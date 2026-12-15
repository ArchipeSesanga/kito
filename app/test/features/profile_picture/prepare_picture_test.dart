import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kito/Features/profile_picture/domain/prepare_picture.dart';

void main() {
  test('a photo becomes a small square JPEG without its location', () {
    final photo = img.Image(width: 1200, height: 800);
    photo.exif.gpsIfd['GPSLatitudeRef'] = img.IfdValueAscii('S');
    photo.exif.imageIfd['Model'] = img.IfdValueAscii('Test Phone');
    final original = img.encodeJpg(photo);
    // Make sure the original really has them
    expect(img.decodeJpgExif(original)!.imageIfd['Model'], isNotNull);

    final prepared = preparePicture(original)!;

    final result = img.decodeJpg(prepared)!;
    expect((result.width, result.height), (pictureSize, pictureSize));
    final exif = img.decodeJpgExif(prepared);
    expect(exif == null || exif.isEmpty, isTrue);
    expect(prepared.length, lessThan(original.length + 1024 * 100));
  });

  test('a PNG also becomes a JPEG', () {
    final png = img.encodePng(img.Image(width: 50, height: 90));

    expect(img.JpegDecoder().isValidFile(preparePicture(png)!), isTrue);
  });

  test('something that is not a picture is refused', () {
    expect(preparePicture(Uint8List.fromList([1, 2, 3])), isNull);
    expect(preparePicture(Uint8List(0)), isNull);
  });
}
