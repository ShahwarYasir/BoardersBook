import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../data/favorites_store.dart';
import '../models/hostel.dart';
import '../models/hostel_photo.dart';
import '../repositories/hostel_photo_repository.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import 'hostel_image.dart';
import 'tag_chip.dart';

class HostelCard extends StatefulWidget {
  final Hostel hostel;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final HostelPhotoRepository? photoRepository;

  const HostelCard({
    super.key,
    required this.hostel,
    required this.onTap,
    required this.onFavoriteTap,
    this.photoRepository,
  });

  @override
  State<HostelCard> createState() => _HostelCardState();
}

class _HostelCardState extends State<HostelCard> {
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _loadPhoto();
  }

  @override
  void didUpdateWidget(covariant HostelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hostel.id != widget.hostel.id) {
      _photoPath = null;
      _loadPhoto();
    }
  }

  Future<void> _loadPhoto() async {
    final repo = widget.photoRepository ?? LocalAssetPhotoRepository.instance;
    final photos = await repo.photosFor(widget.hostel.id);
    if (!mounted) return;

    final building =
        photos.where((p) => p.category == PhotoCategory.building).firstOrNull;
    final nonMenu =
        photos.where((p) => p.category != PhotoCategory.menu).firstOrNull;
    final chosen = building ?? nonMenu;

    setState(() {
      _photoPath = chosen?.path;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hostel = widget.hostel;
    final startingRoom = hostel.startingRoom;

    final uniqueRoomTypes = <RoomType>[];
    for (final room in hostel.sortedRooms) {
      if (!uniqueRoomTypes.contains(room.type)) {
        uniqueRoomTypes.add(room.type);
      }
    }

    return Container(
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
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image area (128 tall)
                SizedBox(
                  height: 128,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_photoPath != null)
                        HostelImage(
                          path: _photoPath!,
                          fit: BoxFit.cover,
                          height: 128,
                        )
                      else
                        SvgPicture.asset(
                          'assets/images/room.svg',
                          fit: BoxFit.cover,
                        ),
                      // Top-right heart button (44x44 circle white at 92% opacity, 8px from edges)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Semantics(
                          button: true,
                          label: 'Save to favorites',
                          child: Material(
                            color: AppColors.white.withValues(alpha: 0.92),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: widget.onFavoriteTap,
                              child: SizedBox(
                                width: 44,
                                height: 44,
                                child: Center(
                                  child: ListenableBuilder(
                                    listenable: FavoritesStore.instance,
                                    builder: (context, _) {
                                      final fav = FavoritesStore.instance
                                          .isFavorite(widget.hostel.id);
                                      return Icon(
                                        fav
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        size: 22,
                                        color: fav
                                            ? AppColors.error
                                            : AppColors.navy,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Bottom-left rating pill (12px from left, 10px from bottom, radius 12, padding 4x10)
                      Positioned(
                        left: 12,
                        bottom: 10,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: hostel.reviewCount > 0
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      size: 14,
                                      color: AppColors.marigold,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      (hostel.ratingAverage ?? 0.0)
                                          .toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ],
                                )
                              : const Text(
                                  'No reviews',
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
                // Body
                Padding(
                  padding: const EdgeInsets.only(
                    top: 12,
                    left: 14,
                    right: 14,
                    bottom: 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hostel.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            LucideIcons.mapPin,
                            size: 14,
                            color: AppColors.textSub,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              hostel.locationLabel,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textSub,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (hostel.gender != null)
                                  TagChip(
                                    label: hostel.gender == Gender.boys
                                        ? 'Boys only'
                                        : hostel.gender == Gender.girls
                                            ? 'Girls only'
                                            : 'Mixed',
                                  ),
                                for (final type in uniqueRoomTypes)
                                  TagChip(label: type.shortLabel),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (startingRoom != null)
                            RichText(
                              text: TextSpan(
                                text: formatMoney(startingRoom.monthlyRent),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                                children: const [
                                  TextSpan(
                                    text: ' /month',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textSub,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            const Text(
                              'Rent not listed',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textSub,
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
    );
  }
}
