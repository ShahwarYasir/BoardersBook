// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';

class FoodEmptyReviewsCard extends StatelessWidget {
  final VoidCallback onWriteReview;

  const FoodEmptyReviewsCard({super.key, required this.onWriteReview});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(LucideIcons.star, size: 28, color: AppColors.teal),
          const SizedBox(height: 10),
          const Text(
            'No reviews yet.',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Be the first to review this place.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textSub,
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            button: true,
            label: 'Write a review',
            child: Material(
              color: AppColors.white.withValues(alpha: 0),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onWriteReview,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.navy, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'Write a review',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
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
