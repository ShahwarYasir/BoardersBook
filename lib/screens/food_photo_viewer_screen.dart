// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/food_place.dart';
import '../theme/app_colors.dart';
import '../widgets/food_image.dart';

class FoodPhotoViewerScreen extends StatelessWidget {
  final FoodPlace place;
  final String photoPath;

  const FoodPhotoViewerScreen({
    super.key,
    required this.place,
    required this.photoPath,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: FoodImage(
                  path: photoPath,
                  placeName: place.name,
                  category: place.category,
                  fit: BoxFit.contain,
                  width: MediaQuery.sizeOf(context).width,
                  height: MediaQuery.sizeOf(context).height,
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: 16,
            child: Semantics(
              button: true,
              label: 'Close photo viewer',
              child: Material(
                color: AppColors.white,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(LucideIcons.x, color: AppColors.navy),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
