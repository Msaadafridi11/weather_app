class LocationModel {
  final String name;
  final double lat;
  final double lon;
  final String? country;
  final String? admin1;

  LocationModel({required this.name, required this.lat, required this.lon, this.country, this.admin1});

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      name: json['name'] ?? '',
      lat: (json['latitude'] ?? 0.0).toDouble(),
      lon: (json['longitude'] ?? 0.0).toDouble(),
      country: json['country'],
      admin1: json['admin1'],
    );
  }
}

class WeatherModel {
  final double currentTemp;
  final int weatherCode;
  final double windSpeed;
  final double humidity;
  final List<HourlyWeather> hourly;
  final List<DailyWeather> daily;

  WeatherModel({
    required this.currentTemp,
    required this.weatherCode,
    required this.windSpeed,
    required this.humidity,
    required this.hourly,
    required this.daily,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final hourlyData = json['hourly'];
    final dailyData = json['daily'];
    
    List<HourlyWeather> hourly = [];
    if (hourlyData != null) {
      // Find current time index to only get future hourly data
      final times = hourlyData['time'] as List;
      final now = DateTime.now();
      int startIndex = 0;
      
      for (int i = 0; i < times.length; i++) {
         DateTime dt = DateTime.parse(times[i]);
         if (dt.isAfter(now) || dt.hour == now.hour) {
             startIndex = i;
             break;
         }
      }

      for (int i = startIndex; i < startIndex + 24 && i < times.length; i++) {
        hourly.add(HourlyWeather(
          time: hourlyData['time'][i],
          temp: (hourlyData['temperature_2m'][i] ?? 0.0).toDouble(),
          code: hourlyData['weather_code'][i] ?? 0,
        ));
      }
    }

    List<DailyWeather> daily = [];
    if (dailyData != null) {
      for (int i = 0; i < 7 && i < (dailyData['time'] as List).length; i++) {
        daily.add(DailyWeather(
          time: dailyData['time'][i],
          maxTemp: (dailyData['temperature_2m_max'][i] ?? 0.0).toDouble(),
          minTemp: (dailyData['temperature_2m_min'][i] ?? 0.0).toDouble(),
          code: dailyData['weather_code'][i] ?? 0,
        ));
      }
    }

    return WeatherModel(
      currentTemp: (current['temperature_2m'] ?? 0.0).toDouble(),
      weatherCode: current['weather_code'] ?? 0,
      windSpeed: (current['wind_speed_10m'] ?? 0.0).toDouble(),
      humidity: (current['relative_humidity_2m'] ?? 0.0).toDouble(),
      hourly: hourly,
      daily: daily,
    );
  }
}

class HourlyWeather {
  final String time;
  final double temp;
  final int code;
  HourlyWeather({required this.time, required this.temp, required this.code});
}

class DailyWeather {
  final String time;
  final double maxTemp;
  final double minTemp;
  final int code;
  DailyWeather({required this.time, required this.maxTemp, required this.minTemp, required this.code});
}
