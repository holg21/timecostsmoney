import 'package:flutter_test/flutter_test.dart';
import 'package:timecostsmoney/models/habit.dart';

void main() {
  group('Habit Frequency Tests', () {
    test('Habit takes default frequency (all days) if not provided', () {
      final habit = Habit(
        id: '1',
        name: 'Test',
        createdAt: DateTime.now(),
      );
      expect(habit.frequency, [1, 2, 3, 4, 5, 6, 7]);
    });

    test('Habit stores frequency correctly in toMap', () {
      final habit = Habit(
        id: '1',
        name: 'Test',
        createdAt: DateTime.now(),
        frequency: [1, 3, 5], // Mon, Wed, Fri
      );
      final map = habit.toMap();
      expect(map['frequency'], '1,3,5');
    });

    test('Habit restores frequency correctly fromMap', () {
      final map = {
        'id': '1',
        'name': 'Test',
        'created_at': DateTime.now().millisecondsSinceEpoch,
        'is_archived': 0,
        'frequency': '1,3,5',
      };
      final habit = Habit.fromMap(map);
      expect(habit.frequency, [1, 3, 5]);
    });

    test('Habit works with null frequency in map (backward compatibility)', () {
      final map = {
        'id': '1',
        'name': 'Test',
        'created_at': DateTime.now().millisecondsSinceEpoch,
        'is_archived': 0,
        // frequency missing
      };
      final habit = Habit.fromMap(map);
      expect(habit.frequency, [1, 2, 3, 4, 5, 6, 7]);
    });

    test('Habit works with empty frequency string in map', () {
      final map = {
        'id': '1',
        'name': 'Test',
        'created_at': DateTime.now().millisecondsSinceEpoch,
        'is_archived': 0,
        'frequency': '',
      };
      final habit = Habit.fromMap(map);
      expect(habit.frequency, [1, 2, 3, 4, 5, 6, 7]);
    });

    test('Logic: Habit matches specific day', () {
      final habit = Habit(
        id: '1',
        name: 'Test',
        createdAt: DateTime.now(),
        frequency: [1, 3, 5], // Mon, Wed, Fri
      );

      // check Monday (1)
      expect(habit.frequency.contains(1), true);
      // check Tuesday (2)
      expect(habit.frequency.contains(2), false);
    });
  });
}
