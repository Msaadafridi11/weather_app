import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/weather_model.dart';
import '../viewmodels/weather_viewmodel.dart';
import '../utils/weather_utils.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white, size: 28),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Consumer<WeatherViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) return _buildLoadingState();
          if (viewModel.errorMessage.isNotEmpty) return _buildErrorState(viewModel.errorMessage, viewModel);
          if (viewModel.weatherData == null || viewModel.currentLocation == null) return const Center(child: Text("No data available"));

          final wData = viewModel.weatherData!;
          final loc = viewModel.currentLocation!;
          final condition = WeatherUtils.getWeatherDescription(wData.weatherCode);
          final icon = WeatherUtils.getWeatherIcon(wData.weatherCode);
          final isDay = wData.isDay == 1;

          return Stack(
            children: [
              // Dynamic Animated Gradient Background
              AnimatedContainer(
                duration: const Duration(seconds: 1),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDay 
                        ? [const Color(0xFF2980B9), const Color(0xFF6DD5FA), const Color(0xFFFFFFFF)] 
                        : [const Color(0xFF0F2027), const Color(0xFF203A43), const Color(0xFF2C5364)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              // Decorative Floating Orbs (Adds premium feel)
              Positioned(
                top: -50,
                left: -50,
                child: Container(
                  width: 200, height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDay ? Colors.yellow.withValues(alpha: 0.3) : Colors.purple.withValues(alpha: 0.2),
                  ),
                ),
              ),
              Positioned(
                top: 250,
                right: -100,
                child: Container(
                  width: 300, height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDay ? Colors.lightBlueAccent.withValues(alpha: 0.2) : Colors.blue.withValues(alpha: 0.1),
                  ),
                ),
              ),
              
              SafeArea(
                child: RefreshIndicator(
                  color: isDay ? Colors.blue : Colors.white,
                  backgroundColor: isDay ? Colors.white : Colors.blueGrey,
                  onRefresh: () async => await viewModel.getWeatherForLocation(loc),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    children: [
                      // Location Name
                      Text(
                        loc.name,
                        style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: isDay ? Colors.black87 : Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        DateFormat('EEEE, d MMMM').format(DateTime.now()),
                        style: TextStyle(fontSize: 16, color: isDay ? Colors.black54 : Colors.white70),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // Weather Icon & Temp
                      Center(
                        child: Icon(icon, size: 120, color: isDay ? Colors.amber[700] : Colors.amberAccent),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "${wData.currentTemp.round()}°",
                        style: TextStyle(
                            fontSize: 90, 
                            fontWeight: FontWeight.w200, 
                            color: isDay ? Colors.black87 : Colors.white, 
                            height: 1.0,
                            letterSpacing: -4
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        condition,
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: isDay ? Colors.black54 : Colors.white70),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Detailed Info Grid
                      _buildDetailedGrid(wData, isDay),
                      
                      const SizedBox(height: 40),
                      
                      // Hourly Forecast
                      Text("Today", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDay ? Colors.black87 : Colors.white)),
                      const SizedBox(height: 15),
                      SizedBox(
                        height: 130,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: wData.hourly.length,
                          itemBuilder: (context, index) {
                            final hData = wData.hourly[index];
                            final time = DateFormat('h a').format(DateTime.parse(hData.time));
                            final hIcon = WeatherUtils.getWeatherIcon(hData.code);
                            return _buildHourlyCard(time, hIcon, "${hData.temp.round()}°", isDay);
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Daily Forecast
                      Text("Next 7 Days", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDay ? Colors.black87 : Colors.white)),
                      const SizedBox(height: 15),
                      _buildDailyForecastList(viewModel, isDay),
                      
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetailedGrid(WeatherModel wData, bool isDay) {
    String sunrise = "";
    String sunset = "";
    try {
      if (wData.sunrise.isNotEmpty) sunrise = DateFormat('h:mm a').format(DateTime.parse(wData.sunrise));
      if (wData.sunset.isNotEmpty) sunset = DateFormat('h:mm a').format(DateTime.parse(wData.sunset));
    } catch (_) {}

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 0.9,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildGlassCard(Icons.water_drop, "Humidity", "${wData.humidity.toInt()}%", isDay),
        _buildGlassCard(Icons.air, "Wind", "${wData.windSpeed} km/h", isDay),
        _buildGlassCard(Icons.compress, "Pressure", "${wData.pressure.toInt()} hPa", isDay),
        _buildGlassCard(Icons.visibility, "Visibility", "${wData.visibility.toStringAsFixed(1)} km", isDay),
        _buildGlassCard(Icons.wb_sunny_rounded, "UV Index", wData.uvIndexMax.toStringAsFixed(1), isDay),
        _buildGlassCard(Icons.wb_twilight, "Sunrise", sunrise.isEmpty ? "--" : sunrise, isDay),
        _buildGlassCard(Icons.nights_stay, "Sunset", sunset.isEmpty ? "--" : sunset, isDay),
      ],
    );
  }

  Widget _buildGlassCard(IconData icon, String label, String value, bool isDay) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDay ? Colors.white.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDay ? Colors.white.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.2)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isDay ? Colors.black87 : Colors.white70, size: 28),
              const SizedBox(height: 8),
              Text(label, style: TextStyle(color: isDay ? Colors.black54 : Colors.white.withValues(alpha: 0.7), fontSize: 13, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              Text(value, style: TextStyle(color: isDay ? Colors.black87 : Colors.white, fontSize: 13, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHourlyCard(String time, IconData icon, String temp, bool isDay) {
    return Container(
      margin: const EdgeInsets.only(right: 15),
      width: 80,
      decoration: BoxDecoration(
        color: isDay ? Colors.white.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDay ? Colors.white.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(time, style: TextStyle(color: isDay ? Colors.black87 : Colors.white.withValues(alpha: 0.8), fontWeight: FontWeight.w500)),
          const SizedBox(height: 12),
          Icon(icon, color: isDay ? Colors.black87 : Colors.white, size: 28),
          const SizedBox(height: 12),
          Text(temp, style: TextStyle(color: isDay ? Colors.black87 : Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildDailyForecastList(WeatherViewModel viewModel, bool isDay) {
     final dailyObj = viewModel.weatherData!.daily;
     return ClipRRect(
       borderRadius: BorderRadius.circular(24),
       child: BackdropFilter(
         filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
         child: Container(
           padding: const EdgeInsets.all(20),
           decoration: BoxDecoration(
              color: isDay ? Colors.white.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: isDay ? Colors.white.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.2)),
           ),
           child: ListView.builder(
             padding: EdgeInsets.zero,
             shrinkWrap: true,
             physics: const NeverScrollableScrollPhysics(),
             itemCount: dailyObj.length,
             itemBuilder: (context, index) {
               final dData = dailyObj[index];
               final date = DateTime.parse(dData.time);
               final dayName = index == 0 ? "Today" : DateFormat('EEEE').format(date);
               final dIcon = WeatherUtils.getWeatherIcon(dData.code);
               
               return Padding(
                 padding: const EdgeInsets.only(bottom: 16),
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     SizedBox(
                       width: 100,
                       child: Text(dayName, style: TextStyle(color: isDay ? Colors.black87 : Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                     ),
                     Icon(dIcon, color: isDay ? Colors.black87 : Colors.white70, size: 26),
                     SizedBox(
                       width: 100,
                       child: Row(
                         mainAxisAlignment: MainAxisAlignment.end,
                         children: [
                           Text("${dData.maxTemp.round()}°", style: TextStyle(color: isDay ? Colors.black87 : Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                           const SizedBox(width: 8),
                           Text("${dData.minTemp.round()}°", style: TextStyle(color: isDay ? Colors.black54 : Colors.white.withValues(alpha: 0.5), fontSize: 16)),
                         ],
                       ),
                     )
                   ],
                 ),
               );
             },
           ),
         ),
       ),
     );
  }

  Widget _buildLoadingState() {
    return Container(
      color: const Color(0xFF0F2027),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            SizedBox(height: 20),
            Text("Fetching Weather...", style: TextStyle(color: Colors.white70, fontSize: 16, letterSpacing: 1.2)),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error, WeatherViewModel viewModel) {
     return Container(
       color: const Color(0xFF0F2027),
       child: Center(
         child: Padding(
           padding: const EdgeInsets.all(30.0),
           child: Column(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
               const Icon(Icons.cloud_off, color: Colors.redAccent, size: 80),
               const SizedBox(height: 20),
               const Text("Oops! Connection Lost", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
               const SizedBox(height: 10),
               Text(error, style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
               const SizedBox(height: 30),
               ElevatedButton.icon(
                 style: ElevatedButton.styleFrom(
                   backgroundColor: Colors.blueAccent,
                   padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                 ),
                 onPressed: () {
                    if (viewModel.currentLocation != null) viewModel.getWeatherForLocation(viewModel.currentLocation!);
                 },
                 icon: const Icon(Icons.refresh, color: Colors.white),
                 label: const Text("Retry", style: TextStyle(color: Colors.white, fontSize: 16)),
               )
             ],
           ),
         ),
       ),
     );
  }
}
