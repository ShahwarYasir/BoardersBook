// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/food_store.dart';
import '../models/food_place.dart';
import '../repositories/food_photo_repository.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/food_category_icon.dart';
import '../widgets/food_empty_reviews_card.dart';
import '../widgets/food_image.dart';
import '../widgets/food_menu_row.dart';
import '../widgets/food_photo_gallery.dart';
import '../widgets/food_review_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/rating_bar.dart';
import '../widgets/rating_stars.dart';
import '../widgets/section_title.dart';
import '../widgets/tag_chip.dart';
import 'food_photo_viewer_screen.dart';
import 'write_food_review_screen.dart';

class FoodDetailScreen extends StatelessWidget {
  final String placeId;
  @visibleForTesting
  final FoodPlace? placeOverride;

  const FoodDetailScreen({
    super.key,
    required this.placeId,
    this.placeOverride,
  });

  Future<void> _openReview(BuildContext context) async {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WriteFoodReviewScreen(
          placeId: placeId,
          reviewerName: FoodStore.reviewerNameResolver?.call(),
        ),
      ),
    );
    return;
  }

  Widget _backButton(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: Material(
        color: AppColors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Navigator.of(context).maybePop(),
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Icon(
                LucideIcons.arrowLeft,
                size: 22,
                color: AppColors.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _notAvailable(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: AppBar(
        leading: _backButton(context),
        title: const SizedBox.shrink(),
      ),
      body: const Center(
        child: Text(
          'This place is not available',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.textSub,
          ),
        ),
      ),
    );
  }

  Widget _ratingSummary(FoodPlace place) {
    final average = place.ratingAverage ?? 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  average.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                RatingStars(rating: average, size: 12, spacing: 2),
                const SizedBox(height: 4),
                Text(
                  '${place.reviewCount} ${place.reviewCount == 1 ? 'review' : 'reviews'}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSub,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              children: [
                for (
                  int index = 0;
                  index < place.ratingBreakdown.length;
                  index++
                ) ...[
                  if (index > 0) const SizedBox(height: 9),
                  RatingBar(
                    label: place.ratingBreakdown[index].label,
                    score: place.ratingBreakdown[index].score,
                    fraction: place.ratingBreakdown[index].fraction,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _details(FoodPlace place, FoodPhotos photos, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 236),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.beige,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.only(
          top: 22,
          left: 20,
          right: 20,
          bottom: 110,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              place.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TagChip(label: place.displayCategoryLabel),
                if (place.priceLevel != null)
                  TagChip(label: place.priceLevel!.label),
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
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: Text(
                        place.area,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSub,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              place.openingHours ?? 'Hours not listed',
              style: const TextStyle(fontSize: 14, color: AppColors.textSub),
            ),
            if (place.description.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                place.description,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.textSub,
                ),
              ),
            ],
            if (place.reviewCount > 0) ...[
              const SizedBox(height: 24),
              const SectionTitle(title: 'Ratings'),
              const SizedBox(height: 12),
              _ratingSummary(place),
            ],
            const SizedBox(height: 24),
            const SectionTitle(title: 'Menu'),
            const SizedBox(height: 12),
            if (photos.menuPhotos.isNotEmpty) ...[
              const SectionTitle(title: 'Menu photo'),
              const SizedBox(height: 10),
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: photos.menuPhotos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) => Semantics(
                    button: true,
                    label: 'Open menu photo ${index + 1}',
                    child: GestureDetector(
                      key: ValueKey('food-menu-photo-$index'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => FoodPhotoViewerScreen(
                            place: place,
                            photoPath: photos.menuPhotos[index],
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: FoodImage(
                          path: photos.menuPhotos[index],
                          placeName: place.name,
                          category: place.category,
                          width: 176,
                          height: 112,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            if (place.menu.isEmpty)
              const Text(
                'Menu not added yet',
                style: TextStyle(fontSize: 14, color: AppColors.textSub),
              )
            else ...[
              if (place.isSampleData) ...[
                const Text(
                  'Sample menu. Prices are not verified.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSub),
                ),
                const SizedBox(height: 10),
              ],
              for (int index = 0; index < place.menu.length; index++) ...[
                if (index > 0) const SizedBox(height: 10),
                FoodMenuRow(item: place.menu[index]),
              ],
            ],
            const SizedBox(height: 24),
            const SectionTitle(title: 'Reviews'),
            const SizedBox(height: 12),
            if (place.reviews.isEmpty)
              FoodEmptyReviewsCard(onWriteReview: () => _openReview(context))
            else
              for (int index = 0; index < place.reviews.length; index++) ...[
                if (index > 0) const SizedBox(height: 10),
                FoodReviewCard(review: place.reviews[index]),
              ],
          ],
        ),
      ),
    );
  }

  Widget _header(FoodPlace place, FoodPhotos photos) {
    if (photos.photos.isNotEmpty) {
      return FoodPhotoGallery(place: place, photos: photos.photos);
    }
    return SizedBox(
      height: 260,
      width: double.infinity,
      child: ColoredBox(
        color: AppColors.sky,
        child: Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: AppColors.navy,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              foodCategoryIconFor(place.category),
              size: 40,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(FoodPlace place, BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        height: 84,
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: place.startingPrice == null
                  ? const SizedBox.shrink()
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Starting from',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSub,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          formatMoney(place.startingPrice!),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
            ),
            const SizedBox(width: 12),
            PrimaryButton(
              key: const ValueKey('write-food-review-bottom'),
              label: 'Write a review',
              width: 160,
              height: 48,
              radius: 16,
              onPressed: () => _openReview(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FoodStore.instance,
      builder: (context, _) {
        final place = placeOverride ?? FoodStore.instance.placeById(placeId);
        if (place == null || place.id != placeId) return _notAvailable(context);

        return FutureBuilder<FoodPhotos>(
          future: FoodPhotoRepository.instance.photosFor(place.id),
          builder: (context, snapshot) {
            final photos = snapshot.data ?? const FoodPhotos();
            final topPadding = MediaQuery.of(context).padding.top;
            return Scaffold(
              backgroundColor: AppColors.beige,
              body: Stack(
                children: [
                  Positioned.fill(
                    child: SingleChildScrollView(
                      child: Stack(
                        children: [
                          _header(place, photos),
                          _details(place, photos, context),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: topPadding > 0 ? topPadding + 8 : 16,
                    left: 16,
                    child: _backButton(context),
                  ),
                  _bottomBar(place, context),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
