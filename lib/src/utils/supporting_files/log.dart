// Project: Sport Vision


import 'package:flutter/foundation.dart';

void debug(Object object) {
  if (kDebugMode) {
    print('===========================');
    print('💚 $object');
    print('===========================');
  }
}

void error(Object object) {
  if (kDebugMode) {
    print('===========================');
    print('❤️ $object');
    print('===========================');
  }
}

void warning(Object object) {
  if (kDebugMode) {
    print('===========================');
    print('💛️ $object');
    print('===========================');
  }
}
