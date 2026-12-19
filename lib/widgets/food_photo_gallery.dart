// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/food_place.dart';
import '../theme/app_colors.dart';
import 'food_image.dart';

class FoodPhotoGallery extends StatefulWidget {
  final FoodPlace place;
  final List<String> photos;
  final double height;

  const FoodPhotoGallery({
    super.key,
    required this.place,
    required this.photos,
    this.height = 260,
  });

  @override
  State<FoodPhotoGallery> createState() => _FoodPhotoGalleryState();
}

class _FoodPhotoGalleryState extends State<FoodPhotoGallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        children: [
          PageView.builder(
            key: const ValueKey('food-photo-gallery'),
            itemCount: widget.photos.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (context, index) => FoodImage(
              path: widget.photos[index],
              placeName: widget.place.name,
              category: widget.place.category,
              width: double.infinity,
              height: widget.height,
            ),
          ),
          if (widget.photos.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var index = 0; index < widget.photos.length; index++)
                    Container(
                      key: ValueKey('food-photo-dot-$index'),
                      width: index == _index ? 8 : 6,
                      height: index == _index ? 8 : 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: index == _index
                            ? AppColors.white
                            : AppColors.white.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
