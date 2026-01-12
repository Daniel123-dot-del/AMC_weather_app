import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({Key? key}) : super(key: key);

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  late Future<Weather> weatherFuture;
  bool isFirstLoad = true;

  // Eye-friendly Green Palette
  final Color primaryGreen = const Color(0xFF2D5A27); // Deep Forest
  final Color midGreen = const Color(0xFF4E944F);     // Leaf Green
  final Color lightGreen = const Color(0xFFE8F5E9);   // Mint Tint

  @override
  void initState() {
    super.initState();
    weatherFuture = WeatherService.getWeather('London');
  }

  void _searchWeather() {
    final String city = _cityController.text.trim();
    if (city.isEmpty) {
      _showSnackBar('Please enter a city name', Colors.orangeAccent);
      return;
    }
    setState(() {
      weatherFuture = WeatherService.getWeather(city);
      isFirstLoad = false;
    });
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: color.withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'WEATHER',
          style: TextStyle(fontWeight: FontWeight.w300, letterSpacing: 2, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              primaryGreen,
              midGreen,
              const Color(0xFF81C784), // Soft Sage
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // --- Search Bar (Soft Glassmorphism) ---
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: TextField(
                    controller: _cityController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search your city...',
                      hintStyle: const TextStyle(color: Colors.white60),
                      prefixIcon: const Icon(Icons.search, color: Colors.white70),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    onSubmitted: (_) => _searchWeather(),
                  ),
                ),
                const SizedBox(height: 50),

                // --- Weather Content ---
                FutureBuilder<Weather>(
                  future: weatherFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }

                    if (snapshot.hasError) {
                      return _buildErrorState(snapshot.error.toString());
                    }

                    if (snapshot.hasData) {
                      final weather = snapshot.data!;
                      return Column(
                        children: [
                          Text(
                            weather.city.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w200,
                              color: Colors.white,
                              letterSpacing: 5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Dynamic Weather Icon based on state
                          _getWeatherIcon(weather.description),
                          const SizedBox(height: 20),
                          Text(
                            '${weather.temperature.round()}°',
                            style: const TextStyle(
                              fontSize: 110,
                              fontWeight: FontWeight.w100,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            weather.description.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                              letterSpacing: 3,
                            ),
                          ),
                          const SizedBox(height: 60),

                          // Details Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildDetailItem(Icons.water_drop, 'HUMIDITY', '${weather.humidity}%'),
                              _buildDetailItem(Icons.air, 'WIND', '${weather.windSpeed.round()} km/h'),
                            ],
                          ),
                        ],
                      );
                    }
                    return const Text('No data found', style: TextStyle(color: Colors.white));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _getWeatherIcon(String description) {
    IconData icon;
    String desc = description.toLowerCase();
    if (desc.contains('cloud')) icon = Icons.cloud_queue;
    else if (desc.contains('rain')) icon = Icons.umbrella_rounded;
    else if (desc.contains('clear')) icon = Icons.wb_sunny_outlined;
    else icon = Icons.wb_cloudy_outlined;

    return Icon(icon, size: 80, color: Colors.white.withOpacity(0.9));
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 28),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1)),
          const SizedBox(height: 5),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w400)),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Column(
      children: [
        const Icon(Icons.sentiment_dissatisfied, size: 60, color: Colors.white54),
        const SizedBox(height: 16),
        Text(
          error.replaceFirst('Exception: ', ''),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ],
    );
  }
}
