import 'package:flutter/material.dart';

class DeleteBottomBarWidget extends StatelessWidget {
  final VoidCallback onDelete;

  const DeleteBottomBarWidget({super.key, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      child: InkWell(
        onTap: onDelete,
        child: const SizedBox(
          height: 60,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.delete_outline, color: Colors.redAccent),
              Text(
                'Xóa',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
