import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  final String geocodingUrl = 'https://geocoding-api.open-meteo.com/v1/search';
  final String weatherUrl = 'https://api.open-meteo.com/v1/forecast';

  Future<List<LocationModel>> searchCities(String query) async {
    final response = await http.get(Uri.parse('$geocodingUrl?name=$query&count=10&language=en&format=json'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['results'] != null) {
        return (data['results'] as List).map((e) => LocationModel.fromJson(e)).toList();
      }
      return [];
    } else {
      throw Exception('Failed to search cities');
    }
  }

  Future<WeatherModel> getWeather(double lat, double lon) async {
    final url = '$weatherUrl?latitude=$lat&longitude=$lon&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,is_day,surface_pressure&hourly=temperature_2m,weather_code,visibility&daily=weather_code,temperature_2m_max,temperature_2m_min,uv_index_max,sunrise,sunset&timezone=auto';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return WeatherModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load weather data');
    }
  }
}
