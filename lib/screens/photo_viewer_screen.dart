import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/hostel_photo.dart';
import '../repositories/community_photo_repository.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/hostel_image.dart';

class PhotoViewerScreen extends StatefulWidget {
  final List<HostelPhoto> photos;
  final int initialIndex;

  const PhotoViewerScreen({
    super.key,
    required this.photos,
    this.initialIndex = 0,
  });

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late int _currentIndex;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.photos.isNotEmpty ? widget.photos.length - 1 : 0);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _deleteSlot(HostelPhoto photo) {
    final uid = AuthService.instance.currentUser?.uid;
    if (!photo.isCommunity || uid == null || photo.ownerUid != uid) {
      return const SizedBox(width: 44, height: 44);
    }
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _confirmDelete(photo),
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Icon(
              Icons.delete_outline,
              size: 20,
              color: Color(0xFF1E2A38),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(HostelPhoto photo) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this photo?'),
        content: const Text('This removes your photo for everyone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await CommunityPhotoRepository.instance.deletePhoto(photo);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete photo: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.photos.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF1E2A38),
        body: Center(
          child: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(LucideIcons.x, color: AppColors.white),
          ),
        ),
      );
    }

    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final currentPhoto = widget.photos[_currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF1E2A38),
      body: Stack(
        children: [
          // Horizontal PageView with InteractiveViewer
          Positioned.fill(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.photos.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return _ViewerPageItem(photo: widget.photos[index]);
              },
            ),
          ),

          // Top bar: Close button & Counter
          Positioned(
            top: topPadding > 0 ? topPadding + 8 : 16,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 44x44 white circle close button
                Semantics(
                  button: true,
                  label: 'Close photo viewer',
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
                            LucideIcons.x,
                            size: 20,
                            color: Color(0xFF1E2A38),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Counter "3 / 8" in white 14px weight 600
                Container(
                  height: 44,
                  alignment: Alignment.center,
                  child: Text(
                    '${_currentIndex + 1} / ${widget.photos.length}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
                _deleteSlot(currentPhoto),
              ],
            ),
          ),

          // Bottom center category label pill: 32px above bottom edge
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding > 0 ? bottomPadding + 32 : 32,
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: Text(
                  currentPhoto.category.label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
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

class _ViewerPageItem extends StatefulWidget {
  final HostelPhoto photo;

  const _ViewerPageItem({required this.photo});

  @override
  State<_ViewerPageItem> createState() => _ViewerPageItemState();
}

class _ViewerPageItemState extends State<_ViewerPageItem> {
  final TransformationController _transformationController =
      TransformationController();
  TapDownDetails? _doubleTapDetails;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    final details = _doubleTapDetails;
    if (details == null) return;

    if (!_transformationController.value.isIdentity()) {
      _transformationController.value = Matrix4.identity();
    } else {
      final position = details.localPosition;
      final zoomed = Matrix4.identity()
        ..translateByDouble(-position.dx * 1.5, -position.dy * 1.5, 0.0, 1.0)
        ..scaleByDouble(2.5, 2.5, 1.0, 1.0);
      _transformationController.value = zoomed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (details) => _doubleTapDetails = details,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 1.0,
        maxScale: 5.0,
        // Tight constraints so small photos scale up to fill the screen width
        // instead of showing at their tiny natural size.
        child: SizedBox.expand(
          child: HostelImage(
            path: widget.photo.path,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}