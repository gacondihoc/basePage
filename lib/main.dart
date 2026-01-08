import 'package:flutter/widgets.dart';
import 'package:sport_vision/src/app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await App.run();
}
