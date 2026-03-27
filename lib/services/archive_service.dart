import 'dart:convert';
import 'package:flutter/material.dart';
import 'database_helper.dart';
import '../models/teacher_model.dart';
import '../models/subject_model.dart';

class ArchiveModel {
  final int? id;
  final String title;
  final Map<String, dynamic> config;
  final Map<String, Map<String, dynamic>> gridData;
  final DateTime createdAt;

  ArchiveModel({
    this.id,
    required this.title,
    required this.config,
    required this.gridData,
    required this.createdAt,
  });
}

class ArchiveService {
  final _db = DatabaseHelper.instance;

  Future<void> saveArchive(Map<String, dynamic> config, Map<String, Map<String, dynamic>> gridData, {int? existingId}) async {
    final configCopy = Map<String, dynamic>.from(config);
    if (configCopy['startTime'] is TimeOfDay) {
      final tod = configCopy['startTime'] as TimeOfDay;
      configCopy['startTime'] = '${tod.hour}:${tod.minute}';
    }

    final gridJson = {};
    gridData.forEach((key, map) {
      gridJson[key] = {
        'teacher_name': (map['teacher'] as Teacher).name,
        'teacher_id': (map['teacher'] as Teacher).id,
        'subject_name': (map['subject'] as Subject).name,
      };
    });

    final payload = jsonEncode({
      'config': configCopy,
      'gridData': gridJson,
    });

    final db = await _db.database;
    if (existingId == null) {
      await db.insert('archives', {
        'title': configCopy['title'],
        'config_json': payload,
        'created_at': DateTime.now().toIso8601String(),
      });
    } else {
      await db.update('archives', {
        'title': configCopy['title'],
        'config_json': payload,
      }, where: 'id = ?', whereArgs: [existingId]);
    }
  }

  Future<List<ArchiveModel>> fetchArchives() async {
    final db = await _db.database;
    final result = await db.query('archives', orderBy: 'created_at DESC');
    
    List<ArchiveModel> archives = [];
    for (var row in result) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(row['config_json'] as String);
        final config = decoded['config'] as Map<String, dynamic>;
        
        // Restore TimeOfDay
        if (config['startTime'] is String && config['startTime'].toString().contains(':')) {
          final parts = config['startTime'].toString().split(':');
          config['startTime'] = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
        }

        final Map<String, Map<String, dynamic>> gridData = {};
        if (decoded['gridData'] != null) {
          (decoded['gridData'] as Map).forEach((key, value) {
            gridData[key.toString()] = {
              'teacher': Teacher(id: value['teacher_id'], name: value['teacher_name'], color: "0xFF000000", subjects: []),
              'subject': Subject(name: value['subject_name']),
            };
          });
        }

        archives.add(ArchiveModel(
          id: row['id'] as int,
          title: row['title'] as String,
          config: config,
          gridData: gridData,
          createdAt: DateTime.parse(row['created_at'] as String),
        ));
      } catch (e) {
        print("Error decoding archive: $e");
      }
    }
    return archives;
  }
  
  Future<void> deleteArchive(int id) async {
    final db = await _db.database;
    await db.delete('archives', where: 'id = ?', whereArgs: [id]);
  }
}
