
import 'package:flutter/material.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/widgets/app_button.dart';

void showErrorGroupDialog(BuildContext context, String textErr) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      contentPadding: const EdgeInsets.all(40),
      title: Image.asset(
        'assets/icons/error.png',
        width: getWidthSize(80),
        height: getHeightSize(80),
      ),
      content: Text(
        textErr,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 20,
          color: AppColors.CL_000000,
        ),
      ),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppButton(
              text: 'OK',
              width: 250,
              borderRadius: 25,
              height: 50,
              backgroundColor: AppColors.CL_Color_12,
              textColor: AppColors.CL_000000,
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ],
    ),
  );
}