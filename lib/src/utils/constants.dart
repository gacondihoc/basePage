// Project: Sport Vision


const String kSpecialLanguage = '中あ한กអອအ𓂀اللغة';

class Constants {
  //icon
  static const pathIC = 'assets/icons';
  static const icLogo = '$pathIC/icon_logo.png';

  static const dateFormat_YYYYMMDDHHMMSS = 'yyyyMMddHHmmss';

  static const kLoginInfo = 'loginInfo';
}

// Define start enum
enum StartMode {
  test('test'),
  login('login'),
  notLogin('not_login'),
  loginStart('loginStart');

  const StartMode(this.value);

  final String value;
}