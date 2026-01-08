// Project: sport_vision

import 'dart:convert';

import 'package:sport_vision/src/models/setting.dart';
import 'package:sqlite3/sqlite3.dart';

class TargetPattern {
  TargetPattern({
    required this.patternId,
    this.name,
    required this.settings,
  });

  final int patternId;
  final String? name;
  final List<Setting> settings;

  factory TargetPattern.fromMap(
      Map<String, dynamic> map, List<Setting> settings) {
    return TargetPattern(
      patternId: map['pattern_id'] as int,
      name: map['name'] as String?,
      settings: settings,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pattern_id': patternId,
      'name': name,
      // The settings will be stored as a JSON string in the database.
      'settings_json': jsonEncode(settings.map((s) => s.toMap()).toList()),
    };
  }

  static void createTables(Database db) {
    db.execute('''
      CREATE TABLE IF NOT EXISTS target_patterns (
        pattern_id INTEGER PRIMARY KEY,
        name TEXT,
        settings_json TEXT NOT NULL
      );
    ''');

    // Initialize with 5 empty patterns if they don't exist
    for (int i = 1; i <= 5; i++) {
      final result =
          db.select('SELECT * FROM target_patterns WHERE pattern_id = ?', [i]);
      if (result.isEmpty) {
        db.execute('''
          INSERT INTO target_patterns (pattern_id, name, settings_json)
          VALUES (?, ?, '[]');
        ''', [i, 'パターン $i']);
      }
    }
  }
}
