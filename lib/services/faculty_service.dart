import '../models/teacher_model.dart';
import '../models/subject_model.dart';
import 'database_helper.dart';

class FacultyService {
  // Logic to fetch all faculty and their nested subjects
  Future<List<Teacher>> fetchAllFaculty() async {
    return await DatabaseHelper.instance.getAllTeachers();
  }

  // Logic to process the raw input and save to DB
  Future<void> processAndSave({
    int? id,
    required String name,
    required List<String> subjects,
  }) async {
    // Filter out empty strings and map to Subject models
    final subjectModels = subjects
        .where((s) => s.trim().isNotEmpty)
        .map((name) => Subject(name: name.trim()))
        .toList();

    final teacher = Teacher(
      id: id,
      name: name.trim(),
      color: "#00BFA5", // We can expand this to a color picker later
      subjects: subjectModels,
    );

    await DatabaseHelper.instance.upsertTeacher(teacher);
  }

  // Logic to delete faculty
  Future<void> deleteFaculty(int id) async {
    await DatabaseHelper.instance.deleteTeacher(id);
  }
}