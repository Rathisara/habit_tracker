class HabitLogModel {
  const HabitLogModel({
    required this.id,
    required this.habitId,
    required this.completedDate,
    this.createdAt,
  });

  final String id;
  final String habitId;
  final DateTime completedDate;
  final DateTime? createdAt;

  HabitLogModel copyWith({String? id, String? habitId, DateTime? completedDate, DateTime? createdAt}) {
    return HabitLogModel(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      completedDate: completedDate ?? this.completedDate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory HabitLogModel.fromJson(Map<String, dynamic> json) {
    return HabitLogModel(
      id: json['id'] as String,
      habitId: json['habit_id'] as String,
      completedDate: DateTime.parse(json['completed_date'].toString()),
      createdAt: json['created_at'] == null ? null : DateTime.tryParse(json['created_at'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'habit_id': habitId,
      'completed_date': completedDate.toIso8601String().split('T').first,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}