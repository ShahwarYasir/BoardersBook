import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../repositories/community_photo_repository.dart';
import '../theme/app_colors.dart';

class HostelImage extends StatelessWidget {
  final String? path;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;

  const HostelImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final assetPath = path;
    if (assetPath == null || assetPath.isEmpty) {
      return SvgPicture.asset(
        'assets/images/room.svg',
        fit: fit,
        width: width,
        height: height,
      );
    }

    if (assetPath.startsWith(CommunityPhotoRepository.prefix)) {
      final bytes = CommunityPhotoRepository.bytesFor(assetPath);
      if (bytes != null) {
        return Image.memory(
          bytes,
          fit: fit,
          alignment: alignment,
          width: width,
          height: height,
          errorBuilder: (context, error, stackTrace) => SvgPicture.asset(
            'assets/images/room.svg',
            fit: fit,
            width: width,
            height: height,
          ),
        );
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
        final targetWidth = (width != null && width! > 0 && !width!.isInfinite)
            ? width!
            : (constraints.hasBoundedWidth && constraints.maxWidth > 0
                ? constraints.maxWidth
                : MediaQuery.of(context).size.width);
        final cacheWidth = (targetWidth * dpr).round();

        return Image.asset(
          assetPath,
          fit: fit,
          alignment: alignment,
          width: width,
          height: height,
          cacheWidth: cacheWidth > 0 ? cacheWidth : null,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded || frame != null) {
              return child;
            }
            return Container(
              width: width,
              height: height,
              color: AppColors.sky,
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return SvgPicture.asset(
              'assets/images/room.svg',
              fit: fit,
              width: width,
              height: height,
            );
          },
        );
      },
    );
  }
}
