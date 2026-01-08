// Project: web_remote_monitoring
// Copyright (c) 2023 M2M craft Co., Ltd.

import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefs {
  late SharedPreferences _prefs;

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  Future<void> clear() async {
    _prefs.clear();
  }


  static Future<void> saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('isLoggedInfo', userId);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('isLoggedInfo');
  }

  static Future<void> setEyeCondition(int eyeCondition) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('eyeCondition', eyeCondition);
  }

  static Future<int?> getEyeCondition() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('eyeCondition');
  }

  static Future<void> setOnceAgain(bool onceAgain) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onceAgain', onceAgain);
  }

  static Future<bool?> getOnceAgain() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onceAgain');
  }

  static Future<void> setIsNotExportCsv(bool isNotExportCsv) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isNotExportCsv', isNotExportCsv);
  }

  static Future<bool?> getIsNotExportCsv() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isNotExportCsv');
  }
}
