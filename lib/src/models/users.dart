// Project: sport_vision
import 'package:sqlite3/sqlite3.dart';

class Users {
  Users({
    required this.userId,
    required this.birthdate,
    required this.rightSphereDegree,
    required this.rightCylinderPower,
    required this.rightShaft,
    required this.rightContactLensPower,
    required this.leftSphereDegree,
    required this.leftCylinderPower,
    required this.leftShaft,
    required this.leftContactLensPower,
    this.userIdNew,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String userId;
  final String birthdate;

  final double rightSphereDegree;
  final double rightCylinderPower;
  final int rightShaft;
  final double rightContactLensPower;

  final double leftSphereDegree;
  final double leftCylinderPower;
  final int leftShaft;
  final double leftContactLensPower;

  DateTime createdAt;

  String? userIdNew;

  // Convert from Map
  factory Users.fromMap(Map<String, dynamic> map) {
    return Users(
      userId: map['user_id'] as String,
      birthdate: map['birthdate'] as String,
      rightSphereDegree: map['right_sphere_degree'] as double,
      rightCylinderPower: map['right_cylinder_power'] as double,
      rightShaft: (map['right_shaft'] as num).toInt(),
      rightContactLensPower: map['right_contact_lens_power'] as double,
      leftSphereDegree: map['left_sphere_degree'] as double,
      leftCylinderPower: map['left_cylinder_power'] as double,
      leftShaft: (map['left_shaft'] as num).toInt(),
      leftContactLensPower: map['left_contact_lens_power'] as double,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'birthdate': birthdate,
      'right_sphere_degree': rightSphereDegree,
      'right_cylinder_power': rightCylinderPower,
      'right_shaft': rightShaft,
      'right_contact_lens_power': rightContactLensPower,
      'left_sphere_degree': leftSphereDegree,
      'left_cylinder_power': leftCylinderPower,
      'left_shaft': leftShaft,
      'left_contact_lens_power': leftContactLensPower,
      'created_at':
          createdAt.toIso8601String(), // Convert DateTime to ISO 8601 string
    };
  }

  static void createTables(Database db) {
    db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        user_id TEXT UNIQUE NOT NULL CHECK (LENGTH(user_id) <= 11),
        birthdate TEXT NOT NULL CHECK (LENGTH(birthdate) = 10),
      
        right_sphere_degree REAL,
        right_cylinder_power REAL,
        right_shaft INTEGER,
        right_contact_lens_power REAL,
      
        left_sphere_degree REAL,
        left_cylinder_power REAL,
        left_shaft INTEGER,
        left_contact_lens_power REAL,
      
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      );
    ''');
  }

  Future<void> getUser(Database db) async {
    db.execute(
      'SELECT * FROM users WHERE user_id = ? AND birthdate = ?',
      [userId, birthdate],
    );
  }

  insertUser(Database db) {
    db.execute(
      '''
      INSERT INTO users (
        user_id, 
        birthdate, 
        right_sphere_degree, 
        right_cylinder_power, 
        right_shaft, 
        right_contact_lens_power, 
        left_sphere_degree, 
        left_cylinder_power, 
        left_shaft, 
        left_contact_lens_power
      ) 
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        userId,
        birthdate,
        rightSphereDegree,
        rightCylinderPower,
        rightShaft,
        rightContactLensPower,
        leftSphereDegree,
        leftCylinderPower,
        leftShaft,
        leftContactLensPower,
      ],
    );
  }

  Future<void> updateUser(Database db) async {
    db.execute(
      '''
      UPDATE users 
      SET 
        user_id = ?,
        birthdate = ?, 
        right_sphere_degree = ?, 
        right_cylinder_power = ?, 
        right_shaft = ?, 
        right_contact_lens_power = ?, 
        left_sphere_degree = ?, 
        left_cylinder_power = ?, 
        left_shaft = ?, 
        left_contact_lens_power = ?
      WHERE user_id = ?
    ''',
      [
        userIdNew,
        birthdate,
        rightSphereDegree,
        rightCylinderPower,
        rightShaft,
        rightContactLensPower,
        leftSphereDegree,
        leftCylinderPower,
        leftShaft,
        leftContactLensPower,
        userId
      ],
    );
  }

  Future<void> deleteUser(Database db) async {
    db.execute(
      'DELETE FROM users WHERE user_id = ?',
      [userId],
    );
  }
}
