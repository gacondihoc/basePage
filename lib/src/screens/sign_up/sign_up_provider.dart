// Project: Sport Vision

import 'package:audioplayers/audioplayers.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/base/base_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/models/users.dart';
import 'package:sport_vision/src/services/database.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/widgets/app_custom_board.dart';

import '../../services/local/shared_prefs.dart';

class SignUpState {
  SignUpState({
    required this.isUserIdEmpty,
    required this.isDateEmpty,
    required this.isUserIdFormat,
    required this.isDateFormat,
  });

  bool isUserIdEmpty;
  bool isDateEmpty;
  bool isUserIdFormat;
  bool isDateFormat;

  SignUpState copyWith({
    bool? isUserIdEmpty,
    bool? isDateEmpty,
    bool? isUserIdFormat,
    bool? isDateFormat,
  }) {
    return SignUpState(
      isUserIdEmpty: isUserIdEmpty ?? this.isUserIdEmpty,
      isDateEmpty: isDateEmpty ?? this.isDateEmpty,
      isUserIdFormat: isUserIdFormat ?? this.isUserIdFormat,
      isDateFormat: isDateFormat ?? this.isDateFormat,
    );
  }
}

class SignUpNotifier extends BaseProvider<SignUpState> {
  SignUpNotifier(Ref ref)
      : super(
          SignUpState(
            isUserIdEmpty: false,
            isDateEmpty: false,
            isUserIdFormat: false,
            isDateFormat: false,
          ),
          ref,
        );

  static final provider = StateNotifierProvider<SignUpNotifier, SignUpState>(
    (ref) => SignUpNotifier(ref),
  );

  final databaseHelper = locator<DatabaseHelper>();

  late TextEditingController _userId;
  TextEditingController get userId => _userId;

  late TextEditingController _dateController;
  TextEditingController get dateController => _dateController;

  late TextEditingController _rightSpherePower;
  TextEditingController get rightSpherePower => _rightSpherePower;

  late TextEditingController _rightCylinderPower;
  TextEditingController get rightCylinderPower => _rightCylinderPower;

  late TextEditingController _rightShaft;
  TextEditingController get rightShaft => _rightShaft;

  late TextEditingController _rightContactLensPower;
  TextEditingController get rightContactLensPower => _rightContactLensPower;

  late TextEditingController _leftSpherePower;
  TextEditingController get leftSpherePower => _leftSpherePower;

  late TextEditingController _leftCylinderPower;
  TextEditingController get leftCylinderPower => _leftCylinderPower;

  late TextEditingController _leftShaft;
  TextEditingController get leftShaft => _leftShaft;

  late TextEditingController _leftContactLensPower;
  TextEditingController get leftContactLensPower => _leftContactLensPower;

  final AudioPlayer _audioPlayer = AudioPlayer();

  void init() {
    _userId = TextEditingController();
    _dateController = TextEditingController();
    _rightSpherePower = TextEditingController(text: '0.00');
    _rightCylinderPower = TextEditingController(text: '0.00');
    _rightShaft = TextEditingController(text: '0');
    _rightContactLensPower = TextEditingController(text: '0.00');
    _leftSpherePower = TextEditingController(text: '0.00');
    _leftCylinderPower = TextEditingController(text: '0.00');
    _leftShaft = TextEditingController(text: '0');
    _leftContactLensPower = TextEditingController(text: '0.00');
    WidgetsBinding.instance.addPostFrameCallback((_) async {});
  }

  @override
  void dispose() {
    _userId.dispose();
    _dateController.dispose();
    _rightSpherePower.dispose();
    _rightCylinderPower.dispose();
    _rightShaft.dispose();
    _rightContactLensPower.dispose();
    _leftSpherePower.dispose();
    _leftCylinderPower.dispose();
    _leftShaft.dispose();
    _leftContactLensPower.dispose();
    super.dispose();
  }

  double parseDouble(String? input) {
    if (input == null || input.isEmpty) return 0;
    return double.tryParse(input) ?? 0;
  }

  bool isUserIdValid() {
    return _userId.text.length <= 11;
  }

