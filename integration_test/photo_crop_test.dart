import 'dart:io';
import 'package:ayez_ahlaq/bootstrap.dart';
import 'package:ayez_ahlaq/core/cache/secure_storage/app_flutter_secure_storage.dart';
import 'package:ayez_ahlaq/core/helpers/photo_crop_args.dart';
import 'package:ayez_ahlaq/core/routes/app_routes.dart';
import 'package:ayez_ahlaq/core/routes/route_paths.dart';
import 'package:ayez_ahlaq/core/widgets/primary_cta_button.dart';
import 'package:ayez_ahlaq/env/flavor.dart';
import 'package:ayez_ahlaq/firebase_options_dev.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _wait(WidgetTester tester, [int seconds = 2]) async {
  for (var i = 0; i < seconds * 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

Future<String> _makePhoto() async {
  final image = img.Image(width: 3000, height: 2000);
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      image.setPixelRgb(
        x,
        y,
        (x * 255) ~/ image.width,
        (y * 255) ~/ image.height,
        140,
      );
    }
  }
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/crop_source.png');
  await file.writeAsBytes(img.encodePng(image));
  return file.path;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('crop screen square and circle', (tester) async {
    await appFlutterSecureStorage.deleteAll();
    await (await SharedPreferences.getInstance()).clear();
    await bootstrap(Flavor.dev, DefaultFirebaseOptions.currentPlatform);
    await _wait(tester, 3);
    await binding.convertFlutterSurfaceToImage();
    final path = await _makePhoto();

    for (final circle in [false, true]) {
      final result = routes.push<XFile>(
        Routes.photoCropScreen,
        extra: PhotoCropArgs(path: path, circleGuide: circle),
      );
      await _wait(tester, 4);
      debugPrint('CROP_SHOWN circle=$circle');
      await _wait(tester, 12);
      expect(find.text(S().cropPhotoTitle), findsOneWidget);

      final done = find.widgetWithText(PrimaryCtaButton, S().done);
      tester.widget<PrimaryCtaButton>(done).onPressed!();
      await _wait(tester, 6);
      final file = await result;
      expect(file, isNotNull);
      final decoded = img.decodeImage(await File(file!.path).readAsBytes())!;
      debugPrint(
        'CROP_RESULT circle=$circle ${file.path.split('.').last} ${decoded.width}x${decoded.height} ${await File(file.path).length()}B',
      );
      expect(file.path.endsWith('.jpg'), isTrue);
      expect(decoded.width, decoded.height);
      expect(decoded.width, lessThanOrEqualTo(1080));
    }
  });
}
