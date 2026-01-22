enum HabitStatus { pending, done, missed }

class Entry {
  final String id;
  final String habitId;
  final DateTime date;
  final HabitStatus status;
  final double? score;
  final String? note;
  final DateTime updatedAt;

  Entry({
    required this.id,
    required this.habitId,
    required this.date,
    this.status = HabitStatus.pending,
    this.score,
    this.note,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habit_id': habitId,
      'date': date.toIso8601String().split('T').first, // Store as YYYY-MM-DD
      'status': status.index,
      'score': score,
      'note': note,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory Entry.fromMap(Map<String, dynamic> map) {
    return Entry(
      id: map['id'],
      habitId: map['habit_id'],
      date: DateTime.parse(map['date']),
      status: HabitStatus.values[map['status']],
      score: map['score'],
      note: map['note'],
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']),
    );
  }

  Entry copyWith({
    String? id,
    String? habitId,
    DateTime? date,
    HabitStatus? status,
    double? score,
    String? note,
    DateTime? updatedAt,
  }) {
    return Entry(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      date: date ?? this.date,
      status: status ?? this.status,
      score: score ?? this.score,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
