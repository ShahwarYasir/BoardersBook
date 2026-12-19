// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/food_place.dart';
import '../repositories/food_photo_repository.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'food_image.dart';
import 'rating_pill.dart';
import 'tag_chip.dart';

class FoodCard extends StatelessWidget {
  final FoodPlace place;
  final VoidCallback onTap;

  const FoodCard({super.key, required this.place, required this.onTap});

  String get _accessibilityLabel {
    final price = place.startingPrice;
    final priceText = price == null ? 'Price not listed' : _priceLabel(price);
    final ratingText = place.reviewCount > 0
        ? '${place.ratingAverage?.toStringAsFixed(1) ?? 'No rating'}, ${place.reviewCount} reviews'
        : 'No reviews yet';
    return [
      place.name,
      place.displayCategoryLabel,
      place.area,
      if (place.priceLevel != null) place.priceLevel!.label,
      priceText,
      ratingText,
    ].join(', ');
  }

  String _priceLabel(int price) =>
      'From ${formatMoney(price)}${place.isSampleData ? ' (sample)' : ''}';

  @override
  Widget build(BuildContext context) {
    final startingPrice = place.startingPrice;

    return Semantics(
      button: true,
      label: _accessibilityLabel,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.10),
              offset: const Offset(0, 2),
              blurRadius: 12,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Material(
            color: AppColors.white.withValues(alpha: 0),
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 112,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: FutureBuilder<FoodPhotos>(
                            future: FoodPhotoRepository.instance.photosFor(
                              place.id,
                            ),
                            builder: (context, snapshot) => FoodImage(
                              path: snapshot.data?.photos.isNotEmpty == true
                                  ? snapshot.data!.photos.first
                                  : null,
                              placeName: place.name,
                              category: place.category,
                              width: double.infinity,
                              height: 112,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          bottom: 10,
                          child: place.reviewCount > 0
                              ? RatingPill(rating: place.ratingAverage ?? 0)
                              : Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  child: const Text(
                                    'No reviews yet',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSub,
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            TagChip(label: place.displayCategoryLabel),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.mapPin,
                                  size: 14,
                                  color: AppColors.textSub,
                                ),
                                const SizedBox(width: 4),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 220,
                                  ),
                                  child: Text(
                                    place.area,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSub,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (place.priceLevel != null || startingPrice != null)
                          Row(
                            children: [
                              if (place.priceLevel != null)
                                Expanded(
                                  child: Text(
                                    place.priceLevel!.label,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textSub,
                                    ),
                                  ),
                                ),
                              if (place.priceLevel != null &&
                                  startingPrice != null)
                                const SizedBox(width: 8),
                              if (startingPrice != null)
                                Flexible(
                                  child: Text(
                                    _priceLabel(startingPrice),
                                    textAlign: TextAlign.end,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
