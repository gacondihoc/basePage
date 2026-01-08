// Project: Sport Vision

import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/screens/confirm_re_test/confirm_re_test_provider.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/constants.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/widgets/app_layout.dart';
import 'package:sport_vision/src/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConfirmReTestScreen extends ConsumerStatefulWidget {
  const ConfirmReTestScreen({super.key});

  @override
  ConsumerState<ConfirmReTestScreen> createState() => _ConfirmReTestState();
}

class _ConfirmReTestState extends ConsumerState<ConfirmReTestScreen> {
  final _provider = ConfirmReTestNotifier.provider;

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
                    const AppText(
                      '練習モードは終了です。\nもういちど練習しますか?',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: getHeightSize(150)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(
                          flex: 3,
                        ),
                        Expanded(
                            flex: 3,
                            child: AppButton(
                              text: 'もういちど',
                              borderRadius: 25,
                              fontSize: 22,
                              backgroundColor: AppColors.CL_Color_2,
                              sound: false,
                              onPressed: () {
                                context.go('${AppRoutePath.start}/${StartMode.test.value}');
                              },
                            )
                        ),
                        const Spacer(
                          flex: 2,
                        ),
                        Expanded(
                            flex: 3,
                            child: AppButton(
                              text: 'やめる\n(トップページへもどる)',
                              borderRadius: 25,
                              fontSize: 18,
                              textColor: Colors.black,
                              borderColor: Colors.black,
                              backgroundColor: AppColors.CL_FFFFFF,
                              onPressed: () {
                                context.go(AppRoutePath.home);
                              },
                            )
                        ),
                        const Spacer(
                          flex: 3,
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget customAppButton({
    required VoidCallback onPressed,
    required double height,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.black),
          ),
          child: Center(
            child: RichText(
              textAlign: TextAlign.center,
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'やめる\n',
                    style: TextStyle(fontSize: 24, color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: '(トップページへもどる)',
                    style: TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

}
