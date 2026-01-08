// Project: Sport Vision


import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Get size by dimension screen
///
/// /// Parameter [int] size
/// Return [double]
double getSize(num size) {
  if(kIsWeb) {
    return size.toDouble();
  }
  final device = MediaQueryData.fromView(
    WidgetsBinding.instance.platformDispatcher.views.first,
  ).size;

  final deviceWidth = device.width;
  final deviceHeight = device.height;

  const baseWidth = 1920;
  const BASE_HEIGHT = 1024;

  final widthPercent = deviceWidth / baseWidth;
  final heightPercent = deviceHeight / BASE_HEIGHT;

  final scale = min(widthPercent, heightPercent);

  final res = size * scale;

  if (res > 0) {
    return res;
  } else {
    return size.toDouble();
  }
}

double getWidthSize(int size) {
  if(kIsWeb) {
    return size.toDouble();
  }
  final device = MediaQueryData.fromView(
    WidgetsBinding.instance.platformDispatcher.views.first,
  ).size;

  final deviceWidth = device.width;

  const baseWidth = 1920;

  final widthPercent = deviceWidth / baseWidth;
  return size * widthPercent;
}

double getHeightSize(int size) {
  if(kIsWeb) {
    return size.toDouble();
  }
  final device = MediaQueryData.fromView(
    WidgetsBinding.instance.platformDispatcher.views.first,
  ).size;
  final deviceHeight = device.height;

  const BASE_HEIGHT = 1024;

  final heightPercent = deviceHeight / BASE_HEIGHT;
  return size * heightPercent;
}
