import 'package:flutter/material.dart';

class PreviewHourlyForecastWidget extends StatelessWidget {
  final List<Map<String, String>> hourlyForecastData;

  const PreviewHourlyForecastWidget({
    super.key,
    required this.hourlyForecastData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: hourlyForecastData.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  index == 0 ? 'Bây giờ' : hourlyForecastData[index]['time']!,
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
                const Icon(
                  Icons.cloud,
                  color: Colors.white70,
                  size: 28,
                ), // Icon mô phỏng thời tiết
                Text(
                  hourlyForecastData[index]['temp']!,
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
