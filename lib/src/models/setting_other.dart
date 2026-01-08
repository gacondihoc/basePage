// Project: sport_vision


import 'package:sqlite3/sqlite3.dart';

class SettingOther {
  SettingOther({
    required this.time,
    required this.shape,
    required this.contrast,
    required this.patternSelection,
    required this.createdAt,
  });

  final int time;
  final int shape;
  final int contrast;
  final int patternSelection;
  final DateTime createdAt;

  factory SettingOther.fromMap(Map<String, dynamic> map) {
    return SettingOther(
      time: map['time'] as int,
      shape: map['shape'] as int,
      contrast: map['contrast'] as int,
      patternSelection: map['patternSelection'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'time': time,
      'shape': shape,
      'contrast': contrast,
      'patternSelection': patternSelection,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static void createTables(Database db) {
    db.execute('''
      CREATE TABLE IF NOT EXISTS setting_other (
        time INTEGER NOT NULL DEFAULT 1,
        shape INTEGER NOT NULL DEFAULT 0,
        contrast INTEGER NOT NULL DEFAULT 100,
        patternSelection INTEGER NOT NULL DEFAULT 1,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      );
    ''');
  }

  Future<void> insertSettingOther(Database db) async {
    db.execute(
      '''
      INSERT INTO setting_other (time, shape, contrast, patternSelection) 
      VALUES (?, ?, ?, ?)
      ''',
      [time, shape, contrast, patternSelection],
    );
  }

  Future<void> updateSettingOther(Database db) async {
    db.execute(
      '''
      UPDATE setting_other 
      SET time = ? , shape = ?, contrast = ?, patternSelection = ?
      ''',
      [time , shape, contrast],
    );
  }

  Future<void> deleteSettingByGroup(Database db) async {
    db.execute(
      'DELETE FROM setting_other'
    );
  }
}

