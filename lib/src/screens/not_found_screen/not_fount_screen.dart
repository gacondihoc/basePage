// Project: Sport Vision


import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/widgets/app_text.dart';
import 'package:flutter/material.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AppText(
          '404 - Page Not Found',
          style: TextStyle(
            fontSize: getSize(18),
          ),
        ),
      ),
    );
  }
}
