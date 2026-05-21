import 'package:flutter/material.dart';
import 'widget_main_screen/weather_screen.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ứng dụng Thời tiết',
      theme: ThemeData(fontFamily: 'Roboto'),
      home: const WeatherScreen(),
    );
  }
}
