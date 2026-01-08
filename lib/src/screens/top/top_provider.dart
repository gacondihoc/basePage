// Project: Sport Vision

import 'package:sport_vision/src/base/base_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/models/users.dart';
import 'package:sport_vision/src/services/database.dart';

class TopNotifier extends BaseProvider<TopState> {
  TopNotifier(Ref ref)
      : super(
          TopState(),
          ref,
        );

  static final provider = StateNotifierProvider<TopNotifier, TopState>(
    (ref) => TopNotifier(ref),
  );

  final databaseHelper = locator<DatabaseHelper>();

  void init() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {});
  }

  createUser() {
    final user = Users(
      userId: 'M123456675',
      birthdate: '2023/11/11',
      rightSphereDegree: -10,
      rightCylinderPower: -10,
      rightShaft: -10,
      rightContactLensPower: -10,
      leftSphereDegree: -10,
      leftCylinderPower: -10,
      leftShaft: -10,
      leftContactLensPower: -10,
    );
    user.insertUser(databaseHelper.db);
    final result = databaseHelper.db.select('SELECT * FROM users');
    final users = result.map((row) => Users.fromMap(row)).toList();
    print(users);
  }
}

class TopState {}
