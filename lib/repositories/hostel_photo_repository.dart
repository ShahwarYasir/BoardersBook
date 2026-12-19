import 'package:flutter/services.dart';
import '../models/hostel_photo.dart';

abstract class HostelPhotoRepository {
  Future<List<HostelPhoto>> photosFor(String hostelId);
}

class LocalAssetPhotoRepository implements HostelPhotoRepository {
  static final LocalAssetPhotoRepository instance = LocalAssetPhotoRepository();

  AssetManifest? _cachedManifest;
  final Map<String, List<HostelPhoto>> _cache = {};

  LocalAssetPhotoRepository();

  /// Local asset photos only. These are cached, so hostel cards load their
  /// cover photo instantly. User-added photos are fetched separately by the
  /// detail and gallery screens.
  @override
  Future<List<HostelPhoto>> photosFor(String hostelId) =>
      _localPhotos(hostelId);

  Future<List<HostelPhoto>> _localPhotos(String hostelId) async {
    if (_cache.containsKey(hostelId)) {
      return _cache[hostelId]!;
    }

    try {
      _cachedManifest ??= await AssetManifest.loadFromAssetBundle(rootBundle);
      final allAssets = _cachedManifest!.listAssets();
      final prefix = 'assets/hostels/$hostelId/';
      final photos = <HostelPhoto>[];

      for (final assetPath in allAssets) {
        if (assetPath.startsWith(prefix)) {
          final fileName = assetPath.substring(prefix.length);
          if (!fileName.contains('/') && _isImageFile(fileName)) {
            final photo = _parsePhoto(assetPath, fileName);
            if (photo != null) {
              photos.add(photo);
            }
          }
        }
      }

      photos.sort((a, b) {
        final catDiff = a.category.index.compareTo(b.category.index);
        if (catDiff != 0) return catDiff;
        return a.order.compareTo(b.order);
      });

      _cache[hostelId] = photos;
      return photos;
    } catch (e) {
      return [];
    }
  }

  void clearCache() {
    _cache.clear();
    _cachedManifest = null;
  }

  static bool _isImageFile(String fileName) {
    final lower = fileName.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp');
  }

  static HostelPhoto? _parsePhoto(String path, String fileName) {
    final dotIndex = fileName.lastIndexOf('.');
    final baseName = dotIndex != -1 ? fileName.substring(0, dotIndex) : fileName;
    final underscoreIndex = baseName.indexOf('_');
    String prefix;
    int order = 0;

    if (underscoreIndex != -1) {
      prefix = baseName.substring(0, underscoreIndex).toLowerCase();
      order = int.tryParse(baseName.substring(underscoreIndex + 1)) ?? 0;
    } else {
      prefix = baseName.toLowerCase();
    }

    final category = _categoryFromPrefix(prefix);
    return HostelPhoto(
      path: path,
      category: category,
      order: order,
    );
  }

  static PhotoCategory _categoryFromPrefix(String prefix) {
    switch (prefix) {
      case 'building':
        return PhotoCategory.building;
      case 'single':
        return PhotoCategory.single;
      case 'bi':
        return PhotoCategory.bi;
      case 'tri':
        return PhotoCategory.tri;
      case 'fourseater':
        return PhotoCategory.fourSeater;
      case 'washroom':
        return PhotoCategory.washroom;
      case 'mess':
        return PhotoCategory.mess;
      case 'menu':
        return PhotoCategory.menu;
      default:
        return PhotoCategory.other;
    }
  }
}

// TODO: Implement FirebaseStoragePhotoRepository later (hostels/<hostelId>/<category>/<file>)
// class FirebaseStoragePhotoRepository implements HostelPhotoRepository {
//   @override
//   Future<List<HostelPhoto>> photosFor(String hostelId) async {
//     // Fetch photo references and download URLs from Firebase Storage
//     // under path: hostels/<hostelId>/<category>/<file>
//     throw UnimplementedError();
//   }
// }
