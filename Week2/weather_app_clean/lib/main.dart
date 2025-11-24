// lib/main.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather App',
      theme: ThemeData(useMaterial3: true),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<WeatherInfo> futureWeather;

  // THAY API KEY CỦA BẠN VÀO ĐÂY
  static const String apiKey = '45469da8bd884daf8ed7a4a9e6cf2148';

  @override
  void initState() {
    super.initState();
    futureWeather = getWeather();
  }

  Future<Position> getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Vui lòng bật định vị');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Bạn đã từ chối cấp quyền vị trí');
      }
    }
    return await Geolocator.getCurrentPosition();
  }

  Future<WeatherInfo> getWeather() async {
    final position = await getLocation();
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric&lang=vi',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      return WeatherInfo.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Không tải được dữ liệu thời tiết');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thời tiết hiện tại')),
      body: RefreshIndicator(
        onRefresh: () async => setState(() => futureWeather = getWeather()),
        child: FutureBuilder<WeatherInfo>(
          future: futureWeather,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return WeatherDisplay(weather: snapshot.data!);
            } else if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 80, color: Colors.red),
                    const SizedBox(height: 20),
                    Text('${snapshot.error}'),
                    ElevatedButton(
                      onPressed: () => setState(() => futureWeather = getWeather()),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}

class WeatherInfo {
  final String city;
  final String description;
  final String icon;
  final double temp;
  final double feelsLike;
  final int humidity;
  final double windSpeed;

  WeatherInfo({
    required this.city,
    required this.description,
    required this.icon,
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
  });

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    return WeatherInfo(
      city: json['name'],
      description: json['weather'][0]['description'],
      icon: json['weather'][0]['icon'],
      temp: json['main']['temp'].toDouble(),
      feelsLike: json['main']['feels_like'].toDouble(),
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'].toDouble(),
    );
  }
}

class WeatherDisplay extends StatelessWidget {
  final WeatherInfo weather;
  const WeatherDisplay({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        padding: const EdgeInsets.all(20),
        height: MediaQuery.of(context).size.height - 100,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(weather.city, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Image.network('https://openweathermap.org/img/wn/${weather.icon}@4x.png'),
            Text('${weather.temp.round()}°C', style: const TextStyle(fontSize: 80)),
            Text(weather.description.toUpperCase(), style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _infoColumn(Icons.thermostat, '${weather.feelsLike.round()}°C', 'Cảm giác như'),
                _infoColumn(Icons.water_drop, '${weather.humidity}%', 'Độ ẩm'),
                _infoColumn(Icons.air, '${weather.windSpeed} m/s', 'Gió'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoColumn(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 40),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label),
      ],
    );
  }
}