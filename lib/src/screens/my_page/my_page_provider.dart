// Project: Sport Vision

import 'package:sport_vision/src/base/base_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyPageNotifier extends BaseProvider<MyPageState> {
  MyPageNotifier(Ref ref)
      : super(
          MyPageState(),
          ref,
        );

  static final provider = StateNotifierProvider<MyPageNotifier, MyPageState>(
    (ref) => MyPageNotifier(ref),
  );

  void init() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {});
  }
}

class MyPageState {}
