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
  'khushal_one_boys_hostel':
      MapLocation(latitude: 33.65794030094751, longitude: 73.15839988280105),
  'musarat_girls_hostel':
      MapLocation(latitude: 33.659180977555216, longitude: 73.1580379865088),
  'nafees_boys_hostel':
      MapLocation(latitude: 33.65697491710855, longitude: 73.15724847124672),
  'royal_girls_hostel':
      MapLocation(latitude: 33.656966038535685, longitude: 73.15946329814612),
  'shani_boys_hostel':
      MapLocation(latitude: 33.65905266829475, longitude: 73.1578382),
};

// This is a food listing point, not a hostel.
const LatLng defaultMapCenter = LatLng(33.657826, 73.158922);
