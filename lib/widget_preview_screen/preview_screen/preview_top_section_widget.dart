import 'package:flutter/material.dart';

class PreviewTopSectionWidget extends StatelessWidget {
  final String cityName;
  final String temperature;
  final String description;
  final VoidCallback onCancelTap;
  final VoidCallback?
  onAddTap; // Nút thêm có thể bị null (vô hiệu hóa) khi đang tải

  const PreviewTopSectionWidget({
    super.key,
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.onCancelTap,
    this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    int currentTemp = int.tryParse(temperature) ?? 0;

    return Column(
      children: [
        // Thanh Header (Hủy - Tên TP - Thêm)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: onCancelTap,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  shape: const StadiumBorder(),
                ),
                child: const Text(
                  'Hủy',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              Text(
                cityName,
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextButton(
                onPressed: onAddTap,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  shape: const StadiumBorder(),
                ),
                child: const Text(
                  'Thêm',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 40),

        // Nhiệt độ hiển thị lớn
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
          '$description   ${currentTemp - 2}° / ${currentTemp + 3}°',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
