import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../providers/data_providers.dart';

class AddHabitDialog extends ConsumerStatefulWidget {
  final Habit? habit;
  const AddHabitDialog({super.key, this.habit});

  @override
  ConsumerState<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends ConsumerState<AddHabitDialog> {
  late TextEditingController _controller;
  late TextEditingController _descController;
  late TextEditingController _emojiController;
  late List<int> _selectedDays;

  // Simple keyword map for auto-suggestion
  final Map<String, String> _emojiKeywords = {
    'run': '🏃',
    'walk': '🚶',
    'gym': '🏋️',
    'sport': '🏅',
    'read': '📖',
    'book': '📚',
    'study': '🎓',
    'code': '💻',
    'program': '👨‍💻',
    'work': '💼',
    'water': '💧',
    'drink': '🥤',
    'sleep': '😴',
    'bed': '🛏️',
    'meditate': '🧘',
    'yoga': '🧘‍♀️',
    'eat': '🍽️',
    'cook': '🍳',
    'diet': '🥗',
    'clean': '🧹',
    'wash': '🧼',
    'money': '💰',
    'save': '🏦',
    'draw': '🎨',
    'art': '🖌️',
    'music': '🎵',
    'guitar': '🎸',
    'piano': '🎹',
  };

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.name ?? '');
    _descController =
        TextEditingController(text: widget.habit?.description ?? '');
    _emojiController = TextEditingController(text: widget.habit?.emoji ?? '📝');
    _selectedDays = widget.habit?.frequency.toList() ?? [1, 2, 3, 4, 5, 6, 7];

    _controller.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    // Only auto-suggest if user hasn't manually changed it significantly (heuristic)
    // Or just always suggest if current emoji is default '📝'
    if (_emojiController.text == '📝' || _emojiController.text.isEmpty) {
      final name = _controller.text.toLowerCase();
      for (final entry in _emojiKeywords.entries) {
        if (name.contains(entry.key)) {
          _emojiController.text = entry.value;
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _descController.dispose();
    _emojiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.habit != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit Habit' : 'New Habit'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  margin: const EdgeInsets.only(right: 8),
                  child: TextField(
                    controller: _emojiController,
                    decoration: const InputDecoration(labelText: 'Icon'),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                        labelText: 'Habit Name', hintText: 'e.g. Morning Run'),
                    autofocus: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'e.g. 5km around the park'),
            ),
            const SizedBox(height: 16),
            const Text('Frequency:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              children: [
                _buildDayChip('Mon', 1),
                _buildDayChip('Tue', 2),
                _buildDayChip('Wed', 3),
                _buildDayChip('Thu', 4),
                _buildDayChip('Fri', 5),
                _buildDayChip('Sat', 6),
                _buildDayChip('Sun', 7),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final name = _controller.text.trim();
            final desc = _descController.text.trim();
            final emoji = _emojiController.text.trim();

            if (name.isNotEmpty) {
              if (_selectedDays.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Please select at least one day')),
                );
                return;
              }
              try {
                if (isEditing) {
                  final updatedHabit = widget.habit!.copyWith(
                    name: name,
                    description: desc.isEmpty ? null : desc,
                    frequency: _selectedDays,
                    emoji: emoji.isEmpty ? null : emoji,
                  );
                  await ref
                      .read(habitsProvider.notifier)
                      .updateHabit(updatedHabit);
                } else {
                  await ref.read(habitsProvider.notifier).addHabit(
                        name,
                        description: desc.isEmpty ? null : desc,
                        frequency: _selectedDays,
                        emoji: emoji.isEmpty ? null : emoji,
                      );
                  // Wait! Logic below handles addHabit with existing params.
                  // I need to update addHabit signature in data_providers FIRST
                  // or pass it somehow.
                  // For now let's assume I will update the provider next.
                }
                if (context.mounted) Navigator.pop(context);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            }
          },
          child: Text(isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }

  Widget _buildDayChip(String label, int dayIndex) {
    final isSelected = _selectedDays.contains(dayIndex);
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        setState(() {
          if (selected) {
            _selectedDays.add(dayIndex);
            _selectedDays.sort();
          } else {
            _selectedDays.remove(dayIndex);
          }
        });
      },
    );
  }
}
