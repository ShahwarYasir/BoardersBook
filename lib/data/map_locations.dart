import 'package:latlong2/latlong.dart';

class MapLocation {
  final double? latitude;
  final double? longitude;

  const MapLocation({this.latitude, this.longitude});

  bool get hasLocation => latitude != null && longitude != null;
}

const Map<String, MapLocation> hostelMapLocations = {
  'premium_hostels':
      MapLocation(), // TODO(hasana): paste coordinates from Google Maps
  'bread_and_bed':
      MapLocation(), // TODO(hasana): paste coordinates from Google Maps
  'palmetto_heights':
      MapLocation(), // TODO(hasana): paste coordinates from Google Maps
  'white_palace':
      MapLocation(), // TODO(hasana): paste coordinates from Google Maps
};

// This is a food listing point, not a hostel.
const LatLng defaultMapCenter = LatLng(33.657826, 73.158922);
