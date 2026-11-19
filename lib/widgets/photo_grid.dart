import 'package:flutter/material.dart';
import '../models/hostel_photo.dart';
import '../theme/app_colors.dart';
import 'hostel_image.dart';

class PhotoGrid extends StatelessWidget {
  final List<HostelPhoto> photos;
  final ValueChanged<int> onPhotoTap;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;

  const PhotoGrid({
    super.key,
    required this.photos,
    required this.onPhotoTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    this.physics,
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding,
      physics: physics,
      shrinkWrap: shrinkWrap,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 4 / 3,
      ),
      itemCount: photos.length,
      itemBuilder: (context, index) {
        final photo = photos[index];

        return Semantics(
          button: true,
          label: '${photo.category.label} photo',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onPhotoTap(index),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    HostelImage(
                      path: photo.path,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E2A38).withValues(alpha: 0.60),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          photo.category.label,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
