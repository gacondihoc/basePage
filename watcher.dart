import 'dart:convert';
import 'dart:io';

void logDebug(Object object) {
  print('===========================');
  print('💚 $object');
  print('===========================');
}

String data = '';
void generatorKeys(
  String parentKey,
  String parentValue,
  Map<String, dynamic> obj,
) {
  for (final entry in obj.entries) {
    var newKey = '';
    var newValue = '';
    if (parentKey.isNotEmpty) {
      newKey = '${parentKey.toUpperCase()}_${entry.key.toUpperCase()}';
      newValue = '$parentValue.${entry.key}';
    } else {
      newKey = entry.key.toUpperCase();
      newValue = entry.key;
    }

    if (obj[entry.key] is Map) {
      generatorKeys(newKey, newValue, obj[entry.key]);
    } else {
      data += "  static const String $newKey = '$newValue'; \n";
    }
  }
}

Future<void> createLangFile() async {
  final input = await File('assets/i18n/ja.json').readAsString();
  try {
    final map = jsonDecode(input) as Map<String, dynamic>;
    data = '// ignore_for_file: constant_identifier_names \n class Lang { \n';
    generatorKeys('', '', map);
    data += '}\n';
    File('lib/src/utils/supporting_files/lang.dart').writeAsString(data);
    logDebug('Generator Lang success: ${DateTime.now()}');
  } on Exception catch (e) {
    logDebug(e);
  }
}

void watchLang() {
  final file = File('assets/i18n/ja.json');
  file.watch().listen((event) async {
    createLangFile();
  });
}

Future<void> main(List<String> arguments) async {
  // Watch Lang
  createLangFile();
  watchLang();

  // Watch File was changed
  Process.run('flutter', ['pub', 'get'],
      workingDirectory: '.', runInShell: true);
}
