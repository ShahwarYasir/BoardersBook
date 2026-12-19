import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../data/favorites_store.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import '../models/hostel.dart';
import '../models/hostel_photo.dart';
import '../repositories/community_photo_repository.dart';
import '../repositories/hostel_photo_repository.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../utils/share_helper.dart';
import '../widgets/empty_reviews_card.dart';
import '../widgets/facility_chip.dart';
import '../widgets/hostel_image.dart';
import '../widgets/menu_card.dart';
import '../widgets/photo_chip_row.dart';
import '../widgets/photo_thumbnail.dart';
import '../widgets/primary_button.dart';
import 'package:provider/provider.dart';
import '../data/review_store.dart';
import 'write_review_screen.dart';
import '../widgets/rating_bar.dart';
import '../widgets/rating_stars.dart';
import '../widgets/review_card.dart';
import '../widgets/room_row.dart';
import '../widgets/section_title.dart';
import '../widgets/tag_chip.dart';
import 'hostel_gallery_screen.dart';
import 'photo_viewer_screen.dart';

class HostelDetailScreen extends StatefulWidget {
  final String hostelId;
  final HostelPhotoRepository? photoRepository;

  const HostelDetailScreen({
    super.key,
    required this.hostelId,
    this.photoRepository,
  });

  @override
  State<HostelDetailScreen> createState() => _HostelDetailScreenState();
}

class _HostelDetailScreenState extends State<HostelDetailScreen> {
  late final HostelPhotoRepository _repo;
  List<HostelPhoto> _allPhotos = [];
  int _headerPageIndex = 0;
  int _selectedPhotoChipIndex = 0;

  @override
  void initState() {
    super.initState();
    _repo = widget.photoRepository ?? LocalAssetPhotoRepository.instance;
    _loadPhotos();
  }

