import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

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
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
            },
          ),
        ],
      ),
      body: Consumer<WeatherViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return _buildLoadingState();
          }

          if (viewModel.errorMessage.isNotEmpty) {
            return _buildErrorState(viewModel.errorMessage, viewModel);
          }

          if (viewModel.weatherData == null || viewModel.currentLocation == null) {
            return const Center(child: Text("No data available"));
          }

          final wData = viewModel.weatherData!;
          final loc = viewModel.currentLocation!;
          final condition = WeatherUtils.getWeatherDescription(wData.weatherCode);
          final icon = WeatherUtils.getWeatherIcon(wData.weatherCode);

          return Stack(
            children: [
               // Background Gradient
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              
              SafeArea(
                child: RefreshIndicator(
                  color: Colors.white,
                  backgroundColor: Colors.blueGrey,
                  onRefresh: () async {
                    await viewModel.getWeatherForLocation(loc);
                  },
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    children: [
                      // Location Name
                      Text(
                        loc.name,
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        DateFormat('EEEE, d MMM, yyyy').format(DateTime.now()),
                        style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.8)),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 30),
                      
                      // Weather Icon & Temp
                      Icon(icon, size: 100, color: Colors.amberAccent),
                      const SizedBox(height: 10),
                      Text(
                        "${wData.currentTemp.round()}°",
                        style: const TextStyle(fontSize: 80, fontWeight: FontWeight.w200, color: Colors.white, height: 1.1),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        condition,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Info Cards (Humidity, Wind)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildInfoCard(Icons.water_drop, "Humidity", "${wData.humidity.toInt()}%"),
                          _buildInfoCard(Icons.air, "Wind", "${wData.windSpeed} km/h"),
                        ],
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Hourly Forecast
                      const Text("Today", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 15),
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: wData.hourly.length,
                          itemBuilder: (context, index) {
                            final hData = wData.hourly[index];
                            final time = DateFormat('h a').format(DateTime.parse(hData.time));
                            final hIcon = WeatherUtils.getWeatherIcon(hData.code);
                            return _buildHourlyCard(time, hIcon, "${hData.temp.round()}°");
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Daily Forecast
                      const Text("Next 7 Days", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 15),
                      _buildDailyForecastList(viewModel),
                      
                      const SizedBox(height: 20),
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

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
           BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
        ]
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 28),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildHourlyCard(String time, IconData icon, String temp) {
    return Container(
      margin: const EdgeInsets.only(right: 15),
      width: 75,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(time, style: TextStyle(color: Colors.white.withOpacity(0.8))),
          const SizedBox(height: 8),
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 8),
          Text(temp, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildDailyForecastList(WeatherViewModel viewModel) {
     final dailyObj = viewModel.weatherData!.daily;
     return ListView.builder(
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
           padding: const EdgeInsets.only(bottom: 15),
           child: Row(
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [
               SizedBox(
                 width: 100,
                 child: Text(dayName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
               ),
               Icon(dIcon, color: Colors.white70, size: 24),
               SizedBox(
                 width: 100,
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.end,
                   children: [
                     Text("${dData.maxTemp.round()}°", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                     const SizedBox(width: 8),
                     Text("${dData.minTemp.round()}°", style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16)),
                   ],
                 ),
               )
             ],
           ),
         );
       },
     );
  }

  Widget _buildLoadingState() {
    return Container(
      color: const Color(0xFF0F2027),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 20),
            Text("Fetching Weather...", style: TextStyle(color: Colors.white, fontSize: 16)),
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
           padding: const EdgeInsets.all(20.0),
           child: Column(
             mainAxisAlignment: MainAxisAlignment.center,
             children: [
               const Icon(Icons.error_outline, color: Colors.redAccent, size: 60),
               const SizedBox(height: 15),
               Text("Oops! Something went wrong", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
               const SizedBox(height: 10),
               Text(error, style: TextStyle(color: Colors.white.withOpacity(0.7)), textAlign: TextAlign.center),
               const SizedBox(height: 20),
               ElevatedButton(
                 style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                 onPressed: () {
                    if (viewModel.currentLocation != null) {
                       viewModel.getWeatherForLocation(viewModel.currentLocation!);
                    }
                 },
                 child: const Text("Retry", style: TextStyle(color: Colors.white)),
               )
             ],
           ),
         ),
       ),
     );
  }
}
