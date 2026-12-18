import 'package:geolocator/geolocator.dart';

class LocationResult {
  final double latitude, longitude;
  const LocationResult(this.latitude,this.longitude);
}
class LocationService {
  Future<LocationResult> current() async {
    if(!await Geolocator.isLocationServiceEnabled()) throw Exception('Location services are unavailable. Please enable GPS.');
    var permission=await Geolocator.checkPermission();
    if(permission==LocationPermission.denied) permission=await Geolocator.requestPermission();
    if(permission==LocationPermission.denied) throw Exception('Location permission was denied.');
    if(permission==LocationPermission.deniedForever) throw Exception('Location permission is permanently denied. Enable it in app settings.');
    final p=await Geolocator.getCurrentPosition();
    return LocationResult(p.latitude,p.longitude);
  }
  double distanceMeters(double lat1,double lon1,double lat2,double lon2)=>
    Geolocator.distanceBetween(lat1,lon1,lat2,lon2);
}
