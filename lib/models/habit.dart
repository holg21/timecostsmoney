class Habit {
  final String id;
  final String name;
  final String? description;
  final double? targetValue;
  final String? unit;
  final DateTime createdAt;
  final bool isArchived;

  Habit({
    required this.id,
    required this.name,
    this.description,
    this.targetValue,
    this.unit,
    required this.createdAt,
    this.isArchived = false,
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
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      targetValue: map['targetValue'],
      unit: map['unit'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      isArchived: map['is_archived'] == 1,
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
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
