class Assignment {
  final String id;
  final String title;
  final DateTime dueDate;
  final int difficulty; // 1 = easy, 2 = medium, 3 = hard
  final double estimatedHours;

  const Assignment({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.difficulty,
    required this.estimatedHours,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'dueDate': dueDate.toIso8601String(),
        'difficulty': difficulty,
        'estimatedHours': estimatedHours,
      };

  factory Assignment.fromMap(Map<String, dynamic> map) => Assignment(
        id: map['id'] as String,
        title: map['title'] as String,
        dueDate: DateTime.parse(map['dueDate'] as String),
        difficulty: map['difficulty'] as int,
        estimatedHours: (map['estimatedHours'] as num).toDouble(),
      );
}
