import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'helpers.dart';
import 'photo_cropper.dart';

const _pickMaxSide = 2048.0;

class AppImagePicker {
  AppImagePicker._();

  static final _picker = ImagePicker();

  static Future<List<File>> pickMultiple({
    int maxCount = 10,
    int maxSizeInMB = 5,
  }) async {
    return Helpers.pickLimitedImagesWithMaxSize(
      maxCount: maxCount,
      maxSizeInMB: maxSizeInMB,
    );
  }

  static Future<List<XFile>> pickLimitedXFiles({
    int maxCount = 3,
    int maxSizeInMB = 5,
    int imageQuality = 80,
  }) async {
    final result = await _picker.pickMultiImage(imageQuality: imageQuality);
    if (result.isEmpty) return [];

    final List<XFile> valid = [];
    for (final xfile in result) {
      if (valid.length >= maxCount) break;
      final bytes = await File(xfile.path).length();
      if (bytes / (1024 * 1024) <= maxSizeInMB) {
        valid.add(xfile);
      }
    }
    return valid;
  }

  static Future<XFile?> pickSingleXFile({int imageQuality = 80}) async {
    final file = await Helpers.getImageFromCameraOrDevice();
    if (file == null) return null;
    return XFile(file.path);
  }

  static Future<XFile?> pickSquarePhoto({bool circleGuide = false}) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _pickMaxSide,
      maxHeight: _pickMaxSide,
    );
    if (picked == null) return null;
    return PhotoCropper.cropSquare(picked.path, circleGuide: circleGuide);
  }
}
