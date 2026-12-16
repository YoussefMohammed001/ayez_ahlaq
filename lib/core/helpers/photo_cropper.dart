import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../routes/app_routes.dart';
import '../routes/route_paths.dart';
import 'photo_crop_args.dart';

class PhotoCropper {
  PhotoCropper._();

  static Future<XFile?> cropSquare(
    String sourcePath, {
    bool circleGuide = false,
  }) {
    final context = rootNavigatorKey.currentContext;
    if (context == null) return Future.value();
    return context.push<XFile>(
      Routes.photoCropScreen,
      extra: PhotoCropArgs(path: sourcePath, circleGuide: circleGuide),
    );
  }
}
