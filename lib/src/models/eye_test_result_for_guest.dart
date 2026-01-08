// Project: sport_vision

import 'dart:convert';
import 'package:sqlite3/sqlite3.dart';

class EyeTestResultForGuest {
  EyeTestResultForGuest({
    required this.id,
    required this.name,
    required this.score,
    required this.resultTest,
    required this.createdAt,
  });

  final int id;
  final String name;
  final double score;
  final List<double> resultTest;
  final DateTime createdAt;

  // Convert from Map
  factory EyeTestResultForGuest.fromMap(Map<String, dynamic> map) {
    return EyeTestResultForGuest(
      id: map['id'] as int,
      name: map['name'] as String,
      score: map['score'] as double,
      resultTest: List<double>.from(jsonDecode(map['scores'])),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'score': score,
      'resultTest': jsonEncode(resultTest),
      'created_at': createdAt.toIso8601String(),
    };
  }

  static void createTables(Database db) {
    db.execute('''
      CREATE TABLE IF NOT EXISTS eye_test_result_for_guest (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (LENGTH(name) BETWEEN 1 AND 30),
        score TEXT NOT NULL,
        resultTest TEXT NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      );
    ''');
  }

  Future<void> insertEyeTestResultForGuest(Database db) async {
    db.execute(
      '''
      INSERT INTO eye_test_result_for_guest (
        name, 
        score,
        resultTest
      ) 
      VALUES (?, ?, ?)
      ''',
      [name, score, jsonEncode(resultTest)],
    );
  }

  Future<void> updateEyeTestResultForGuest(Database db) async {
    db.execute(
      '''
      UPDATE eye_test_result_for_guest 
      SET 
        name = ?, 
        scores = ?,
        resultTest = ? 
      WHERE id = ?
    ''',
      [name, score, jsonEncode(resultTest), id],
    );
  }

  Future<void> deleteEyeTestResultForGuest(Database db) async {
    db.execute(
      'DELETE FROM eye_test_result_for_guest WHERE id = ?',
      [id],
    );
  }
}
