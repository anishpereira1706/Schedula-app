class Subject {
  final int? id;
  final int? teacherId; // The Foreign Key
  final String name;

  Subject({this.id, this.teacherId, required this.name});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teacher_id': teacherId,
      'name': name,
    };
  }

  factory Subject.fromMap(Map<String, dynamic> map) {
    return Subject(
      id: map['id'],
      teacherId: map['teacher_id'],
      name: map['name'],
    );
  }
}