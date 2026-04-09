import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherViewModel extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  
  WeatherModel? _weatherData;
  LocationModel? _currentLocation;
  bool _isLoading = true;
  String _errorMessage = '';

  WeatherModel? get weatherData => _weatherData;
  LocationModel? get currentLocation => _currentLocation;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  WeatherViewModel() {
    _loadSavedLocation();
  }

  Future<void> _loadSavedLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble('saved_lat');
      final lon = prefs.getDouble('saved_lon');
      final name = prefs.getString('saved_name');
      final country = prefs.getString('saved_country');
      final admin = prefs.getString('saved_admin');

      if (lat != null && lon != null && name != null) {
        LocationModel loc = LocationModel(
          name: name,
          lat: lat,
          lon: lon,
          country: country,
          admin1: admin,
        );
        await getWeatherForLocation(loc);
      } else {
        // Default to London if nothing saved
        LocationModel defaultLoc = LocationModel(
          name: 'London',
          lat: 51.5085,
          lon: -0.1257,
          country: 'United Kingdom',
        );
        await getWeatherForLocation(defaultLoc);
      }
    } catch (e) {
      _errorMessage = "Failed to load preferences.";
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getWeatherForLocation(LocationModel location) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _currentLocation = location;
      _weatherData = await _weatherService.getWeather(location.lat, location.lon);
      
      // Save for next app startup
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('saved_lat', location.lat);
      await prefs.setDouble('saved_lon', location.lon);
      await prefs.setString('saved_name', location.name);
      if (location.country != null) await prefs.setString('saved_country', location.country!);
      if (location.admin1 != null) await prefs.setString('saved_admin', location.admin1!);
      
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Search functionality ---
  List<LocationModel> _searchResults = [];
  bool _isSearching = false;
  
  List<LocationModel> get searchResults => _searchResults;
  bool get isSearching => _isSearching;

  Future<void> searchCity(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    
    _isSearching = true;
    notifyListeners();
    
    try {
      _searchResults = await _weatherService.searchCities(query);
    } catch (e) {
      _searchResults = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }
  
  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }
}
