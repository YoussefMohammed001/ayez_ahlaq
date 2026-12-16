import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PhotoEncoder {
  PhotoEncoder._();

  static const maxSide = 1080;
  static const quality = 85;

  static Future<XFile> saveAsJpeg(Uint8List bytes) async {
    final encoded = await compute(_encode, bytes);
    final directory = await getTemporaryDirectory();
    final file = File(
      '${directory.path}/photo_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await file.writeAsBytes(encoded);
    return XFile(file.path);
  }

  static Uint8List _encode(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return bytes;
    final longest = decoded.width > decoded.height
        ? decoded.width
        : decoded.height;
    final resized = longest > maxSide
        ? img.copyResize(
            decoded,
            width: decoded.width >= decoded.height ? maxSide : null,
            height: decoded.height > decoded.width ? maxSide : null,
          )
        : decoded;
    return Uint8List.fromList(img.encodeJpg(resized, quality: quality));
  }
}
