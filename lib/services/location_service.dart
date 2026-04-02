import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static const double fairLat = 3.1390; 
  static const double fairLng = 101.6869;
  static const double validRadius = 500.0; 

 
  Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled. Please turn on GPS.');
    }

    
    permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        
        throw Exception('User denied permissions to access the device\'s location.');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      
      throw Exception('Location permissions are permanently denied, we cannot request permissions.');
    } 

    
    return await Geolocator.getCurrentPosition();
  }

  
  Future<String> getAddress(Position pos) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
    return '${placemarks.first.street}, ${placemarks.first.locality}';
  }

  
  bool isWithinRadius(Position currentPos) {
    double distance = Geolocator.distanceBetween(
      currentPos.latitude, currentPos.longitude,
      fairLat, fairLng,
    );
    return distance <= validRadius;
  }
}