import 'dart:io';
import 'dart:typed_data';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/helpers/photo_crop_args.dart';
import '../../../core/helpers/photo_encoder.dart';
import '../../../core/theme/light_colors.dart';
import '../../../generated/l10n.dart';
import 'photo_crop_actions.dart';
import 'photo_crop_header.dart';

class PhotoCropScreen extends StatefulWidget {
  final PhotoCropArgs args;

  const PhotoCropScreen({super.key, required this.args});

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  final _controller = CropController();
  late final Future<Uint8List> _bytes = File(widget.args.path).readAsBytes();
  bool _busy = false;

  void _submit() {
    if (_busy) return;
    setState(() => _busy = true);
    _controller.crop();
  }

  Future<void> _onCropped(CropResult result) async {
    if (result is! CropSuccess) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    final file = await PhotoEncoder.saveAsJpeg(result.croppedImage);
    if (mounted) context.pop(file);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppLightColors.background,
      body: SafeArea(
        child: Column(
          children: [
            PhotoCropHeader(onClose: _busy ? null : () => context.pop()),
            Expanded(child: _buildCrop()),
            PhotoCropActions(
              hint: widget.args.circleGuide
                  ? S().cropPhotoCircleHint
                  : S().cropPhotoHint,
              busy: _busy,
              onDone: _submit,
              onCancel: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCrop() {
    return FutureBuilder<Uint8List>(
      future: _bytes,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Crop(
            image: bytes,
            controller: _controller,
            onCropped: _onCropped,
            aspectRatio: 1,
            initialRectBuilder: InitialRectBuilder.withSizeAndRatio(
              size: 0.9,
              aspectRatio: 1,
            ),
            withCircleUi: widget.args.circleGuide,
            baseColor: AppLightColors.sand100,
            maskColor: AppLightColors.background.withValues(alpha: 0.78),
            radius: widget.args.circleGuide ? 0 : 18.r,
            cornerDotBuilder: (size, edgeAlignment) =>
                const DotControl(color: AppLightColors.brass500, padding: 10),
            progressIndicator: const CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}
