
import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  // Replace this with your own OpenWeather API key.
  static const String apiKey = 'eeb2004191f12a8572e8951182df7367';

  Future<Map<String, dynamic>> getWeather(String city) async {
    final url = Uri.https(
      'api.openweathermap.org',
      '/data/2.5/weather',
      {
        'q': city,
        'appid': apiKey,
        'units': 'metric',
      },
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
        'HTTP ${response.statusCode}: ${response.body}'
      );
    }
  }
}
