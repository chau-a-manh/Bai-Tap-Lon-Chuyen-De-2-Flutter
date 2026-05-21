import 'package:flutter/material.dart';

class CurrentWeatherWidget extends StatelessWidget {
  final String cityName;
  final String temperature;
  final String description;
  final String humidity;
  final VoidCallback onLocationTap;
  final VoidCallback onAddCityTap;

  const CurrentWeatherWidget({
    super.key,
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.humidity,
    required this.onLocationTap,
    required this.onAddCityTap,
  });

  @override
  Widget build(BuildContext context) {
    int currentTemp = int.tryParse(temperature) ?? 0;

    return Column(
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  cityName,
                  style: const TextStyle(fontSize: 24, color: Colors.white),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onLocationTap,
                  child: const Icon(
                    Icons.my_location,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.playlist_add,
                    color: Colors.white,
                    size: 28,
                  ),
                  onPressed: onAddCityTap,
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  offset: const Offset(0, 50),
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(
                          value: 'theme',
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 5.0),
                            child: Text(
                              'Chủ đề',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'report',
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 5.0),
                            child: Text(
                              'Báo cáo thời tiết hiện tại',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'settings',
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 5.0),
                            child: Text(
                              'Cài đặt',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ],
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 30),

        // Nhiệt độ
        Text(
          '$temperature°',
          style: const TextStyle(
            fontSize: 100,
            fontWeight: FontWeight.w300,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '$description   ${currentTemp - 4}° / ${currentTemp + 5}°',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Độ ẩm: $humidity%',
          style: const TextStyle(fontSize: 16, color: Colors.white70),
        ),
      ],
    );
  }
}
