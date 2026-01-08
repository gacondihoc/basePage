// Project: sport_vision

import 'dart:convert';

import 'package:sqlite3/sqlite3.dart';

class EyeTestResult {
  EyeTestResult({
    required this.id,
    required this.userId,
    required this.score,
    required this.resultTest,
    required this.eyeCondition,
    required this.createdAt,
  });

  final int id;
  final String userId;
  final double score;
  final List<double> resultTest;
  final int eyeCondition;
  final DateTime createdAt;

  // Convert from Map to EyeTestResult object
  factory EyeTestResult.fromMap(Map<String, dynamic> map) {
    return EyeTestResult(
      id: map['id'] as int,
      userId: map['user_id'] as String,
      score: map['score'] as double,
      resultTest: List<double>.from(jsonDecode(map['scores'])),
      eyeCondition: map['eyeCondition'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // Convert EyeTestResult object to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'score': score,
      'resultTest': jsonEncode(resultTest),
      'eyeCondition': eyeCondition,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static void createTables(Database db) {
    db.execute('''
      CREATE TABLE IF NOT EXISTS eye_test_result (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        score REAL NOT NULL,
        result_test TEXT NOT NULL,
        eyeCondition INT NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users (user_id)
      );
    ''');
  }

  Future<void> insertEyeTestResult(Database db) async {
    db.execute(
      '''
      INSERT INTO eye_test_result (
        user_id, 
        score,
        result_test,
        eyeCondition
      ) 
      VALUES (?, ?, ?, ?)
      ''',
      [userId, score, resultTest, eyeCondition],
    );
  }

  Future<void> updateEyeTestResult(Database db) async {
    db.execute(
      '''
      UPDATE eye_test_result 
      SET 
        score = ? 
        result_test = ?
        eyeCondition = ?
      WHERE id = ?
    ''',
      [score, resultTest, eyeCondition, id],
    );
  }

  Future<void> deleteEyeTestResult(Database db) async {
    db.execute(
      'DELETE FROM eye_test_result WHERE id = ?',
      [id],
    );
  }
}
