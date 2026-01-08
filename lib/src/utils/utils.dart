// Project: Sport Vision


import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/services/database.dart';

final databaseHelper = locator<DatabaseHelper>();

/// Get message
///
/// Parameter [String] message
/// Parameter [List<String>] param
/// Return [bool]
String getMessage(String message, List<String> param) {
  var msg = message;
  if (param.isEmpty) {
    return message;
  }
  for (int i = 0; i < param.length; i++) {
    msg = msg.replaceAll('{$i}', param[i]);
  }
  return msg;
}

/// Validate Email
///
/// Parameter [String] value
/// Return [bool]
bool isEmail(String value) {
  return RegExp(r'^([A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,})$')
      .hasMatch(value);
}

// /// Validate Password
// ///
// /// Parameter [String] value
// /// Return [bool]
bool isValidPassword(String password) {
  return RegExp(r'^(?=.*[A-Z])(?=.*[!@#\\$&*~])[A-Za-z\d!@#\\$&*~]{8,16}$')
      .hasMatch(password);
}

bool isValidPhoneNumber(String phoneNumber) {
  return RegExp(r'^0\d{9,10}$').hasMatch(phoneNumber.replaceAll('-', ''));
}

/// Check validate All
///
/// Parameter [List<String>] listMessage
/// Return [bool]
bool validAll(List<String> listMessage) {
  bool invalid = false;
  for (final el in listMessage) {
    if (el.isNotEmpty) {
      invalid = true;
      break;
    }
  }
  return invalid;
}

/// Format Currency
///
/// Parameter [int] currency
String formatCurrency(int currency) {
  return NumberFormat.currency(locale: 'ja_JP', symbol: '').format(currency);
}

String formatPhoneNumber(String phoneNumber) {
  return phoneNumber.replaceAllMapped(
    RegExp(r'(\d{4})(\d{3})(\d{4})'),
    (m) => '${m[1]}-${m[2]}-${m[3]}',
  );
}

/// Format HHMMSS
///
/// Parameter [int] seconds
String formatHHMMSS(int seconds) {
  var value = seconds;
  if (value != 0) {
    final int hours = (value / 3600).truncate();
    value = value % 3600;
    final int minutes = (value / 60).truncate();
    final String hoursStr = (hours).toString().padLeft(2, '0');
    final String minutesStr = (minutes).toString().padLeft(2, '0');
    final String secondsStr = (value % 60).toString().padLeft(2, '0');
    return '$hoursStr:$minutesStr:$secondsStr';
  } else {
    return '';
  }
}

/// Date Format
///
/// Parameter [DateTime] date
/// Parameter [String] pattern
/// Return [String]
String dateFormat(DateTime date, String pattern) {
  return DateFormat(pattern).format(date);
}

int get uuid => DateTime.now().microsecondsSinceEpoch;

DateTime getDateTime() {
  return DateTime.now().toUtc().add(const Duration(hours: 9));
}

bool isSetGroup() {
  final result = databaseHelper.db.select('''
    SELECT 
      EXISTS(SELECT 1 FROM setting WHERE `group_index` = 1) AS hasGroup1,
      EXISTS(SELECT 1 FROM setting WHERE `group_index` = 2) AS hasGroup2;
  ''');

  bool hasGroup1 = result.first['hasGroup1'] == 1;
  bool hasGroup2 = result.first['hasGroup2'] == 1;

  return hasGroup1 && hasGroup2;
}

class DecimalTextInputFormatter extends TextInputFormatter {
  DecimalTextInputFormatter({required this.decimalRange});
  final int decimalRange;

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;

    if (text.contains('.')) {
      final parts = text.split('.');
      if (parts.length > 2) return oldValue;
      if (parts[1].length > decimalRange) return oldValue;
    }

    return newValue.copyWith(
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// The function calculates the average by group_index from the result_test data and the settings list.
Map<String, double> calculateGroupAverages(
    String resultTestJson,
    List<Map<String, dynamic>> settings,
    ) {
  final List<dynamic> resultTestList = jsonDecode(resultTestJson);

  List<double> group1Times = [];
  List<double> group2Times = [];
  List<double> group3Times = [];

  for (int i = 0; i < settings.length && i < resultTestList.length; i++) {
    final setting = settings[i];
    final int groupIndex = setting['group_index'] as int;

    final Map<String, dynamic> reaction = resultTestList[i] as Map<String, dynamic>;
    final num timeNum = reaction['time'] as num;
    final double timeMs = timeNum.toDouble();

    if (groupIndex == 1) {
      group1Times.add(timeMs);
    } else if (groupIndex == 2) {
      group2Times.add(timeMs);
    } else if (groupIndex == 3) {
      group3Times.add(timeMs);
    }
  }

  double avgMs(List<double> list) =>
      list.isEmpty ? 0.0 : list.reduce((a, b) => a + b) / list.length;

  final double group1AvgMs = avgMs(group1Times);
  final double group2AvgMs = avgMs(group2Times);
  final double group3AvgMs = avgMs(group3Times);

  final double group1AvgSec = double.parse((group1AvgMs / 1000).toStringAsFixed(2));
  final double group2AvgSec = double.parse((group2AvgMs / 1000).toStringAsFixed(2));
  final double group3AvgSec = double.parse((group3AvgMs / 1000).toStringAsFixed(2));

  final double diff  = group1AvgSec - group2AvgSec;
  final double ratio = group2AvgSec != 0 ? group1AvgSec / group2AvgSec : 0.0;

  return {
    'group1Avg' : group1AvgSec,
    'group2Avg' : group2AvgSec,
    'group3Avg' : group3AvgSec,
    'difference': double.parse(diff.toStringAsFixed(2)),
    'ratio'     : double.parse(ratio.toStringAsFixed(2)),
  };
}