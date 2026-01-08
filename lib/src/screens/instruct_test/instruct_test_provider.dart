// Project: Sport Vision

import 'package:sport_vision/src/base/base_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/services/database.dart';

class InstructTestNotifier extends BaseProvider<InstructTestState> {
  InstructTestNotifier(Ref ref)
      : super(
          InstructTestState(),
          ref,
        );

  static final provider = StateNotifierProvider<InstructTestNotifier, InstructTestState>(
    (ref) => InstructTestNotifier(ref),
  );

  final databaseHelper = locator<DatabaseHelper>();

  void init() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {});
  }

}

class InstructTestState {}
