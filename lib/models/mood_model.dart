class MoodModel {
  final int mood;
  final String? note;
  final DateTime createdAt;

  MoodModel({
    required this.mood,
    this.note,
    required this.createdAt,
  });

  factory MoodModel.fromMap(Map<String, dynamic> map) {
    return MoodModel(
      mood: int.parse(map['mood'].toString()),
      note: map['note'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
