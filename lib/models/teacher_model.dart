import 'subject_model.dart';

class Teacher {
  final int? id;
  final String name;
  final String color;
  final List<Subject> subjects; // The linked subjects

  Teacher({
    this.id,
    required this.name,
    required this.color,
    this.subjects = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color,
    };
  }

  factory Teacher.fromMap(Map<String, dynamic> map, List<Subject> subjects) {
    return Teacher(
      id: map['id'],
      name: map['name'],
      color: map['color'],
      subjects: subjects,
    );
  }
}