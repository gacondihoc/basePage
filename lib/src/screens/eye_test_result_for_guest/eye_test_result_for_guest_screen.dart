// Project: Sport Vision

import 'package:sport_vision/src/screens/eye_test_result_for_guest/eye_test_result_for_guest_provider.dart';
import 'package:sport_vision/src/widgets/app_layout.dart';
import 'package:sport_vision/src/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EyeTestResultForGuestScreen extends ConsumerStatefulWidget {
  const EyeTestResultForGuestScreen({super.key});

  @override
  ConsumerState<EyeTestResultForGuestScreen> createState() => _EyeTestResultForGuestState();
}

class _EyeTestResultForGuestState extends ConsumerState<EyeTestResultForGuestScreen> {
  final _provider = EyeTestResultForGuestNotifier.provider;

  @override
  void initState() {
    super.initState();
    ref.read(_provider.notifier).init();
  }

  @override
  Widget build(BuildContext context) {
    return const AppLayout(
      child: AppText('EyeTestResultForGuestNotifier'),
    );
  }
}
