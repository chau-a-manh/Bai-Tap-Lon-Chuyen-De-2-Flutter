import 'dart:math';
import 'package:flutter/material.dart';

class WeatherBackground extends StatelessWidget {
  final String weatherDescription;
  final Widget child;

  const WeatherBackground({
    super.key,
    required this.weatherDescription,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    String desc = weatherDescription.toLowerCase();

    // Mặc định là trời nắng
    List<Color> bgColors = const [Color(0xFF3B82F6), Color(0xFF8BB5FC)];
    bool isRainy = false;
    bool isCloudy = false;

    if (desc.contains('mưa')) {
      // Mưa: Xám nhạt
      bgColors = const [Color(0xFF718096), Color(0xFFCBD5E0)];
      isRainy = true;
    } else if (desc.contains('u ám') ||
        desc.contains('sương') ||
        desc.contains('âm u')) {
      // U ám, sương mù: Xám đậm
      bgColors = const [Color(0xFF546E7A), Color(0xFF90A4AE)];
    } else if (desc.contains('mây')) {
      // Có mây: Xanh bầu trời giữ nguyên nhưng bật flag mây
      isCloudy = true;
    }

    return Stack(
      children: [
        // Lớp 1: Màu nền Gradient
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: bgColors,
            ),
          ),
        ),

        // Lớp 2: Mây (nếu có)
        if (isCloudy)
          Positioned(
            top: 50,
            left: 20,
            child: Icon(
              Icons.cloud,
              color: Colors.white.withOpacity(0.5),
              size: 100,
            ),
          ),
        if (isCloudy)
          Positioned(
            top: 120,
            right: -20,
            child: Icon(
              Icons.cloud,
              color: Colors.white.withOpacity(0.4),
              size: 140,
            ),
          ),

        // Lớp 3: Hiệu ứng mưa (nếu có)
        if (isRainy) const Positioned.fill(child: RainEffect()),

        // Lớp 4: Nội dung ứng dụng đè lên trên cùng
        SafeArea(child: child),
      ],
    );
  }
}

// --- Logic tạo hiệu ứng Mưa Rơi (Rain Effect) ---
class RainEffect extends StatefulWidget {
  const RainEffect({super.key});

  @override
  State<RainEffect> createState() => _RainEffectState();
}

class _RainEffectState extends State<RainEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(painter: RainPainter(_controller.value));
      },
    );
  }
}

class RainPainter extends CustomPainter {
  final double animationValue;
  final Random random = Random(42); // Cố định seed để các hạt mưa không bị giật

  RainPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 100; i++) {
      double startX = random.nextDouble() * size.width;
      double startY = random.nextDouble() * size.height;

      // Tạo hiệu ứng rơi bằng cách cộng thêm animationValue
      double currentY = (startY + (animationValue * size.height)) % size.height;

      canvas.drawLine(
        Offset(startX, currentY),
        Offset(startX - 5, currentY + 15), // Mưa rơi hơi xiên
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
