import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StarRatingInput extends StatelessWidget {
  final String categoryName;
  final int? rating;
  final ValueChanged<int> onRatingChanged;

  const StarRatingInput({
    super.key,
    required this.categoryName,
    required this.rating,
    required this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    final currentRating = rating ?? 0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starNumber = index + 1;
        final isSelected = starNumber <= currentRating;

        return Semantics(
          label: '$categoryName, $starNumber of 5 stars',
          button: true,
          selected: isSelected,
          child: InkWell(
            onTap: () => onRatingChanged(starNumber),
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Icon(
                  Icons.star,
                  size: 30,
                  color: isSelected ? AppColors.marigold : AppColors.border,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
