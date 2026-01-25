class Habit {
  final String id;
  final String name;
  final String? description;
  final double? targetValue;
  final String? unit;
  final DateTime createdAt;
  final bool isArchived;
  final List<int> frequency; // 1 = Monday, 7 = Sunday
  final String? emoji;

  Habit({
    required this.id,
    required this.name,
    this.description,
    this.targetValue,
    this.unit,
    required this.createdAt,
    this.isArchived = false,
    this.frequency = const [1, 2, 3, 4, 5, 6, 7],
    this.emoji,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'targetValue': targetValue,
      'unit': unit,
      'created_at': createdAt.millisecondsSinceEpoch,
      'is_archived': isArchived ? 1 : 0,
      'frequency': frequency.join(','),
      'emoji': emoji,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    List<int> parseFrequency(String? freqStr) {
      if (freqStr == null || freqStr.isEmpty) {
        return [1, 2, 3, 4, 5, 6, 7]; // Default if missing
      }
      try {
        return freqStr.split(',').map((e) => int.parse(e)).toList();
      } catch (e) {
        return [1, 2, 3, 4, 5, 6, 7]; // Fallback on error
      }
    }

    return Habit(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      targetValue: map['targetValue'],
      unit: map['unit'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      isArchived: map['is_archived'] == 1,
      frequency: parseFrequency(map['frequency']),
      emoji: map['emoji'],
    );
  }

  Habit copyWith({
    String? id,
    String? name,
    String? description,
    double? targetValue,
    String? unit,
    DateTime? createdAt,
    bool? isArchived,
    List<int>? frequency,
    String? emoji,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      isArchived: isArchived ?? this.isArchived,
      frequency: frequency ?? this.frequency,
      emoji: emoji ?? this.emoji,
    );
  }
}
