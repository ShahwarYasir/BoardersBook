// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/food_store.dart';
import '../data/map_locations.dart';
import '../data/mock_hostels.dart';
import '../models/food_place.dart';
import '../models/hostel.dart';
import '../theme/app_colors.dart';
import 'food_detail_screen.dart';
import 'hostel_detail_screen.dart';

class MapScreen extends StatefulWidget {
  @visibleForTesting
  static bool debugUseNetworkTiles = true;

  final List<Hostel>? hostels;
  final List<FoodPlace>? foodPlaces;
  final String? focusFoodPlaceId;
  final String? focusHostelId;
  final void Function(String hostelId)? onHostelTap;
  final bool useNetworkTiles;
  final Map<String, MapLocation>? hostelLocations;

  const MapScreen({
    super.key,
    this.hostels,
    this.foodPlaces,
    this.focusFoodPlaceId,
    this.focusHostelId,
    this.onHostelTap,
    this.useNetworkTiles = true,
    this.hostelLocations,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String _filter = 'All';
  late List<Hostel> _hostels;
  late List<FoodPlace> _foodPlaces;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _hostels = widget.hostels ?? mockHostels;
    _foodPlaces = widget.foodPlaces ?? FoodStore.instance.places;
  }

  List<_MapPlace> get _allPlaces {
    final hostels = _hostels.map((hostel) {
      final location =
          (widget.hostelLocations ?? hostelMapLocations)[hostel.id];
      return _MapPlace.hostel(hostel, location?.latitude, location?.longitude);
    });
    final foods = _foodPlaces.map((food) => _MapPlace.food(food));
    return [...hostels, ...foods];
  }

  List<_MapPlace> get _pinnedPlaces => _allPlaces
      .where((place) => place.latitude != null && place.longitude != null)
      .where(
        (place) =>
            _filter == 'All' ||
            (_filter == 'Hostels' && place.hostel != null) ||
            (_filter == 'Food' && place.food != null),
      )
      .toList();

  LatLng get _initialCenter {
    if (widget.focusFoodPlaceId != null) {
      final place = _foodPlaces
          .where((p) => p.id == widget.focusFoodPlaceId)
          .firstOrNull;
      if (place?.latitude != null && place?.longitude != null) {
        return LatLng(place!.latitude!, place.longitude!);
      }
    }
    if (widget.focusHostelId != null) {
      final location =
          (widget.hostelLocations ?? hostelMapLocations)[widget.focusHostelId];
      if (location?.hasLocation == true) {
        return LatLng(location!.latitude!, location.longitude!);
      }
    }
    return defaultMapCenter;
  }

  double get _initialZoom =>
      widget.focusFoodPlaceId != null || widget.focusHostelId != null ? 17 : 16;

  List<Widget> _filterChips() => ['All', 'Hostels', 'Food'].map((label) {
    final selected = _filter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: () => setState(() => _filter = label),
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Container(
              height: 40,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? AppColors.navy : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: selected ? null : Border.all(color: AppColors.border),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: selected ? AppColors.white : AppColors.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }).toList();

  void _showPlace(_MapPlace place) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.beige,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                place.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${place.hostel != null ? 'Hostel' : 'Food'} · ${place.area}',
                style: const TextStyle(fontSize: 14, color: AppColors.textSub),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: AppColors.white,
                  ),
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    if (place.food != null) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              FoodDetailScreen(placeId: place.food!.id),
                        ),
                      );
                    } else if (widget.onHostelTap != null) {
                      widget.onHostelTap!(place.hostel!.id);
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              HostelDetailScreen(hostelId: place.hostel!.id),
                        ),
                      );
                    }
                  },
                  child: const Text('View details'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _debugPin(TapPosition tapPosition, LatLng point) {
    if (!kDebugMode) return;
    final text =
        '${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final places = _pinnedPlaces;
    final total = _allPlaces.length;
    final hasSamplePins = places.any(
      (place) =>
          (place.hostel != null && kHostelLocationsAreSamples) ||
          (place.food?.isSampleData == true &&
              place.food?.hasLocation == true &&
              // Zest's coordinates are real even though its menu is sample.
              place.food?.id != 'zest_pizza_burger'),
    );
    final coords = places
        .map((p) => LatLng(p.latitude!, p.longitude!))
        .toList();
    final focused =
        widget.focusFoodPlaceId != null || widget.focusHostelId != null;
    final cameraFit = !focused && coords.isNotEmpty
        ? CameraFit.coordinates(
            coordinates: coords,
            padding: const EdgeInsets.all(72),
            maxZoom: 16,
          )
        : null;

    return Scaffold(
      backgroundColor: AppColors.sky,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _initialCenter,
              initialZoom: _initialZoom,
              initialCameraFit: cameraFit,
              backgroundColor: AppColors.sky,
              onLongPress: _debugPin,
            ),
            children: [
              if (widget.useNetworkTiles && MapScreen.debugUseNetworkTiles)
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.boardersbook.boardersbook',
                )
              else
                const SizedBox.shrink(),
              MarkerLayer(
                markers: [
                  for (final place in places)
                    Marker(
                      point: LatLng(place.latitude!, place.longitude!),
                      width: 48,
                      height: 48,
                      child: Semantics(
                        button: true,
                        label:
                            '${place.name}, ${place.hostel != null ? 'Hostel' : 'Food'}',
                        child: Material(
                          color: place.hostel != null
                              ? AppColors.navy
                              : AppColors.marigold,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => _showPlace(place),
                            child: Center(
                              child: Icon(
                                place.hostel != null
                                    ? LucideIcons.house
                                    : LucideIcons.utensils,
                                color: AppColors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SimpleAttributionLayer.singleLink(
                text: '© OpenStreetMap contributors',
                alignment: Alignment.bottomRight,
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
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
                          child: Icon(
                            LucideIcons.arrowLeft,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: _filterChips()),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Showing ${places.length} of $total places with a pinned location.'
                      '${hasSamplePins ? ' Some pins are approximate sample locations.' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.text,
                      ),
                    ),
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

class _MapPlace {
  final Hostel? hostel;
  final FoodPlace? food;
  final double? latitude;
  final double? longitude;

  const _MapPlace._({this.hostel, this.food, this.latitude, this.longitude});

  factory _MapPlace.hostel(
    Hostel hostel,
    double? latitude,
    double? longitude,
  ) => _MapPlace._(hostel: hostel, latitude: latitude, longitude: longitude);

  factory _MapPlace.food(FoodPlace food) => _MapPlace._(
    food: food,
    latitude: food.latitude,
    longitude: food.longitude,
  );

  String get name => hostel?.name ?? food!.name;
  String get area => hostel?.street ?? food!.area;
}
