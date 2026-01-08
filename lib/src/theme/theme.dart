// Project: Sport Vision


// ignore_for_file: constant_identifier_names
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static final theme = ThemeData(
    fontFamily: AppTheme.NotoSansJP,
    fontFamilyFallback: const ['Arial', 'sans-serif'],
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.CL_FFFFFF,
    textTheme: AppTheme.txtTheme,
    // primarySwatch: getMaterialColor(AppColors.CL_D9D9D9),
    unselectedWidgetColor: getMaterialColor(AppColors.CL_000000),
    appBarTheme: AppBarTheme(
      color: AppColors.CL_000000,
      foregroundColor: AppColors.CL_000000,
      iconTheme: const IconThemeData(color: AppColors.CL_000000),
      toolbarTextStyle: txtTheme.titleLarge,
      titleTextStyle: txtTheme.titleLarge,
      elevation: 0,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      foregroundColor: AppColors.CL_000000,
      backgroundColor: AppColors.CL_000000,
    ),
  );

  static const String NotoSansJP = 'NotoSansJP';

  static TextStyle txtStyle = TextStyle(
    fontSize: getSize(16),
    fontWeight: FontWeight.w400,
    color: AppColors.CL_000000,
  );

  static final labelStyle = TextStyle(
    fontSize: getSize(13),
    fontWeight: FontWeight.w900,
    color: AppColors.CL_000000,
  );

  static final placeholderStyle = TextStyle(
    fontSize: getSize(13),
    fontWeight: FontWeight.w500,
    color: AppColors.CL_000000,
  );

  static final errorStyle = TextStyle(
    fontSize: getSize(13),
    fontWeight: FontWeight.w500,
    color: AppColors.CL_E72418,
  );

  static final txtTheme = TextTheme(
    titleLarge: txtStyle.copyWith(
      fontSize: getSize(58),
      fontWeight: FontWeight.w500,
    ),
    titleMedium: txtStyle.copyWith(
      fontSize: getSize(32),
      fontWeight: FontWeight.w500,
    ),
    titleSmall: txtStyle.copyWith(
      fontSize: getSize(24),
      fontWeight: FontWeight.w500,
    ),
    labelLarge: txtStyle.copyWith(
      fontSize: getSize(24),
    ),
    labelMedium: txtStyle.copyWith(
      fontSize: getSize(16),
    ),
    labelSmall: txtStyle.copyWith(
      fontSize: getSize(14),
    ),
  );
}

class AppColors {
  AppColors._();

  static const CL_FFFFFF = Color(0xFFFFFFFF);
  static const CL_000000 = Color(0xFF000000);
  static const CL_FFDA01 = Color(0xFFFFDA01);
  static const CL_EA6088 = Color(0xFFEA6088);
  static const CL_F39700 = Color(0xFFF39700);
  static const CL_9D007C = Color(0xFF9D007C);
  static const CL_E72418 = Color(0xFFE72418);
  static const CL_BFC0C0 = Color(0xFFBFC0C0);
  static const CL_D5A9CB = Color(0xFFD5A9CB);
  static const CL_F4B4C1 = Color(0xFFF4B4C1);
  static const CL_FDDBA1 = Color(0xFFFDDBA1);
  static const CL_D9D9D9 = Color(0xFFD9D9D9);
  static const CL_404040 = Color(0xFF404040);
  static const CL_B4C7E7 = Color(0xFFB4C7E7);
  static const CL_1E90FF = Color(0xFF1E90FF);
  static const CL_32CD32 = Color(0xFF32CD32);
  static const CL_808080 = Color(0xFF808080);
  static const CL_FFFFCC = Color(0xFFFFFFCC);
  static const CL_333333 = Color(0xFF333333);
  static const CL_CCFFFF = Color(0xFFCCFFFF);
  static const CL_CCFFCC = Color(0xFFCCFFCC);
  static const CL_FFFF33 = Color(0xFFFFFF33);
  static const CL_66FFFF = Color(0xFF66FFFF);
  static const CL_Color_1 = Color.fromRGBO(255, 218, 1, 1);
  static const CL_Color_2 = Color.fromRGBO(234, 96, 136, 1);
  static const CL_Color_3 = Color.fromRGBO(243, 151, 0, 1);
  static const CL_Color_4 = Color.fromRGBO(157, 0, 124, 1);
  static const CL_Color_5 = Color.fromRGBO(231, 38, 24, 1);
  static const CL_Color_6 = Color.fromRGBO(191, 192, 192, 1);
  static const CL_Color_7 = Color.fromRGBO(213, 169, 203, 1);
  static const CL_Color_8 = Color.fromRGBO(244, 180, 193, 1);
  static const CL_Color_9 = Color.fromRGBO(253, 219, 161, 1);
  static const CL_Color_10 = Color.fromRGBO(217, 217, 217, 1);
  static const CL_Color_11 = Color.fromRGBO(64, 64, 64, 1);
  static const CL_Color_12 = Color.fromRGBO(180, 199, 231, 1);
}

MaterialColor getMaterialColor(Color color) {
  final int red = color.red;
  final int green = color.green;
  final int blue = color.blue;

  final Map<int, Color> shades = {
    50: Color.fromRGBO(red, green, blue, .1),
    100: Color.fromRGBO(red, green, blue, .2),
    200: Color.fromRGBO(red, green, blue, .3),
    300: Color.fromRGBO(red, green, blue, .4),
    400: Color.fromRGBO(red, green, blue, .5),
    500: Color.fromRGBO(red, green, blue, .6),
    600: Color.fromRGBO(red, green, blue, .7),
    700: Color.fromRGBO(red, green, blue, .8),
    800: Color.fromRGBO(red, green, blue, .9),
    900: Color.fromRGBO(red, green, blue, 1),
  };

  return MaterialColor(color.value, shades);
}
