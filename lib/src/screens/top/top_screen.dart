// Project: Sport Vision

import 'package:sport_vision/src/screens/top/top_provider.dart';
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/widgets/app_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/widgets/app_text_field.dart';

class TopScreen extends ConsumerStatefulWidget {
  const TopScreen({super.key});

  @override
  ConsumerState<TopScreen> createState() => _TopState();
}

class _TopState extends ConsumerState<TopScreen> {
  final _provider = TopNotifier.provider;

  @override
  void initState() {
    super.initState();
    ref.read(_provider.notifier).init();
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      child: Column(
        children: [
          const AppTextField(),
          const SizedBox(
            height: 10,
          ),
          const AppTextField(),
          AppButton(
            text: 'Test Create User',
            onPressed: () {
              ref.read(_provider.notifier).createUser();
            },
          ),
        ],
      ),
    );
  }
}
