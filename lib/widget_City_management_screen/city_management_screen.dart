import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widget_preview_screen/search_city_screen.dart';
import 'City_management_screen/search_bar_widget.dart';
import 'City_management_screen/city_card_widget.dart';
import 'City_management_screen/delete_bottom_bar_widget.dart';

class CityManagementScreen extends StatefulWidget {
  const CityManagementScreen({super.key});

  @override
  State<CityManagementScreen> createState() => _CityManagementScreenState();
}

class _CityManagementScreenState extends State<CityManagementScreen> {
  List<Map<String, dynamic>> savedCities = [];
  bool isSelectionMode = false;
  Set<int> selectedIndexes = {};

  @override
  void initState() {
    super.initState();
    _loadCities();
  }

  Future<void> _loadCities() async {
    final prefs = await SharedPreferences.getInstance();
    final String? citiesString = prefs.getString('saved_cities_list');

    if (citiesString != null) {
      setState(
        () => savedCities = List<Map<String, dynamic>>.from(
          jsonDecode(citiesString),
        ),
      );
    } else {
      setState(() {
        savedCities = [
          {'name': 'Hà Nội', 'temp': '32°', 'desc': 'Trời nắng'},
        ];
      });
    }
  }

  Future<void> _saveCities() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_cities_list', jsonEncode(savedCities));
  }

  void _openSearchScreen() async {
    final newCity = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SearchCityScreen()),
    );

    if (newCity != null) {
      setState(() {
        savedCities.add({
          'name': newCity['name'],
          'temp': newCity['temp'],
          'desc': newCity['desc'],
        });
      });
      _saveCities();
    }
  }

  void _deleteSelectedCities() {
    if (savedCities.length - selectedIndexes.length < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Phải giữ lại ít nhất 1 thành phố.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      final indexesToRemove = selectedIndexes.toList()
        ..sort((a, b) => b.compareTo(a));
      for (int i in indexesToRemove) {
        savedCities.removeAt(i);
      }
      selectedIndexes.clear();
      isSelectionMode = false;
    });

    _saveCities();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: isSelectionMode ? _buildSelectionAppBar() : _buildNormalAppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // 1. GỌI WIDGET TÌM KIẾM
            if (!isSelectionMode) SearchBarWidget(onTap: _openSearchScreen),

            const SizedBox(height: 20),

            // 2. GỌI WIDGET DANH SÁCH THÀNH PHỐ
            Expanded(
              child: ListView.builder(
                itemCount: savedCities.length,
                itemBuilder: (context, index) {
                  return CityCardWidget(
                    city: savedCities[index],
                    isSelectionMode: isSelectionMode,
                    isSelected: selectedIndexes.contains(index),
                    onLongPress: () {
                      setState(() {
                        isSelectionMode = true;
                        selectedIndexes.add(index);
                      });
                    },
                    onTap: () {
                      if (isSelectionMode) {
                        setState(() {
                          selectedIndexes.contains(index)
                              ? selectedIndexes.remove(index)
                              : selectedIndexes.add(index);
                        });
                      } else {
                        Navigator.pop(context, savedCities[index]['name']);
                      }
                    },
                    onCheckboxChanged: (bool? value) {
                      setState(() {
                        value == true
                            ? selectedIndexes.add(index)
                            : selectedIndexes.remove(index);
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: isSelectionMode
          ? null
          : FloatingActionButton(
              onPressed: _openSearchScreen,
              backgroundColor: Colors.blueAccent,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, color: Colors.white, size: 30),
            ),

      // 3. GỌI WIDGET BOTTOM BAR ĐỂ XÓA
      bottomNavigationBar: isSelectionMode
          ? DeleteBottomBarWidget(onDelete: _deleteSelectedCities)
          : null,
    );
  }

  AppBar _buildNormalAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF5F5F5),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.black),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Quản lý thành phố',
        style: TextStyle(color: Colors.black, fontSize: 20),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.checklist, color: Colors.black),
          onPressed: () => setState(() => isSelectionMode = true),
        ),
      ],
    );
  }

  AppBar _buildSelectionAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF5F5F5),
      elevation: 0,
      leading: TextButton(
        onPressed: () => setState(() {
          isSelectionMode = false;
          selectedIndexes.clear();
        }),
        child: const Text(
          'Hủy',
          style: TextStyle(color: Colors.blueAccent, fontSize: 16),
        ),
      ),
      title: Text(
        selectedIndexes.isEmpty
            ? 'Chọn mục'
            : 'Đã chọn ${selectedIndexes.length}',
        style: const TextStyle(color: Colors.black, fontSize: 18),
      ),
      centerTitle: true,
      actions: [
        TextButton(
          onPressed: () {
            setState(() {
              if (selectedIndexes.length == savedCities.length) {
                selectedIndexes.clear();
              } else {
                selectedIndexes = List.generate(
                  savedCities.length,
                  (index) => index,
                ).toSet();
              }
            });
          },
          child: Text(
            selectedIndexes.length == savedCities.length
                ? 'Bỏ chọn'
                : 'Chọn tất cả',
            style: const TextStyle(color: Colors.blueAccent, fontSize: 16),
          ),
        ),
      ],
    );
  }
}
