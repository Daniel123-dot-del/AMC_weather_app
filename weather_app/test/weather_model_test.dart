import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather.dart';

void main() {
  group('Weather Model Test', () {
    test('should create a valid Weather object from realistic Manila JSON', () {
      // 1. Realistic sample data for Manila from OpenWeatherMap API
      final Map<String, dynamic> manilaJson = {
        "coord": {"lon": 120.9822, "lat": 14.5995},
        "weather": [
          {"id": 803, "main": "Clouds", "description": "broken clouds", "icon": "04d"}
        ],
        "base": "stations",
        "main": {
          "temp": 31.5,
          "feels_like": 35.2,
          "temp_min": 30.0,
          "temp_max": 33.0,
          "pressure": 1008,
          "humidity": 65
        },
        "visibility": 10000,
        "wind": {"speed": 4.63, "deg": 80}, // We want to test this value
        "clouds": {"all": 75},
        "dt": 1700000000,
        "sys": {
          "type": 1, "id": 7905, "country": "PH",
          "sunrise": 1700000000, "sunset": 1700050000
        },
        "timezone": 28800,
        "id": 1701668,
        "name": "Manila",
        "cod": 200
      };

      // 2. Execute the fromJson method
      final weather = Weather.fromJson(manilaJson);

      // 3. Assertions
      expect(weather.city, 'Manila');
      expect(weather.temperature, 31.5);
      expect(weather.mainCondition, 'Clouds');

      // FIX: Added windSpeed assertion
      expect(weather.windSpeed, 4.63);
    });

    test('should handle missing or null values gracefully if possible', () {
      // Test with minimal data
      final Map<String, dynamic> minimalJson = {
        "weather": [{"main": "Clear"}],
        "main": {"temp": 25.0},
        "wind": {"speed": 0.0},
        "name": "Unknown"
      };

      final weather = Weather.fromJson(minimalJson);

      expect(weather.city, 'Unknown');
      expect(weather.temperature, 25.0);
      expect(weather.windSpeed, 0.0);
    });
  });
}
