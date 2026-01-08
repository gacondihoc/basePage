// Project: Sport Vision

import 'package:sport_vision/src/screens/my_page/my_page_provider.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/utils/supporting_files/i18n.dart';
import 'package:sport_vision/src/utils/supporting_files/lang.dart';
import 'package:sport_vision/src/widgets/app_layout.dart';
import 'package:sport_vision/src/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/widgets/app_text_field.dart';

class MyPageScreen extends ConsumerStatefulWidget {
  const MyPageScreen({super.key});

  @override
  ConsumerState<MyPageScreen> createState() => _MyPageState();
}

class _MyPageState extends ConsumerState<MyPageScreen> {
  final _provider = MyPageNotifier.provider;

  @override
  void initState() {
    super.initState();
    ref.read(_provider.notifier).init();
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      title: i18n(Lang.SCREEN_TITLE_MY_PAGE),
      child: Column(
        children: [
          Center(
            child: SizedBox(
              width: getSize(695),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: getWidthSize(160),
                        child: AppText(i18n(Lang.MY_PAGE_ID)),
                      ),
                      const Expanded(
                        child: AppTextField(
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: getWidthSize(160),
                        child: AppText(i18n(Lang.MY_PAGE_BIRTH_DATE)),
                      ),
                      const Expanded(
                        child: AppTextField(
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
