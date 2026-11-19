import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'star_rating_input.dart';

class RatingInputRow extends StatelessWidget {
  final String title;
  final String hint;
  final int? rating;
  final ValueChanged<int> onRatingChanged;

  const RatingInputRow({
    super.key,
    required this.title,
    required this.hint,
    required this.rating,
    required this.onRatingChanged,
  });

  String _getRatingText(int? val) {
    if (val == null) return 'Tap to rate';
    String label;
    switch (val) {
      case 1:
        label = 'Poor';
        break;
      case 2:
        label = 'Fair';
        break;
      case 3:
        label = 'Good';
        break;
      case 4:
        label = 'Very good';
        break;
      case 5:
        label = 'Excellent';
        break;
      default:
        label = '';
    }
    return '$val / 5 · $label';
  }

  @override
  Widget build(BuildContext context) {
    final hasRating = rating != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          hint,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.textSub,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            StarRatingInput(
              categoryName: title,
              rating: rating,
              onRatingChanged: onRatingChanged,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                _getRatingText(rating),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: hasRating ? FontWeight.w600 : FontWeight.w400,
                  color: hasRating ? AppColors.text : AppColors.textSub,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