  void selectDate(BuildContext context) async {
    DateTime getInitialDate() {
      if (_dateController.text.isNotEmpty) {
        final RegExp regex = RegExp(r'^\d{4}/\d{2}/\d{2}$');
        if (regex.hasMatch(_dateController.text)) {
          final List<String> parts = _dateController.text.split('/');
          if (parts.length == 3) {
            final int? year = int.tryParse(parts[0]);
            final int? month = int.tryParse(parts[1]);
            final int? day = int.tryParse(parts[2]);

            if (year != null && month != null && day != null) {
              return DateTime(year, month, day);
            }
          }
        }
      }
      return DateTime.now();
    }

    DateTime initialDate = getInitialDate();

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      _dateController.text =
          "${picked.year}/${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}";
      state = state.copyWith(isDateFormat: false, isDateEmpty: false);
    }
  }

  bool isDateValid(String? input) {
    if (input == null || input.isEmpty) return false;

    final RegExp datePattern = RegExp(r'^\d{4}/\d{2}/\d{2}$');
    if (!datePattern.hasMatch(input)) return false;

    final String normalizedDate = input.replaceAll('/', '-');

    final DateTime? parsedDate = DateTime.tryParse(normalizedDate);
    if (parsedDate == null) return false;

    final List<String> parts = input.split('/');
    final int year = int.parse(parts[0]);
    final int month = int.parse(parts[1]);
    final int day = int.parse(parts[2]);

    return parsedDate.year == year &&
        parsedDate.month == month &&
        parsedDate.day == day;
  }

  createUser(BuildContext context) {
    if (_userId.text.isEmpty) {
      showErrorUserDialog(context, "IDと生年月日を入力してください。");
      return;
    }

    if (_dateController.text.isEmpty) {
      showErrorUserDialog(context, "IDと生年月日を入力してください。");
      return;
    }

    if ((_userId.text.isNotEmpty ? !isUserIdValid() : false)) {
      showErrorUserDialog(context, "ID または生年月日の形式が正しくありません。");
      return;
    }

    if ((_dateController.text.isNotEmpty
        ? !isDateValid(_dateController.text)
        : false)) {
      showErrorUserDialog(context, "ID または生年月日の形式が正しくありません。");
      return;
    }

    final result = databaseHelper.db.select(
      'SELECT * FROM users WHERE user_id = ?',
      [_userId.text],
    );

    if (result.isNotEmpty) {
      showErrorUserDialog(context, 'IDはすでに存在します。');
    } else {
      final user = Users(
        userId: _userId.text,
        birthdate: _dateController.text,
        rightSphereDegree: parseDouble(_rightSpherePower.text),
        rightCylinderPower: parseDouble(_rightCylinderPower.text),
        rightShaft: int.tryParse(_rightShaft.text) ?? 0,
        rightContactLensPower: parseDouble(_rightContactLensPower.text),
        leftSphereDegree: parseDouble(_leftSpherePower.text),
        leftCylinderPower: parseDouble(_leftCylinderPower.text),
        leftShaft: int.tryParse(_leftShaft.text) ?? 0,
        leftContactLensPower: parseDouble(_leftContactLensPower.text),
      );
      user.insertUser(databaseHelper.db);
      SharedPrefs.saveUserId(user.userId);
      context.go(AppRoutePath.signIn, extra: _userId.text);
    }
  }

  Future<Users?> getUserById(String userId) async {
    try {
      final List<Map<String, Object?>> maps = databaseHelper.db.select(
        'SELECT * FROM users WHERE user_id = ?',
        [userId],
      );
      if (maps.isEmpty) {
        throw Exception('IDが存在しません。');
      }
      return maps.map((row) => Users.fromMap(row)).first;
    } catch (e) {
      return null;
    }
  }

  void showErrorUserDialog(BuildContext context, String text) {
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
          text,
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

  void showWarningBackHomeDialog(BuildContext context, String text) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.all(40),
        title: Image.asset(
          'assets/icons/warning.png',
          width: getHeightSize(80),
          height: getHeightSize(80),
        ),
        content: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            color: AppColors.CL_000000,
          ),
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              AppButton(
                text: 'はい',
                width: getWidthSize(150),
                borderRadius: 25,
                height: getHeightSize(50),
                backgroundColor: AppColors.CL_Color_3,
                textColor: AppColors.CL_000000,
                onPressed: () {
                  context.go(AppRoutePath.home);
                  Navigator.of(context).pop();
                },
              ),
              AppButton(
                text: 'いいえ',
                width: getWidthSize(150),
                borderRadius: 25,
                height: getHeightSize(50),
                backgroundColor: AppColors.CL_Color_10,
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

  void checkBackHome(BuildContext context) {
    if (_userId.text.isNotEmpty ||
        _dateController.text.isNotEmpty ||
        _leftSpherePower.text != '0.00' ||
        _leftCylinderPower.text != '0.00' ||
        _leftShaft.text != '0' ||
        _leftContactLensPower.text != '0.00' ||
        _rightSpherePower.text != '0.00' ||
        _rightCylinderPower.text != '0.00' ||
        _rightShaft.text != '0' ||
        _rightContactLensPower.text != '0.00') {
      showWarningBackHomeDialog(context, '変更がまだ保存されていません。続けますか？');
    } else {
      context.go(AppRoutePath.home);
    }
  }

  void showCustomBoard(BuildContext context, int type, TextEditingController key) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: IntrinsicWidth(
            child: IntrinsicHeight(
              child: CustomBoard(
                onOkPressed: (value) {
                  if (value.isNotEmpty && value.endsWith('.')) {
                    value = value.substring(0, value.length - 1);
                  }

                  if (value.isEmpty && (type == 3 || type == 4)) {
                    value = '0';
                  }
                  key.text = value;
                  Navigator.pop(ctx);
                },
                type: type,
              ),
            ),
          ),
        );
      },
    );
  }
}
