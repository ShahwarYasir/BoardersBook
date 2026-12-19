// Food photos use <place_id>_<number>.<extension> for place photos and
// <place_id>_menu_<number>.<extension> for menu photos in assets/food/.
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';

class FoodPhotos {
  final List<String> photos;
  final List<String> menuPhotos;

  const FoodPhotos({this.photos = const [], this.menuPhotos = const []});
}

abstract class FoodPhotoRepository {
  static FoodPhotoRepository instance = LocalAssetFoodPhotoRepository();

  @visibleForTesting
  static void resetForTesting() {
    instance = LocalAssetFoodPhotoRepository();
  }

  Future<FoodPhotos> photosFor(String placeId);
}

class LocalAssetFoodPhotoRepository implements FoodPhotoRepository {
  LocalAssetFoodPhotoRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  AssetManifest? _manifest;
  final Map<String, Future<FoodPhotos>> _cache = {};

  @override
  Future<FoodPhotos> photosFor(String placeId) {
    return _cache.putIfAbsent(placeId, () => _load(placeId));
  }

  Future<FoodPhotos> _load(String placeId) async {
    try {
      _manifest ??= await AssetManifest.loadFromAssetBundle(_bundle);
      return parseAssetPaths(placeId, _manifest!.listAssets());
    } catch (_) {
      return const FoodPhotos();
    }
  }

  @visibleForTesting
  static FoodPhotos parseAssetPaths(String placeId, Iterable<String> paths) {
    final prefix = 'assets/food/${placeId}_';
    final normal = <({int order, String path})>[];
    final menus = <({int order, String path})>[];

    for (final path in paths) {
      if (!path.startsWith(prefix) || path.contains('/.gitkeep')) continue;
      final fileName = path.substring(prefix.length);
      if (fileName.contains('/')) continue;

      final menuMatch = RegExp(
        r'^menu_(\d+)\.(jpg|jpeg|png|webp)$',
        caseSensitive: false,
      ).firstMatch(fileName);
      if (menuMatch != null) {
        menus.add((order: int.parse(menuMatch[1]!), path: path));
        continue;
      }

      final photoMatch = RegExp(
        r'^(\d+)\.(jpg|jpeg|png|webp)$',
        caseSensitive: false,
      ).firstMatch(fileName);
      if (photoMatch != null) {
        normal.add((order: int.parse(photoMatch[1]!), path: path));
      }
    }

    normal.sort((a, b) => a.order.compareTo(b.order));
    menus.sort((a, b) => a.order.compareTo(b.order));
    return FoodPhotos(
      photos: normal.map((entry) => entry.path).toList(growable: false),
      menuPhotos: menus.map((entry) => entry.path).toList(growable: false),
    );
  }
}
