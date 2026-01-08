// Project: Sport Vision

import 'package:sport_vision/src/base/base_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EyeTestResultForGuestNotifier extends BaseProvider<EyeTestResultForGuestState> {
  EyeTestResultForGuestNotifier(Ref ref)
      : super(
          EyeTestResultForGuestState(),
          ref,
        );

  static final provider = StateNotifierProvider<EyeTestResultForGuestNotifier, EyeTestResultForGuestState>(
    (ref) => EyeTestResultForGuestNotifier(ref),
  );

  void init() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {});
  }
}

class EyeTestResultForGuestState {}
