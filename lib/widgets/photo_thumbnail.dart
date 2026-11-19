import 'package:flutter/material.dart';
import '../models/hostel_photo.dart';
import 'hostel_image.dart';

class PhotoThumbnail extends StatelessWidget {
  final HostelPhoto photo;
  final VoidCallback onTap;
  final double width;
  final double height;
  final double radius;

  const PhotoThumbnail({
    super.key,
    required this.photo,
    required this.onTap,
    this.width = 140,
    this.height = 104,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${photo.category.label} photo',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: width,
              height: height,
              child: HostelImage(
                path: photo.path,
                width: width,
                height: height,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
