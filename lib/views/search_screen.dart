import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/weather_viewmodel.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0F14), // Dark sleek theme
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Search City', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<WeatherViewModel>(
        builder: (context, viewModel, child) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (value) {
                     // Adding a slight delay logic or direct search for simplicity
                     viewModel.searchCity(value);
                  },
                  decoration: InputDecoration(
                    hintText: "Enter city name...",
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                    prefixIcon: const Icon(Icons.search, color: Colors.white),
                    suffixIcon: _searchController.text.isNotEmpty 
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.white),
                            onPressed: () {
                              _searchController.clear();
                              viewModel.clearSearch();
                            },
                          ) 
                        : null,
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.1),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              
              if (viewModel.isSearching)
                const Expanded(child: Center(child: CircularProgressIndicator(color: Colors.white))),
                
              if (!viewModel.isSearching && viewModel.searchResults.isEmpty && _searchController.text.isNotEmpty)
                Expanded(
                  child: Center(
                    child: Text(
                      'No results found',
                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16),
                    ),
                  ),
                ),

              if (!viewModel.isSearching && viewModel.searchResults.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: viewModel.searchResults.length,
                    itemBuilder: (context, index) {
                      final location = viewModel.searchResults[index];
                      return ListTile(
                        leading: const Icon(Icons.location_on, color: Colors.blueAccent),
                        title: Text(location.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          "${location.admin1 ?? ''}${location.admin1 != null && location.country != null ? ', ' : ''}${location.country ?? ''}",
                          style: TextStyle(color: Colors.white.withOpacity(0.7)),
                        ),
                        onTap: () {
                           viewModel.getWeatherForLocation(location);
                           Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
