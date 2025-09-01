import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class WeatherService {
  static const String _apiKey = '23d331bf1b678e80bfb229abf767d9c5'; // Replace with your API key
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  static final WeatherService _instance = WeatherService._internal();
  factory WeatherService() => _instance;
  WeatherService._internal();

  Future<WeatherData?> getCurrentWeather() async {
    try {
      // For demo purposes, return mock weather data
      // In production, uncomment the real API call below
      
      // Mock weather data for demo
      await Future.delayed(const Duration(seconds: 1)); // Simulate API delay
      return WeatherData(
        cityName: 'New Delhi',
        temperature: 28.5,
        feelsLike: 30.2,
        humidity: 65,
        windSpeed: 12.3,
        description: 'partly cloudy',
        icon: '02d',
        timestamp: DateTime.now(),
      );

      // Real API implementation (uncomment when you have API key):
      /*
      final position = await _getCurrentLocation();
      if (position == null) return null;

      final cityName = await _getCityName(position.latitude, position.longitude);
      
      final response = await http.get(Uri.parse(
        '$_baseUrl/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$_apiKey&units=metric'
      ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherData.fromJson(data, cityName);
      }
      */
    } catch (e) {
      print('Error fetching weather: $e');
    }
    return null;
  }

  Future<Position?> _getCurrentLocation() async {
    try {
      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      // Get current position
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  Future<String?> _getCityName(double lat, double lon) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
      if (placemarks.isNotEmpty) {
        return placemarks.first.locality ?? 'Unknown Location';
      }
    } catch (e) {
      print('Error getting city name: $e');
    }
    return 'Unknown Location';
  }

  Future<WeatherData?> getWeatherByCity(String cityName) async {
    try {
      final response = await http.get(Uri.parse(
        '$_baseUrl/weather?q=$cityName&appid=$_apiKey&units=metric'
      ));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherData.fromJson(data, cityName);
      }
    } catch (e) {
      print('Error fetching weather for city: $e');
    }
    return null;
  }
}

class WeatherData {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final String description;
  final String icon;
  final DateTime timestamp;

  WeatherData({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.icon,
    required this.timestamp,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json, String cityName) {
    return WeatherData(
      cityName: cityName,
      temperature: (json['main']['temp'] as num).toDouble(),
      feelsLike: (json['main']['feels_like'] as num).toDouble(),
      humidity: json['main']['humidity'] as int,
      windSpeed: (json['wind']['speed'] as num).toDouble(),
      description: json['weather'][0]['description'] as String,
      icon: json['weather'][0]['icon'] as String,
      timestamp: DateTime.now(),
    );
  }

  String get temperatureText => '${temperature.round()}°C';
  String get feelsLikeText => '${feelsLike.round()}°C';
  String get windSpeedText => '${windSpeed.toStringAsFixed(1)} m/s';
  String get capitalizedDescription => 
      description.split(' ').map((word) => word[0].toUpperCase() + word.substring(1)).join(' ');

  String get weatherIconUrl => 'https://openweathermap.org/img/wn/$icon@2x.png';
}