  @override
  void didUpdateWidget(covariant HostelDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hostelId != widget.hostelId) {
      _loadPhotos();
    }
  }

  Future<void> _loadPhotos() async {
    final photos = await _repo.photosFor(widget.hostelId);
    if (!mounted) return;
    setState(() {
      _allPhotos = photos;
    });

    // User-added photos arrive a moment later, without delaying the rest.
    final community =
        await CommunityPhotoRepository.instance.photosFor(widget.hostelId);
    if (!mounted || community.isEmpty) return;
    setState(() {
      _allPhotos = [...photos, ...community];
    });
  }

  Future<void> _openWriteReview(Hostel hostel) async {
    if (AuthService.instance.isLoggedIn) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => WriteReviewScreen(hostel: hostel)),
      );
      return;
    }
    final goLogin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log in to review'),
        content: const Text(
          'Only logged-in boarders can write reviews. It keeps reviews honest.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Not now'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Log in'),
          ),
        ],
      ),
    );
    if (goLogin == true && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  void _showStubSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  PhotoCategory _mapRoomTypeToPhotoCategory(RoomType type) {
    switch (type) {
      case RoomType.single:
        return PhotoCategory.single;
      case RoomType.bi:
        return PhotoCategory.bi;
      case RoomType.tri:
        return PhotoCategory.tri;
      case RoomType.fourSeater:
        return PhotoCategory.fourSeater;
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ReviewStore>();
    final hostel = store.hostelById(widget.hostelId);
    if (hostel == null) {
      return const Scaffold(
        body: Center(child: Text('Hostel not found')),
      );
    }
    final topPadding = MediaQuery.of(context).padding.top;

    final headerPhotos =
        _allPhotos.where((p) => p.category != PhotoCategory.menu).toList();
    final menuPhotos =
        _allPhotos.where((p) => p.category == PhotoCategory.menu).toList();

    // Unique non-menu categories that exist, in display order
    final nonMenuCategories = <PhotoCategory>[];
    for (final cat in PhotoCategory.values) {
      if (cat != PhotoCategory.menu &&
          _allPhotos.any((p) => p.category == cat)) {
        nonMenuCategories.add(cat);
      }
    }

    final selectedThumbnailCategory = nonMenuCategories.isNotEmpty
        ? nonMenuCategories[_selectedPhotoChipIndex.clamp(
            0, nonMenuCategories.length - 1)]
        : null;

    final selectedCategoryPhotos = selectedThumbnailCategory != null
        ? _allPhotos
            .where((p) => p.category == selectedThumbnailCategory)
            .toList()
        : <HostelPhoto>[];

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: Stack(
        children: [
          // Main scrollable content
          Positioned.fill(
            child: SingleChildScrollView(
              child: Stack(
                children: [
                  // Header image area (260 tall, behind status bar)
                  SizedBox(
                    height: 260,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (headerPhotos.isNotEmpty)
                          PageView.builder(
                            itemCount: headerPhotos.length,
                            onPageChanged: (index) {
                              setState(() {
                                _headerPageIndex = index;
                              });
                            },
                            itemBuilder: (context, index) {
                              final photo = headerPhotos[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => PhotoViewerScreen(
                                        photos: headerPhotos,
                                        initialIndex: index,
                                      ),
                                    ),
                                  );
                                },
                                child: HostelImage(
                                  path: photo.path,
                                  fit: BoxFit.cover,
                                ),
                              );
                            },
                          )
                        else
                          SvgPicture.asset(
                            'assets/images/room.svg',
                            fit: BoxFit.cover,
                          ),

                        // Page dots when 5 photos or fewer (and > 1)
                        if (headerPhotos.isNotEmpty &&
                            headerPhotos.length <= 5 &&
                            headerPhotos.length > 1)
                          Positioned(
                            bottom: 40,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(
                                  headerPhotos.length,
                                  (index) {
                                    final isActive = index == _headerPageIndex;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 3),
                                      child: Container(
                                        width: isActive ? 20 : 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: isActive
                                              ? AppColors.white
                                              : AppColors.white
                                                  .withValues(alpha: 0.70),
                                          borderRadius:
                                              BorderRadius.circular(3),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),

                        // Bottom right "All photos (N)" pill
                        if (headerPhotos.isNotEmpty)
                          Positioned(
                            right: 16,
                            bottom: 34,
                            child: Semantics(
                              button: true,
                              label: 'View all photos',
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => HostelGalleryScreen(
                                          hostel: hostel,
                                        ),
                                      ),
                                    );
                                  },
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 44,
                                      minWidth: 44,
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1E2A38)
                                            .withValues(alpha: 0.75),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      alignment: Alignment.center,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            LucideIcons.layoutGrid,
                                            size: 14,
                                            color: AppColors.white,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'All photos (${headerPhotos.length})',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Content sheet overlapping by 24px (starts at 260 - 24 = 236)
                  Padding(
                    padding: const EdgeInsets.only(top: 236),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: AppColors.beige,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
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
                          // 1. Title Block
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hostel.name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    LucideIcons.mapPin,
                                    size: 15,
                                    color: AppColors.textSub,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      hostel.locationLabel,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textSub,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              if (hostel.reviewCount > 0)
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      size: 16,
                                      color: AppColors.marigold,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      (hostel.ratingAverage ?? 0.0)
                                          .toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.text,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '(${hostel.reviewCount} reviews)',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textSub,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                const Text(
                                  'No reviews yet',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textSub,
                                  ),
                                ),
                              if (hostel.description != null &&
                                  hostel.description!.trim().isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  hostel.description!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    height: 1.5,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textSub,
                                  ),
                                ),
                              ],
                              if (hostel.gender != null) ...[
                                const SizedBox(height: 8),
                                TagChip(
                                  label: hostel.gender == Gender.boys
                                      ? 'Boys only'
                                      : hostel.gender == Gender.girls
                                          ? 'Girls only'
                                          : 'Mixed',
                                ),
                              ],
                            ],
                          ),

                          // 2. Rooms and rent (hide when no rooms)
                          if (hostel.sortedRooms.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            const SectionTitle(title: 'Rooms and rent'),
                            const SizedBox(height: 12),
                            for (int i = 0;
                                i < hostel.sortedRooms.length;
                                i++) ...[
                              if (i > 0) const SizedBox(height: 10),
                              Builder(
                                builder: (context) {
                                  final room = hostel.sortedRooms[i];
                                  final cat =
                                      _mapRoomTypeToPhotoCategory(room.type);
                                  final hasPhotos = _allPhotos
                                      .any((p) => p.category == cat);

                                  return RoomRow(
                                    room: room,
                                    hasPhotos: hasPhotos,
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => HostelGalleryScreen(
                                            hostel: hostel,
                                            initialCategory: cat,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                          ],

                          // 3. Facilities (hide when no amenities)
                          if (hostel.amenities.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            const SectionTitle(title: 'Facilities'),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: hostel.amenities
                                  .map((label) => FacilityChip(label: label))
                                  .toList(),
                            ),
                          ],

                          // 4. Photos (hide when no photos besides menu)
                          if (nonMenuCategories.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            const SectionTitle(title: 'Photos'),
                            const SizedBox(height: 12),
                            // Chip row of existing non-menu categories with counts
                            PhotoChipRow(
                              padding: EdgeInsets.zero,
                              items: nonMenuCategories.map((cat) {
                                final count = _allPhotos
                                    .where((p) => p.category == cat)
                                    .length;
                                return PhotoChipItem(
                                  label: '${cat.label} ($count)',
                                  category: cat,
                                );
                              }).toList(),
                              selectedIndex: _selectedPhotoChipIndex.clamp(
                                0,
                                nonMenuCategories.length - 1,
                              ),
                              onSelected: (index) {
                                setState(() {
                                  _selectedPhotoChipIndex = index;
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            // Thumbnails row (140x104, radius 14, gap 8)
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: List.generate(
                                  selectedCategoryPhotos.length,
                                  (index) {
                                    final photo = selectedCategoryPhotos[index];
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        right: index ==
                                                selectedCategoryPhotos.length -
                                                    1
                                            ? 0
                                            : 8,
                                      ),
                                      child: PhotoThumbnail(
                                        photo: photo,
                                        width: 140,
                                        height: 104,
                                        radius: 14,
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) => PhotoViewerScreen(
                                                photos: selectedCategoryPhotos,
                                                initialIndex: index,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],

                          // 5. Mess menu (only if a menu photo exists)
                          if (menuPhotos.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            const SectionTitle(title: 'Mess menu'),
                            const SizedBox(height: 12),
                            MenuCard(
                              photo: menuPhotos.first,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => PhotoViewerScreen(
                                      photos: menuPhotos,
                                      initialIndex: 0,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],

                          // 6. Ratings & Reviews
                          const SizedBox(height: 24),
                          const SectionTitle(title: 'Ratings'),
                          const SizedBox(height: 12),
                          if (hostel.reviewCount == 0)
                            EmptyReviewsCard(
                              onWriteReview: () =>
                                  _openWriteReview(hostel),
                            )
                          else ...[
                            Container(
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          (hostel.ratingAverage ?? 0.0)
                                              .toStringAsFixed(1),
                                          style: const TextStyle(
                                            fontSize: 40,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.navy,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const RatingStars(
                                          count: 5,
                                          size: 12,
                                          spacing: 2,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${hostel.reviewCount} reviews',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w400,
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
                                        for (int i = 0;
                                            i < hostel.ratingBreakdown.length;
                                            i++) ...[
                                          if (i > 0)
                                            const SizedBox(height: 9),
                                          RatingBar(
                                            label:
                                                hostel.ratingBreakdown[i].label,
                                            score:
                                                hostel.ratingBreakdown[i].score,
                                            fraction: hostel
                                                .ratingBreakdown[i].fraction,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            const SectionTitle(title: 'Reviews'),
                            const SizedBox(height: 12),
                            for (int i = 0;
                                i < hostel.reviews.length;
                                i++) ...[
                              if (i > 0) const SizedBox(height: 10),
                              ReviewCard(review: hostel.reviews[i]),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Overlaid Top Bar (Back, Heart, Share buttons)
          Positioned(
            top: topPadding > 0 ? topPadding + 8 : 16,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Back button (44x44 white circle, 22px text-color icon)
                Semantics(
                  button: true,
                  label: 'Back',
                  child: Material(
                    color: AppColors.white,
                    shape: const CircleBorder(),
                    elevation: 0,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Center(
                          child: Icon(
                            LucideIcons.chevronLeft,
                            size: 22,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Right buttons (Heart & Share, gap 10)
                Row(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Save to favorites',
                      child: Material(
                        color: AppColors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () async {
                            final msg = await FavoritesStore.instance
                                .toggle(widget.hostelId);
                            if (mounted) _showStubSnackBar(msg);
                          },
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: ListenableBuilder(
                                listenable: FavoritesStore.instance,
                                builder: (context, _) {
                                  final fav = FavoritesStore.instance
                                      .isFavorite(widget.hostelId);
                                  return Icon(
                                    fav
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    size: 22,
                                    color: fav
                                        ? AppColors.error
                                        : AppColors.text,
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Semantics(
                      button: true,
                      label: 'Share',
                      child: Material(
                        color: AppColors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () async {
                            final h =
                                ReviewStore.instance.hostelById(widget.hostelId);
                            if (h == null) return;
                            final msg = await shareHostel(h);
                            if (msg != null && mounted) _showStubSnackBar(msg);
                          },
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Center(
                              child: Icon(
                                LucideIcons.share2,
                                size: 22,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Fixed bottom bar (84 tall, white, 1px top border, padding 14x20)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 84,
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 14,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (hostel.startingRoom != null) ...[
                          const Text(
                            'Starting from',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSub,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            formatMoney(hostel.startingRoom!.monthlyRent),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ] else
                          const Text(
                            'Rent not listed',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSub,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  PrimaryButton(
                    label: 'Write a review',
                    width: 160,
                    height: 48,
                    radius: 16,
                    onPressed: () => _openWriteReview(hostel),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
