class DailyLog {
  final DateTime date;
  final int mood; // 1-5
  final int motivation; // 1-5
  final String? note;

  DailyLog({
    required this.date,
    this.mood = 0,
    this.motivation = 0,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String().split('T').first,
      'mood': mood,
      'motivation': motivation,
      'note': note,
    };
  }

  factory DailyLog.fromMap(Map<String, dynamic> map) {
    return DailyLog(
      date: DateTime.parse(map['date']),
      mood: map['mood'] ?? 0,
      motivation: map['motivation'] ?? 0,
      note: map['note'],
    );
  }

  DailyLog copyWith({
    DateTime? date,
    int? mood,
    int? motivation,
    String? note,
  }) {
    return DailyLog(
      date: date ?? this.date,
      mood: mood ?? this.mood,
      motivation: motivation ?? this.motivation,
      note: note ?? this.note,
    );
  }
}
