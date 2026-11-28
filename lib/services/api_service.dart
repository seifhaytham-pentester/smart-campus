import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class ApiService {
  static const _url =
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=30.0444&longitude=31.2357'
      '&current=temperature_2m,wind_speed_10m,weather_code'
      '&daily=temperature_2m_max,temperature_2m_min'
      '&timezone=auto&forecast_days=1';

  Future<Weather> fetchWeather() async {
    try {
      final res = await http
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        throw 'Server error (${res.statusCode}). Please try again later.';
      }
      return Weather.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
    } on SocketException {
      throw 'No internet connection.';
    } on TimeoutException {
      throw 'The request timed out. Check your connection.';
    } on http.ClientException {
      throw 'No internet connection.';
    } on FormatException {
      throw 'Received invalid data from the server.';
    }
  }
}