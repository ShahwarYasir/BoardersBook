import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class RatingStars extends StatelessWidget {
  final int count;
  final double? rating;
  final double size;
  final double spacing;

  const RatingStars({
    super.key,
    this.count = 5,
    this.rating,
    this.size = 14,
    this.spacing = 2,
  });

  @override
  Widget build(BuildContext context) {
    if (rating == null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(count, (index) {
          return Padding(
            padding: EdgeInsets.only(right: index == count - 1 ? 0 : spacing),
            child: Icon(
              Icons.star,
              size: size,
              color: AppColors.marigold,
            ),
          );
        }),
      );
    }

    // Support halves or round to the nearest half
    final rounded = (rating! * 2).round() / 2.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final starValue = index + 1;
        Widget starWidget;

        if (starValue <= rounded) {
          starWidget = Icon(
            Icons.star,
            size: size,
            color: AppColors.marigold,
          );
        } else if (starValue - 0.5 == rounded) {
          starWidget = Stack(
            children: [
              Icon(
                Icons.star,
                size: size,
                color: AppColors.border,
              ),
              ClipRect(
                clipper: _HalfClipper(),
                child: Icon(
                  Icons.star,
                  size: size,
                  color: AppColors.marigold,
                ),
              ),
            ],
          );
        } else {
          starWidget = Icon(
            Icons.star,
            size: size,
            color: AppColors.border,
          );
        }

        return Padding(
          padding: EdgeInsets.only(right: index == count - 1 ? 0 : spacing),
          child: starWidget,
        );
      }),
    );
  }
}

class _HalfClipper extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width / 2, size.height);
  }

  @override
  bool shouldReclip(CustomClipper<Rect> oldClipper) => false;
}
