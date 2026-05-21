import 'package:flutter/material.dart';

class DailyForecastWidget extends StatelessWidget {
  final List<Map<String, dynamic>> dailyForecastData;

  const DailyForecastWidget({super.key, required this.dailyForecastData});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: dailyForecastData.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    dailyForecastData[index]['date'],
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    dailyForecastData[index]['day'],
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Icon(
                    dailyForecastData[index]['icon'],
                    color: dailyForecastData[index]['icon'] == Icons.wb_sunny
                        ? Colors.yellow
                        : Colors.white70,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    dailyForecastData[index]['temp'],
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
