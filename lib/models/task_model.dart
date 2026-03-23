import 'dart:convert';

class Task {
  final int id;
  String text;
  bool completed;
  bool permanent;
  String dueDate; // YYYY-MM-DD

  Task({
    required this.id,
    required this.text,
    required this.completed,
    required this.permanent,
    required this.dueDate,
  });

  Task copyWith({
    int? id,
    String? text,
    bool? completed,
    bool? permanent,
    String? dueDate,
  }) {
    return Task(
      id: id ?? this.id,
      text: text ?? this.text,
      completed: completed ?? this.completed,
      permanent: permanent ?? this.permanent,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'completed': completed,
      'permanent': permanent,
      'dueDate': dueDate,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int,
      text: map['text'] as String,
      completed: map['completed'] as bool,
      permanent: map['permanent'] as bool,
      dueDate: map['dueDate'] as String,
    );
  }

  String toJson() => json.encode(toMap());
  factory Task.fromJson(String source) =>
      Task.fromMap(json.decode(source) as Map<String, dynamic>);

  static String toDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static String todayKey() => toDateKey(DateTime.now());
}
