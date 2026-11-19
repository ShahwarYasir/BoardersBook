import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/hostel.dart';
import '../models/hostel_photo.dart';
import '../repositories/hostel_photo_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/photo_chip_row.dart';
import '../widgets/photo_grid.dart';
import 'photo_viewer_screen.dart';

class HostelGalleryScreen extends StatefulWidget {
  final Hostel hostel;
  final PhotoCategory? initialCategory;
  final HostelPhotoRepository? photoRepository;

  const HostelGalleryScreen({
    super.key,
    required this.hostel,
    this.initialCategory,
    this.photoRepository,
  });

  @override
  State<HostelGalleryScreen> createState() => _HostelGalleryScreenState();
}

class _HostelGalleryScreenState extends State<HostelGalleryScreen> {
  late final HostelPhotoRepository _repo;
  List<HostelPhoto> _allPhotos = [];
  bool _isLoading = true;
  int _selectedChipIndex = 0;
  List<PhotoChipItem> _chipItems = [];

  @override
  void initState() {
    super.initState();
    _repo = widget.photoRepository ?? LocalAssetPhotoRepository.instance;
    _loadPhotos();
  }

  @override
  void didUpdateWidget(covariant HostelGalleryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hostel.id != widget.hostel.id) {
      setState(() {
        _isLoading = true;
      });
      _loadPhotos();
    }
  }

  Future<void> _loadPhotos() async {
    final photos = await _repo.photosFor(widget.hostel.id);
    if (!mounted) return;

    final nonMenuPhotos =
        photos.where((p) => p.category != PhotoCategory.menu).toList();

    // Find all categories that exist in photos in display order
    final existingCategories = <PhotoCategory>[];
    for (final cat in PhotoCategory.values) {
      if (photos.any((p) => p.category == cat)) {
        existingCategories.add(cat);
      }
    }

    final items = <PhotoChipItem>[
      PhotoChipItem(
        label: 'All (${nonMenuPhotos.length})',
        category: null,
      ),
      for (final cat in existingCategories)
        PhotoChipItem(
          label: '${cat.label} (${photos.where((p) => p.category == cat).length})',
          category: cat,
        ),
    ];

    int initialIndex = 0;
    if (widget.initialCategory != null) {
      final found = items.indexWhere((it) => it.category == widget.initialCategory);
      if (found != -1) {
        initialIndex = found;
      }
    }

    setState(() {
      _allPhotos = photos;
      _chipItems = items;
      _selectedChipIndex = initialIndex;
      _isLoading = false;
    });
  }

  List<HostelPhoto> _getDisplayedPhotos() {
    if (_chipItems.isEmpty) return [];
    final selectedItem = _chipItems[_selectedChipIndex];
    if (selectedItem.category == null) {
      // "All" excludes menu
      return _allPhotos.where((p) => p.category != PhotoCategory.menu).toList();
    }
    return _allPhotos
        .where((p) => p.category == selectedItem.category)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final displayedPhotos = _getDisplayedPhotos();

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar
            Padding(
              padding: EdgeInsets.only(
                top: topPadding > 0 ? topPadding + 8 : 16,
                left: 16,
                right: 16,
                bottom: 12,
              ),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: 'Back',
                    child: Material(
                      color: AppColors.white,
                      shape: const CircleBorder(),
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
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.hostel.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            if (_isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.navy,
                  ),
                ),
              )
            else if (_allPhotos.isEmpty)
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'No photos yet',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Photos will appear here once they are added.',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSub,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              // Chip row with counts
              PhotoChipRow(
                items: _chipItems,
                selectedIndex: _selectedChipIndex,
                onSelected: (index) {
                  setState(() {
                    _selectedChipIndex = index;
                  });
                },
              ),
              const SizedBox(height: 12),

              // 2-column grid
              Expanded(
                child: displayedPhotos.isEmpty
                    ? const Center(
                        child: Text(
                          'No photos in this category',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSub,
                          ),
                        ),
                      )
                    : PhotoGrid(
                        photos: displayedPhotos,
                        onPhotoTap: (index) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PhotoViewerScreen(
                                photos: displayedPhotos,
                                initialIndex: index,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
