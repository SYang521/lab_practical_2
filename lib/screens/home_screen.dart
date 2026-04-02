import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService _locationService = LocationService();
  final StorageService _storageService = StorageService();
  
  
  int totalPoints = 0;
  String currentAddress = "Fetching address...";
  bool isAtFair = false;
  Position? currentPosition;
  bool isLoading = true; 

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  
  Future<void> _loadInitialData() async {
    setState(() { isLoading = true; });
    
    try {
     
      int points = await _storageService.getTotalPoints();
      
      
      Position position = await _locationService.getCurrentLocation();
      
      
      String address = await _locationService.getAddress(position);
      
    
      bool atFair = _locationService.isWithinRadius(position);

      
      setState(() {
        totalPoints = points;
        currentPosition = position;
        currentAddress = address;
        isAtFair = atFair;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        currentAddress = "Error: ${e.toString()}";
        isLoading = false;
      });
    }
  }

  
  void _joinFair() async {
    if (isAtFair) {
      
      await _storageService.saveRecord('State Education Fair', 10);
      
      
      int newPoints = await _storageService.getTotalPoints();
      setState(() {
        totalPoints = newPoints;
      });

      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Successfully joined! +10 Points')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Education Fair Tracker'),
        backgroundColor: Colors.blue[800],
      ),
      body: isLoading 
        ? Center(child: CircularProgressIndicator()) 
        : Column(
            children: [
              
              Expanded(
                flex: 6,
                child: currentPosition == null 
                  ? Center(child: Text("Location not available"))
                  : FlutterMap(
                      options: MapOptions(
                        
                        initialCenter: LatLng(
                          currentPosition!.latitude, 
                          currentPosition!.longitude
                        ),
                        initialZoom: 15.0,
                      ),
                      children: [
                        
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.fair_tracker',
                        ),
                        
                        CircleLayer(
                          circles: [
                            CircleMarker(
                              point: LatLng(LocationService.fairLat, LocationService.fairLng),
                              color: Colors.blue.withOpacity(0.3),
                              borderStrokeWidth: 2,
                              borderColor: Colors.blue,
                              radius: LocationService.validRadius, 
                              useRadiusInMeter: true, 
                            ),
                          ],
                        ),
                        
                        MarkerLayer(
                          markers: [
                            
                            Marker(
                              point: LatLng(LocationService.fairLat, LocationService.fairLng),
                              child: Icon(Icons.flag, color: Colors.green, size: 40),
                            ),
                            
                            Marker(
                              point: LatLng(currentPosition!.latitude, currentPosition!.longitude),
                              child: Icon(Icons.person_pin_circle, color: Colors.red, size: 40),
                            ),
                          ],
                        ),
                      ],
                    ),
              ),
              
              
              Expanded(
                flex: 4,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.location_on, color: Colors.blue),
                          SizedBox(width: 10),
                          Expanded(child: Text(currentAddress, style: TextStyle(fontSize: 16))),
                        ],
                      ),
                      
                      
                      Row(
                        children: [
                          Icon(
                            isAtFair ? Icons.check_circle : Icons.cancel, 
                            color: isAtFair ? Colors.green : Colors.red
                          ),
                          SizedBox(width: 10),
                          Text(
                            isAtFair ? "Status: At Fair" : "Status: Not At Fair",
                            style: TextStyle(
                              fontSize: 18, 
                              fontWeight: FontWeight.bold,
                              color: isAtFair ? Colors.green : Colors.red
                            ),
                          ),
                        ],
                      ),

                      
                      Text(
                        'Total Points Earned: $totalPoints',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      
                     
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isAtFair ? Colors.blue[800] : Colors.grey,
                          ),
                          onPressed: isAtFair ? _joinFair : null, 
                          child: Text(
                            'Join Fair', 
                            style: TextStyle(fontSize: 18, color: Colors.white)
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              )
            ],
          ),
    );
  }
}