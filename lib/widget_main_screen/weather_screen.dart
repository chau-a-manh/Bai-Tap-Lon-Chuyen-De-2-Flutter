import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../widgets/weather_background.dart';
import '../widget_City_management_screen/city_management_screen.dart';
import '../services/notification_service.dart';
import 'main_screen/current_weather_widget.dart';
import 'main_screen/hourly_forecast_widget.dart';
import 'main_screen/daily_forecast_widget.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final String apiKey = '035261db18aaa9b4816ed262fed1aaa9';
  final NotificationService _notificationService = NotificationService();

  String cityName = 'Đang định vị...';
  String temperature = '--';
  String description = '--';
  String humidity = '--';

  bool isLoading = true;
  String errorMessage = '';

  List<Map<String, String>> hourlyForecastData = [];
  List<Map<String, dynamic>> dailyForecastData = [];

  @override
  void initState() {
    super.initState();
    _notificationService.initNotification();
    _getLocationWeather();
  }

  void checkWeatherAlert(int temp, int humidity, String desc) {
    String d = desc.toLowerCase();
    if (temp >= 38) {
      _notificationService.showNotification(
        title: 'Cảnh báo nắng nóng!',
        body: 'Nhiệt độ đang là $temp°C. Hãy hạn chế ra đường nhé!',
      );
    } else if (temp <= 15) {
      _notificationService.showNotification(
        title: 'Trời rất lạnh!',
        body: 'Nhiệt độ giảm xuống $temp°C. Nhớ mặc áo ấm!',
      );
    } else if (d.contains('mưa') || d.contains('bão')) {
      _notificationService.showNotification(
        title: 'Trời sắp có mưa!',
        body: 'Dự báo có $desc. Nhớ mang theo ô hoặc áo mưa.',
      );
    }
  }

  Future<void> _getLocationWeather() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        errorMessage = 'Vui lòng bật GPS';
        isLoading = false;
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          errorMessage = 'Chưa cấp quyền GPS';
          isLoading = false;
        });
        return;
      }
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric&lang=vi',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          cityName = data['name'];
          temperature = data['main']['temp'].round().toString();
          humidity = data['main']['humidity'].toString();
          String rawDescription = data['weather'][0]['description'];
          description =
              rawDescription[0].toUpperCase() + rawDescription.substring(1);
        });
        checkWeatherAlert(
          int.parse(temperature),
          int.parse(humidity),
          description,
        );
        await fetchForecast(cityName);
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Đã xảy ra lỗi lấy vị trí.';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchWeather(String city) async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=vi',
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          cityName = data['name'];
          temperature = data['main']['temp'].round().toString();
          humidity = data['main']['humidity'].toString();
          String rawDescription = data['weather'][0]['description'];
          description =
              rawDescription[0].toUpperCase() + rawDescription.substring(1);
        });
        checkWeatherAlert(
          int.parse(temperature),
          int.parse(humidity),
          description,
        );
        await fetchForecast(city);
      } else if (response.statusCode == 404) {
        setState(() => errorMessage = 'Không tìm thấy thành phố!');
      } else {
        setState(() => errorMessage = 'Lỗi kết nối');
      }
    } catch (e) {
      setState(() => errorMessage = 'Đã xảy ra lỗi mạng.');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchForecast(String city) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey&units=metric&lang=vi',
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List list = data['list'];
        setState(() {
          hourlyForecastData.clear();
          for (int i = 0; i < 6 && i < list.length; i++) {
            var item = list[i];
            DateTime date = DateTime.fromMillisecondsSinceEpoch(
              item['dt'] * 1000,
            );
            hourlyForecastData.add({
              'time': '${date.hour.toString().padLeft(2, '0')}:00',
              'temp': '${item['main']['temp'].round()}°',
            });
          }

          dailyForecastData.clear();
          for (var item in list) {
            DateTime date = DateTime.fromMillisecondsSinceEpoch(
              item['dt'] * 1000,
            );
            String formattedDate = '${date.day} thg ${date.month}';

            if ((date.hour == 13 || date.hour == 16) &&
                !dailyForecastData.any((e) => e['date'] == formattedDate)) {
              String dDesc = item['weather'][0]['description']
                  .toString()
                  .toLowerCase();
              IconData weatherIcon = Icons.cloud;
              if (dDesc.contains('mưa')) weatherIcon = Icons.water_drop;
              if (dDesc.contains('nắng') || dDesc.contains('quang'))
                weatherIcon = Icons.wb_sunny;

              dailyForecastData.add({
                'date': formattedDate,
                'day': dailyForecastData.isEmpty
                    ? 'Hôm nay'
                    : _getWeekday(date.weekday),
                'icon': weatherIcon,
                'temp':
                    '${item['main']['temp_min'].round()}° / ${item['main']['temp_max'].round()}°',
              });
            }
          }
        });
      }
    } catch (e) {
      debugPrint("Lỗi tải dự báo: $e");
    }
  }

  String _getWeekday(int weekday) {
    const days = [
      'Thứ 2',
      'Thứ 3',
      'Thứ 4',
      'Thứ 5',
      'Thứ 6',
      'Thứ 7',
      'Chủ Nhật',
    ];
    return days[weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WeatherBackground(
        weatherDescription: description,
        child: RefreshIndicator(
          color: Colors.blueAccent,
          onRefresh: () async {
            if (cityName == 'Đang định vị...')
              await _getLocationWeather();
            else
              await fetchWeather(cityName);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),

                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.all(50.0),
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  else if (errorMessage.isNotEmpty)
                    Text(
                      errorMessage,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 18,
                      ),
                    )
                  else ...[
                    // 1. GỌI WIDGET NHIỆT ĐỘ HIỆN TẠI
                    CurrentWeatherWidget(
                      cityName: cityName,
                      temperature: temperature,
                      description: description,
                      humidity: humidity,
                      onLocationTap: _getLocationWeather,
                      onAddCityTap: () async {
                        final selectedCity = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CityManagementScreen(),
                          ),
                        );
                        if (selectedCity != null && selectedCity is String)
                          fetchWeather(selectedCity);
                      },
                    ),
                    const SizedBox(height: 40),

                    // 2. GỌI WIDGET DỰ BÁO GIỜ
                    if (hourlyForecastData.isNotEmpty)
                      HourlyForecastWidget(
                        hourlyForecastData: hourlyForecastData,
                      ),
                    const SizedBox(height: 20),

                    // 3. GỌI WIDGET DỰ BÁO NGÀY
                    if (dailyForecastData.isNotEmpty)
                      DailyForecastWidget(dailyForecastData: dailyForecastData),
                    const SizedBox(height: 30),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
