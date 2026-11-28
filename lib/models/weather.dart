class Weather {
  final double temperature;
  final double windSpeed;
  final int weatherCode;
  final double maxTemp;
  final double minTemp;

  Weather({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.maxTemp,
    required this.minTemp,
  });

  // بيحوّل الـ JSON اللي راجع من الـ API لكائن Dart
  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;
    return Weather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
      maxTemp: ((daily['temperature_2m_max'] as List).first as num).toDouble(),
      minTemp: ((daily['temperature_2m_min'] as List).first as num).toDouble(),
    );
  }

  String get description {
    if (weatherCode == 0) return 'Clear sky';
    if (weatherCode <= 3) return 'Partly cloudy';
    if (weatherCode <= 48) return 'Fog';
    if (weatherCode <= 67) return 'Rain';
    if (weatherCode <= 77) return 'Snow';
    if (weatherCode <= 82) return 'Rain showers';
    return 'Thunderstorm';
  }
}