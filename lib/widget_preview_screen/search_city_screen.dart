import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Nhớ import WeatherBackground từ thư mục widgets của bạn
import '../widgets/weather_background.dart';

// Import 3 UI widget vừa tách
import 'preview_screen/preview_top_section_widget.dart';
import 'preview_screen/preview_hourly_forecast_widget.dart';
import 'preview_screen/preview_daily_forecast_widget.dart';

// --- MÀN HÌNH TÌM KIẾM CƠ BẢN ---
class SearchCityScreen extends StatelessWidget {
  const SearchCityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextField(
                        autofocus: true,
                        decoration: const InputDecoration(
                          hintText: 'Tìm kiếm',
                          prefixIcon: Icon(Icons.search, color: Colors.grey),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 15),
                        ),
                        onSubmitted: (value) =>
                            _navigateToPreview(context, value),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Hủy',
                      style: TextStyle(color: Colors.blueAccent, fontSize: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              const Text(
                'Thành phố hiện tại',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () => _navigateToPreview(context, 'Hà Nội'),
                icon: const Icon(
                  Icons.location_on,
                  color: Colors.white,
                  size: 18,
                ),
                label: const Text(
                  'Hà Nội',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: const StadiumBorder(),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Thành phố hàng đầu - Thế giới',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildCityChip(context, 'New York', false),
                  _buildCityChip(context, 'Paris', false),
                  _buildCityChip(context, 'Luân Đôn', false),
                  _buildCityChip(context, 'Tokyo', false),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCityChip(
    BuildContext context,
    String cityName,
    bool isSelected,
  ) {
    return InkWell(
      onTap: () => _navigateToPreview(context, cityName),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blueAccent : Colors.grey[300],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          cityName,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  void _navigateToPreview(BuildContext context, String cityName) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CityPreviewScreen(cityName: cityName),
      ),
    );
    if (result != null) Navigator.pop(context, result);
  }
}

// --- MÀN HÌNH XEM TRƯỚC (PREVIEW) ---
class CityPreviewScreen extends StatefulWidget {
  final String cityName;
  const CityPreviewScreen({super.key, required this.cityName});

  @override
  State<CityPreviewScreen> createState() => _CityPreviewScreenState();
}

class _CityPreviewScreenState extends State<CityPreviewScreen> {
  final String apiKey = '035261db18aaa9b4816ed262fed1aaa9';

  String temperature = '--';
  String description = '--';
  bool isLoading = true;
  String errorMessage = '';

  List<Map<String, String>> hourlyForecastData = [];
  List<Map<String, dynamic>> dailyForecastData = [];

  @override
  void initState() {
    super.initState();
    _fetchPreviewWeather(widget.cityName);
  }

  Future<void> _fetchPreviewWeather(String city) async {
    final urlWeather = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=vi',
    );
    final urlForecast = Uri.parse(
      'https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=$apiKey&units=metric&lang=vi',
    );

    try {
      final responseW = await http.get(urlWeather);
      if (responseW.statusCode == 200) {
        final dataW = jsonDecode(responseW.body);
        setState(() {
          temperature = dataW['main']['temp'].round().toString();
          String rawDesc = dataW['weather'][0]['description'];
          description = rawDesc[0].toUpperCase() + rawDesc.substring(1);
        });

        final responseF = await http.get(urlForecast);
        if (responseF.statusCode == 200) {
          final dataF = jsonDecode(responseF.body);
          final List list = dataF['list'];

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
              String formattedDate = _formatDate(date);

              if ((date.hour == 13 ||
                      date.hour == 16 ||
                      date.hour == 14 ||
                      date.hour == 15) &&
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
        setState(() => isLoading = false);
      } else {
        setState(() {
          errorMessage = 'Không tìm thấy thành phố';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Lỗi kết nối';
        isLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) => '${date.day} thg ${date.month}';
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
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // GỌI KHỐI 1: HEADER & NHIỆT ĐỘ
                PreviewTopSectionWidget(
                  cityName: widget.cityName,
                  temperature: temperature,
                  description: description,
                  onCancelTap: () => Navigator.pop(context),
                  // Disable nút "Thêm" nếu đang load hoặc có lỗi
                  onAddTap: isLoading || errorMessage.isNotEmpty
                      ? null
                      : () {
                          Navigator.pop(context, {
                            'name': widget.cityName,
                            'temp': '$temperature°',
                            'desc': description,
                          });
                        },
                ),

                // GỌI KHỐI 2 VÀ 3 (Hiển thị Loading hoặc Lỗi nếu có)
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                else if (errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Text(
                      errorMessage,
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 18,
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        if (hourlyForecastData.isNotEmpty)
                          PreviewHourlyForecastWidget(
                            hourlyForecastData: hourlyForecastData,
                          ),
                        const SizedBox(height: 20),
                        if (dailyForecastData.isNotEmpty)
                          PreviewDailyForecastWidget(
                            dailyForecastData: dailyForecastData,
                          ),
                        const SizedBox(height: 30),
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
}
