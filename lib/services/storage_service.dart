import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'dart:convert';

class StorageService {
  
  Future<void> saveRecord(String fairName, int points) async {
    final prefs = await SharedPreferences.getInstance();
    
    
    String timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    
    List<String> history = prefs.getStringList('history') ?? [];
    history.add(jsonEncode({'name': fairName, 'points': points, 'time': timestamp}));
    await prefs.setStringList('history', history);
    
    
    int currentPoints = prefs.getInt('total_points') ?? 0;
    await prefs.setInt('total_points', currentPoints + points);
  }

  
  Future<int> getTotalPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('total_points') ?? 0;
  }
}