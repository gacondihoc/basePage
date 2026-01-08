// Project: Sport Vision


import 'package:easy_localization/easy_localization.dart';

String i18n(String key, {List<Object>? args, Map<String, Object>? named}) {
  return I18n.i18n(key, args: args, named: named);
}

class I18n {
  I18n._();

  static String i18n(
      String key, {
        List<Object>? args,
        Map<String, Object>? named,
      }) {
    return tr(
      key,
      args: args?.map((o) => o.toString()).toList(),
      namedArgs: named?.map((key, value) => MapEntry(key, value.toString())),
    );
  }

  static bool get isJapanese => i18n('code') == 'ja';
}
