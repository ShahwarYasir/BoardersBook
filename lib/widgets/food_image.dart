// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/food_place.dart';
import '../theme/app_colors.dart';
import 'food_category_icon.dart';

class FoodImage extends StatelessWidget {
  final String? path;
  final String placeName;
  final FoodCategory category;
  final BoxFit fit;
  final double? width;
  final double? height;

  const FoodImage({
    super.key,
    required this.path,
    required this.placeName,
    required this.category,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  Widget _fallback() => ColoredBox(
    color: AppColors.sky,
    child: Center(
      child: Icon(
        foodCategoryIconFor(category),
        size: 38,
        color: AppColors.navy,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final assetPath = path;
    final content = assetPath == null || assetPath.isEmpty
        ? _fallback()
        : LayoutBuilder(
            builder: (context, constraints) {
              final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
              final targetWidth = width != null && width!.isFinite
                  ? width!
                  : constraints.hasBoundedWidth
                  ? constraints.maxWidth
                  : MediaQuery.sizeOf(context).width;
              final cacheWidth = (targetWidth * dpr).round();
              return Image.asset(
                assetPath,
                fit: fit,
                width: width,
                height: height,
                cacheWidth: cacheWidth > 0 ? cacheWidth : null,
                frameBuilder: (context, child, frame, sync) {
                  if (sync || frame != null) return child;
                  return SizedBox(
                    width: width,
                    height: height,
                    child: _fallback(),
                  );
                },
                errorBuilder: (context, error, stackTrace) => _fallback(),
              );
            },
          );

    return Semantics(
      label: 'Photo of $placeName',
      image: true,
      child: ExcludeSemantics(
        child: SizedBox(width: width, height: height, child: content),
      ),
    );
  }
}
