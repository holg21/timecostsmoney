import 'package:flutter/material.dart';
import '../models/entry.dart';

class GridCell extends StatelessWidget {
  final DateTime date;
  final Entry? entry;
  final VoidCallback onTap;

  const GridCell({
    super.key,
    required this.date,
    this.entry,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color? color;
    IconData? icon;

    if (entry != null) {
      switch (entry!.status) {
        case HabitStatus.done:
          color = Colors.green.shade400;
          icon = Icons.check;
          break;
        case HabitStatus.missed:
          color = Colors.red.shade400;
          icon = Icons.close;
          break;
        case HabitStatus.pending:
          color = Colors.grey.shade200;
          break;
      }
    } else {
      color = Colors.grey.shade100; // Empty/Pending
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: icon != null
            ? Icon(icon, size: 20, color: Colors.white)
            : null,
      ),
    );
  }
}
