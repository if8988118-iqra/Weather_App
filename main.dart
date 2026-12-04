import 'package:flutter/material.dart';

import 'database/database_helper.dart';
import 'services/weather_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WeatherApp());
}

const Color navy = Color(0xFF101A35);
const Color blue = Color(0xFF315CE8);
const Color lightBlue = Color(0xFF8DBBFF);
const Color muted = Color(0xFF9EACCA);

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weatherly',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorSchemeSeed: blue,
      ),
      home: const WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final TextEditingController cityController = TextEditingController();
  final WeatherService weatherService = WeatherService();

  Map<String, dynamic>? weather;
  List<Map<String, dynamic>> history = [];

  bool isLoading = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      final records = await DatabaseHelper.instance.getHistory();

      if (!mounted) return;

      setState(() => history = records);
    } catch (e) {
      debugPrint('DATABASE ERROR: $e');
    }
  }

  Future<void> searchWeather([String? selectedCity]) async {
    final city = (selectedCity ?? cityController.text).trim();

    if (city.isEmpty) {
      setState(() => errorMessage = 'Please enter a city name.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final result = await weatherService.getWeather(city);

      final main = result['main'];
      final windData = result['wind'];
      final weatherInfo = result['weather'][0];

      final data = <String, dynamic>{
        'city': result['name'],
        'temperature': main['temp'],
        'description': weatherInfo['description'],
        'humidity': main['humidity'],
        'wind': (windData['speed'] as num) * 3.6,
        'searched_at': DateTime.now().toIso8601String(),
      };

      await DatabaseHelper.instance.insertWeather(data);

      if (!mounted) return;

      setState(() {
        weather = data;
        cityController.text = result['name'];
      });

      await loadHistory();
    } catch (e) {
      debugPrint('WEATHER ERROR: $e');

      if (!mounted) return;

      setState(() {
        errorMessage =
            'Weather unavailable. Check your city, API key and internet.';
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> deleteRecord(int id) async {
    await DatabaseHelper.instance.deleteHistory(id);
    await loadHistory();
  }

  Future<void> clearAllHistory() async {
    await DatabaseHelper.instance.clearHistory();

    if (!mounted) return;

    setState(() => history = []);
  }

  IconData getWeatherIcon(String? description) {
    final value = (description ?? '').toLowerCase();

    if (value.contains('thunder')) return Icons.thunderstorm_rounded;
    if (value.contains('rain') || value.contains('drizzle')) {
      return Icons.cloudy_snowing;
    }
    if (value.contains('snow')) return Icons.ac_unit_rounded;
    if (value.contains('cloud')) return Icons.cloud_rounded;
    if (value.contains('mist') ||
        value.contains('fog') ||
        value.contains('haze')) {
      return Icons.foggy;
    }
    return Icons.wb_sunny_rounded;
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF172B58), Color(0xFF101A35), Color(0xFF10152D)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.cloud_rounded,
                        color: lightBlue,
                        size: 27,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WEATHERLY',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                              letterSpacing: 2,
                            ),
                          ),
                          Text(
                            'Your weather companion',
                            style: TextStyle(color: muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.wb_sunny, color: Colors.amber, size: 15),
                          SizedBox(width: 5),
                          Text(
                            'LIVE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                Text(
                  getGreeting(),
                  style: const TextStyle(color: muted, fontSize: 15),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Explore the weather.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 22),

                // SEARCH BAR
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(17),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_rounded, color: blue),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: cityController,
                          style: const TextStyle(color: navy, fontSize: 15),
                          decoration: const InputDecoration(
                            hintText: 'Search any city...',
                            hintStyle: TextStyle(color: Colors.grey),
                            border: InputBorder.none,
                          ),
                          onSubmitted: (_) => searchWeather(),
                        ),
                      ),
                      IconButton(
                        onPressed: isLoading ? null : () => searchWeather(),
                        icon: const Icon(
                          Icons.search_rounded,
                          color: blue,
                          size: 27,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 13),

                SizedBox(
                  width: double.infinity,
                  height: 49,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () => searchWeather(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4779FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_rounded),
                              SizedBox(width: 9),
                              Text(
                                'Get Weather',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                if (errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.redAccent.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            errorMessage,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 27),

                // CURRENT WEATHER CARD
                if (weather == null && !isLoading)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 38,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.cloud_queue_rounded,
                          color: lightBlue,
                          size: 65,
                        ),
                        SizedBox(height: 15),
                        Text(
                          'Your weather starts here',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'Search a city to see its current weather.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),

                if (weather != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(23),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF4779FF),
                          Color(0xFF344BC0),
                          Color(0xFF282F83),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: blue.withValues(alpha: 0.25),
                          blurRadius: 25,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Colors.white70,
                              size: 18,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                weather!['city'].toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Icon(Icons.public, color: Colors.white70),
                          ],
                        ),

                        const SizedBox(height: 23),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${(weather!['temperature'] as num).toStringAsFixed(1)}°',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 65,
                                      fontWeight: FontWeight.w300,
                                      height: 1.1,
                                    ),
                                  ),
                                  const Text(
                                    'CURRENT TEMPERATURE',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 9,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              getWeatherIcon(
                                weather!['description'].toString(),
                              ),
                              size: 88,
                              color: Colors.white,
                            ),
                          ],
                        ),

                        const SizedBox(height: 13),

                        Text(
                          weather!['description'].toString().toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            letterSpacing: 1.2,
                          ),
                        ),

                        const SizedBox(height: 23),

                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 17),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: weatherDetail(
                                  Icons.water_drop_rounded,
                                  'Humidity',
                                  '${weather!['humidity']}%',
                                ),
                              ),
                              Container(
                                height: 43,
                                width: 1,
                                color: Colors.white24,
                              ),
                              Expanded(
                                child: weatherDetail(
                                  Icons.air_rounded,
                                  'Wind',
                                  '${(weather!['wind'] as num).toStringAsFixed(1)} km/h',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 29),

                // HISTORY HEADER
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Search History',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Your previously searched cities',
                            style: TextStyle(color: muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: history.isEmpty ? null : clearAllHistory,
                      child: const Text(
                        'Clear All',
                        style: TextStyle(color: lightBlue, fontSize: 12),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                if (history.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.history_rounded, color: muted, size: 32),
                        SizedBox(height: 9),
                        Text(
                          'No recent searches yet',
                          style: TextStyle(color: muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),

                ...history.map((record) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.075),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 4,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: blue.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          getWeatherIcon(record['description'].toString()),
                          color: lightBlue,
                          size: 23,
                        ),
                      ),
                      title: Text(
                        record['city'].toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        record['description'].toString(),
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(record['temperature'] as num).toStringAsFixed(0)}°',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 5),
                          IconButton(
                            onPressed: () => deleteRecord(record['id'] as int),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.white54,
                              size: 21,
                            ),
                          ),
                        ],
                      ),
                      onTap: () => searchWeather(record['city'].toString()),
                    ),
                  );
                }),

                const SizedBox(height: 20),

                Center(
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_rounded, color: muted, size: 23),
                      const SizedBox(height: 7),
                      Text(
                        'WEATHERLY  •  POWERED BY OPENWEATHER',
                        style: TextStyle(
                          color: muted.withValues(alpha: 0.7),
                          fontSize: 9,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget weatherDetail(IconData icon, String title, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(height: 7),
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
