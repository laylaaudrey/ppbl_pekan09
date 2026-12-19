import 'package:flutter/material.dart';

class WeatherModel {
  final WeatherCurrent current;
  final WeatherDaily daily;
  final String location;

  WeatherModel({
    required this.current,
    required this.daily,
    required this.location,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      current: WeatherCurrent.fromJson(json['current'] as Map<String, dynamic>),
      daily: WeatherDaily.fromJson(json['daily'] as Map<String, dynamic>),
      location: json['location'] as String,
    );
  }

  // Get weather condition text based on weather code
  String get conditionText {
    return _getWeatherCondition(current.weatherCode);
  }

  // Get weather icon based on weather code
  IconData get conditionIcon {
    return _getWeatherIcon(current.weatherCode);
  }

  String _getWeatherCondition(int code) {
    // WMO Weather interpretation codes
    if (code == 0) return 'Cerah';
    if (code <= 3) return 'Berawan';
    if (code <= 49) return 'Kabut';
    if (code <= 59) return 'Hujan Ringan';
    if (code <= 69) return 'Hujan Sedang';
    if (code <= 79) return 'Hujan Lebat';
    if (code <= 84) return 'Hujan Es';
    if (code <= 86) return 'Salju';
    if (code <= 99) return 'Badai';
    return 'Tidak Diketahui';
  }

  IconData _getWeatherIcon(int code) {
    // WMO Weather interpretation codes
    if (code == 0) return Icons.wb_sunny_outlined; // Clear sky
    if (code <= 3) return Icons.cloud_outlined; // Partly cloudy
    if (code <= 49) return Icons.blur_on; // Fog
    if (code <= 59) return Icons.grain; // Drizzle
    if (code <= 69) return Icons.grain; // Rain
    if (code <= 79) return Icons.thunderstorm_outlined; // Heavy rain
    if (code <= 84) return Icons.ac_unit; // Freezing rain
    if (code <= 86) return Icons.ac_unit; // Snow
    if (code <= 99) return Icons.flash_on; // Thunderstorm
    return Icons.help_outline; // Unknown
  }
}

class WeatherCurrent {
  final double temperature;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final int weatherCode;

  WeatherCurrent({
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.weatherCode,
  });

  factory WeatherCurrent.fromJson(Map<String, dynamic> json) {
    return WeatherCurrent(
      temperature: (json['temperature'] as num).toDouble(),
      humidity: json['humidity'] as int,
      windSpeed: (json['wind_speed'] as num).toDouble(),
      pressure: json['pressure'] as int,
      weatherCode: json['weather_code'] as int,
    );
  }
}

class WeatherDaily {
  final double maxTemp;
  final double minTemp;
  final String? sunrise;
  final String? sunset;
  final int weatherCode;

  WeatherDaily({
    required this.maxTemp,
    required this.minTemp,
    this.sunrise,
    this.sunset,
    required this.weatherCode,
  });

  factory WeatherDaily.fromJson(Map<String, dynamic> json) {
    return WeatherDaily(
      maxTemp: (json['max_temp'] as num).toDouble(),
      minTemp: (json['min_temp'] as num).toDouble(),
      sunrise: json['sunrise'] as String?,
      sunset: json['sunset'] as String?,
      weatherCode: json['weather_code'] as int,
    );
  }
}

