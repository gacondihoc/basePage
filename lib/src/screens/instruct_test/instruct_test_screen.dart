// Project: Sport Vision

import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/screens/confirm_re_test/confirm_re_test_provider.dart';
import 'package:sport_vision/src/screens/instruct_test/instruct_test_provider.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/constants.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/widgets/app_layout.dart';
import 'package:sport_vision/src/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InstructTestScreen extends ConsumerStatefulWidget {
  const InstructTestScreen({
    required this.mode,
    Key? key,
  }) : super(key: key);

  final StartMode mode;

  @override
  ConsumerState<InstructTestScreen> createState() => _InstructTestState();
}

class _InstructTestState extends ConsumerState<InstructTestScreen> {
  final _provider = InstructTestNotifier.provider;

  @override
  void initState() {
    super.initState();
    ref.read(_provider.notifier).init();
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      isLoggedIn: false,
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.mode == StartMode.test)
                      const AppText(
                        'ターゲットが画面の中に1個ずつ出てきます。\nなるべく速く、正確にタッチしてみましょう。',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    if (widget.mode == StartMode.test)
                      SizedBox(height: getHeightSize(150)),
                    AppButton(
                      text: 'スタート',
                      width: getWidthSize(250),
                      borderRadius: 25,
                      backgroundColor: AppColors.CL_Color_4,
                      sound: false,
                      onPressed: () {
                        if (widget.mode == StartMode.test) {
                          context.go('${AppRoutePath.start}/${StartMode.test.value}');
                        } else {
                          context.go('${AppRoutePath.start}/${StartMode.notLogin.value}');
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              text: 'トップページへ戻る',
              width: getWidthSize(320),
              height: getHeightSize(60),
              borderRadius: 20,
              backgroundColor: AppColors.CL_Color_5,
              onPressed: () {
                context.go(AppRoutePath.home);
              },
            ),
          ),
        ],
      ),
    );
  }
}
