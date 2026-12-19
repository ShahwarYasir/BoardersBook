import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/hostel.dart';
import '../models/hostel_photo.dart';
import '../repositories/community_photo_repository.dart';
import '../repositories/hostel_photo_repository.dart';
import '../services/auth_service.dart';
import '../services/boarder_service.dart';
import '../widgets/verify_boarder_sheet.dart';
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
  bool _uploading = false;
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

  Future<void> _loadPhotos({PhotoCategory? focus}) async {
    final results = await Future.wait<List<HostelPhoto>>([
      _repo.photosFor(widget.hostel.id),
      CommunityPhotoRepository.instance.photosFor(widget.hostel.id),
    ]);
    final photos = [...results[0], ...results[1]];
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
    final target = focus ?? widget.initialCategory;
    if (target != null) {
      final found = items.indexWhere((it) => it.category == target);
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

  void _msg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 3)),
    );
  }

  Future<void> _addPhoto() async {
    if (!AuthService.instance.isLoggedIn) {
      _msg('Log in to add photos.');
      return;
    }

    if (!BoarderService.instance.isBoarderOf(widget.hostel.id)) {
      final enterCode = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Boarders only'),
          content: Text(
            'Only verified boarders of ${widget.hostel.name} can add photos. '
            'Do you have a hostel code?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Not now'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Enter code'),
            ),
          ],
        ),
      );
      if (enterCode != true || !mounted) return;
      final verified =
          await showVerifyBoarderSheet(context, hostel: widget.hostel);
      if (!verified || !mounted) return;
    }

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 60,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (bytes.length > 650 * 1024) {
        _msg('That photo is too large (max about 650 KB). Try a smaller one.');
        return;
      }

      if (!mounted) return;
      setState(() => _uploading = true);
      await CommunityPhotoRepository.instance.addPhoto(widget.hostel.id, bytes);
      if (!mounted) return;
      await _loadPhotos(focus: PhotoCategory.community);
      _msg('Photo added. Thanks for contributing!');
    } catch (e) {
      if (mounted) _msg('Could not add photo: $e');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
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
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: 'Add photo',
                    child: Material(
                      color: AppColors.navy,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _uploading ? null : _addPhoto,
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: _uploading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.add_a_photo_outlined,
                                    size: 20,
                                    color: AppColors.white,
                                  ),
                          ),
                        ),
                      ),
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
                        onPhotoTap: (index) async {
                          final changed =
                              await Navigator.of(context).push<bool>(
                            MaterialPageRoute(
                              builder: (_) => PhotoViewerScreen(
                                photos: displayedPhotos,
                                initialIndex: index,
                              ),
                            ),
                          );
                          if (changed == true && mounted) _loadPhotos();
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
