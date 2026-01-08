// Project: Sport Vision

import 'package:sport_vision/src/base/base_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/services/database.dart';

class ConfirmReTestNotifier extends BaseProvider<ConfirmReTestState> {
  ConfirmReTestNotifier(Ref ref)
      : super(
          ConfirmReTestState(),
          ref,
        );

  static final provider = StateNotifierProvider<ConfirmReTestNotifier, ConfirmReTestState>(
    (ref) => ConfirmReTestNotifier(ref),
  );

  final databaseHelper = locator<DatabaseHelper>();

  void init() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {});
  }

}

class ConfirmReTestState {}
