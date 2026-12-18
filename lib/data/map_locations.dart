import 'package:latlong2/latlong.dart';

// Sample pins near Hostel City, not surveyed. Replace with verified Google Maps coordinates.
const bool kHostelLocationsAreSamples = true;

class MapLocation {
  final double? latitude;
  final double? longitude;

  const MapLocation({this.latitude, this.longitude});

  bool get hasLocation => latitude != null && longitude != null;
}

const Map<String, MapLocation> hostelMapLocations = {
  'premium_hostels': MapLocation(latitude: 33.65860, longitude: 73.15790),
  'bread_and_bed': MapLocation(latitude: 33.65720, longitude: 73.16010),
  'palmetto_heights': MapLocation(latitude: 33.65910, longitude: 73.15970),
  'white_palace': MapLocation(latitude: 33.65690, longitude: 73.15780),
};

// This is a food listing point, not a hostel.
const LatLng defaultMapCenter = LatLng(33.657826, 73.158922);
