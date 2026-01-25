import 'package:flutter/material.dart';

class MoodTracker extends StatelessWidget {
  final int mood;
  final int motivation;
  final Function(int)? onMoodChanged;
  final Function(int)? onMotivationChanged;
  final bool isReadOnly;

  const MoodTracker({
    super.key,
    required this.mood,
    required this.motivation,
    this.onMoodChanged,
    this.onMotivationChanged,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Mood',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(5, (index) {
            final val = index + 1;
            return IconButton(
              icon: Icon(
                val <= mood ? Icons.star : Icons.star_border,
                color: isReadOnly
                    ? Colors.amber.withValues(alpha: 0.6)
                    : Colors.amber,
                size: 32,
              ),
              onPressed: isReadOnly ? null : () => onMoodChanged?.call(val),
            );
          }),
        ),
        const SizedBox(height: 16),
        const Text('Motivation',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Slider(
          value: motivation.toDouble(),
          min: 0,
          max: 5,
          divisions: 5,
          label: motivation.toString(),
          onChanged: isReadOnly
              ? null
              : (val) => onMotivationChanged?.call(val.toInt()),
        ),
      ],
    );
  }
}
