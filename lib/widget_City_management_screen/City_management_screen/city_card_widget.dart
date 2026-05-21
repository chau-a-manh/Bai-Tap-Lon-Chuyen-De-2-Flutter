import 'package:flutter/material.dart';

class CityCardWidget extends StatelessWidget {
  final Map<String, dynamic> city;
  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final ValueChanged<bool?> onCheckboxChanged;

  const CityCardWidget({
    super.key,
    required this.city,
    required this.isSelectionMode,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
    required this.onCheckboxChanged,
  });

  List<Color> _getGradientColors(String desc) {
    String d = desc.toLowerCase();
    if (d.contains('mưa')) return const [Color(0xFF718096), Color(0xFFCBD5E0)];
    if (d.contains('u ám') || d.contains('sương') || d.contains('âm u'))
      return const [Color(0xFF546E7A), Color(0xFF90A4AE)];
    if (d.contains('đêm') || d.contains('quang') || d.contains('đen'))
      return const [Color(0xFF0F2046), Color(0xFF1E3A8A)];
    return const [Color(0xFF6BB2FB), Color(0xFF8BB5FC)];
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 15.0),
        child: Row(
          children: [
            if (isSelectionMode)
              const Padding(
                padding: EdgeInsets.only(right: 15.0),
                child: Icon(Icons.drag_handle, color: Colors.grey),
              ),

            // Khối thẻ chính
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: _getGradientColors(city['desc']),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Cột trái: Tên thành phố
                    Expanded(
                      flex: 3,
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              city['name'],
                              style: const TextStyle(
                                fontSize: 24,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow
                                  .ellipsis, // Cắt chữ "..." nếu quá dài
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.location_on,
                            color: Colors.white,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10), // Khoảng cách an toàn giữa 2 cột
                    // Cột phải: Nhiệt độ và Mô tả
                    Flexible(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            city['temp'],
                            style: const TextStyle(
                              fontSize: 32,
                              color: Colors.white,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          Text(
                            city['desc'],
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                            overflow: TextOverflow
                                .ellipsis, // Cắt chữ "..." nếu quá dài
                            textAlign: TextAlign.right,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (isSelectionMode)
              Padding(
                padding: const EdgeInsets.only(left: 10.0),
                child: Checkbox(
                  value: isSelected,
                  onChanged: onCheckboxChanged,
                  activeColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
