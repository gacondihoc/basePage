// Project: Sport Vision
import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/base/base_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/models/setting.dart';
import 'package:sport_vision/src/models/users.dart';
import 'package:sport_vision/src/services/database.dart';
import 'package:sport_vision/src/services/local/shared_prefs.dart';
import 'package:sport_vision/src/utils/constants.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/utils/utils.dart';
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/widgets/app_custom_board.dart';

class SignInState {
  SignInState({
    required this.isLogin,
    required this.isSave,
    required this.isStart,
    required this.isAccept,
    required this.isUserIdEmpty,
    required this.isDateEmpty,
    required this.isUserIdFormat,
    required this.isDateFormat,
    required this.isLogout,
    required this.isCfLogout,
    required this.typeEyes,
  });

  bool isLogin;
  bool isSave;
  bool isStart;
  bool isAccept;
  bool isUserIdEmpty;
  bool isDateEmpty;
  bool isUserIdFormat;
  bool isDateFormat;
  bool isLogout;
  bool isCfLogout;
  int typeEyes;

  SignInState copyWith({
    bool? isLogin,
    bool? isSave,
    bool? isStart,
    bool? isAccept,
    bool? isUserIdEmpty,
    bool? isDateEmpty,
    bool? isUserIdFormat,
    bool? isDateFormat,
    bool? isLogout,
    bool? isCfLogout,
    int? typeEyes,
  }) {
    return SignInState(
      isLogin: isLogin ?? this.isLogin,
      isSave: isSave ?? this.isSave,
      isStart: isStart ?? this.isStart,
      isAccept: isAccept ?? this.isAccept,
      isUserIdEmpty: isUserIdEmpty ?? this.isUserIdEmpty,
      isDateEmpty: isDateEmpty ?? this.isDateEmpty,
      isUserIdFormat: isUserIdFormat ?? this.isUserIdFormat,
      isDateFormat: isDateFormat ?? this.isDateFormat,
      isLogout: isLogout ?? this.isLogout,
      isCfLogout: isCfLogout ?? this.isCfLogout,
      typeEyes: typeEyes ?? this.typeEyes,
    );
  }
}

class SignInNotifier extends BaseProvider<SignInState> {
  SignInNotifier(Ref ref)
      : super(
          SignInState(
            isLogin: true,
            isSave: true,
            isStart: false,
            isAccept: false,
            isUserIdEmpty: false,
            isDateEmpty: false,
            isUserIdFormat: false,
            isDateFormat: false,
            isLogout: false,
            isCfLogout: false,
            typeEyes: 0,
          ),
          ref,
        );

  static final provider = StateNotifierProvider<SignInNotifier, SignInState>(
    (ref) => SignInNotifier(ref),
  );

  final databaseHelper = locator<DatabaseHelper>();

  late TextEditingController _userId;
  TextEditingController get userId => _userId;

  late TextEditingController _userIdOld;
  TextEditingController get userIdOld => _userIdOld;

  late TextEditingController _dateController ;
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

  void init() {
    _userId = TextEditingController();
    _userIdOld = TextEditingController();
    _dateController = TextEditingController();
    _rightSpherePower = TextEditingController();
    _rightCylinderPower = TextEditingController();
    _rightShaft = TextEditingController(text: '0');
    _rightContactLensPower = TextEditingController();
    _leftSpherePower = TextEditingController();
    _leftCylinderPower = TextEditingController();
    _leftShaft = TextEditingController(text: '0');
    _leftContactLensPower = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      SharedPrefs.setIsNotExportCsv(false);
    });
  }

  Future<void> initUser(String userId) async {
    _userIdOld.text = userId;
    final userWithId = await getUserById(userId);
    if (userWithId != null) {
      _userId.text = userWithId.userId.toString();
      _dateController.text = userWithId.birthdate.toString();
      getInputDataZero(userWithId.rightSphereDegree, _rightSpherePower);
      getInputDataZero(userWithId.rightCylinderPower, _rightCylinderPower);
      getInputDataInt(userWithId.rightShaft, _rightShaft);
      getInputDataZero(userWithId.rightContactLensPower, _rightContactLensPower);
      getInputDataZero(userWithId.leftSphereDegree, _leftSpherePower);
      getInputDataZero(userWithId.leftCylinderPower, _leftCylinderPower);
      getInputDataInt(userWithId.leftShaft, _leftShaft);
      getInputDataZero(userWithId.leftContactLensPower, _leftContactLensPower);
    }
    state = state.copyWith(
      isSave: true
    );
  }

  void checkTestEyes(BuildContext context) {
    final result = databaseHelper.db.select('SELECT * FROM eye_test_result');
    if(result.isEmpty) {
      showErrorUserDialog(context, "過去結果は存在しません。");
    } else {
      handleInitInput(context);
    }
  }

  Future<void> getInputData(double value, TextEditingController input) async {
    if(value.toInt() == 0 || value.toInt() == 180) {
      input.text = value.toInt().toString();
    } else {
      input.text = value.toStringAsFixed(2);
    }
  }

  Future<void> getInputDataInt(int value, TextEditingController input) async {
    input.text = value.toInt().toString();
  }

  Future<void> getInputDataZero(double value, TextEditingController input) async {
    if(value.toInt() == 0) {
      input.text = value.toDouble().toStringAsFixed(2);
    } else {
      input.text = value.toStringAsFixed(2);
    }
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
      _dateController.text = "${picked.year}/${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}";
      state = state.copyWith(
          isDateFormat: false,
          isDateEmpty: false
      );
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

  editUser(BuildContext context) async {
    if(_userId.text.isEmpty){
      showErrorUserDialog(context, "IDと生年月日を入力してください。");
      return;
    }

    if(_dateController.text.isEmpty) {
      showErrorUserDialog(context, "IDと生年月日を入力してください。");
      return;
    }

    if((_userId.text.isNotEmpty ? !isUserIdValid() : false)) {
      showErrorUserDialog(context, "ID または生年月日の形式が正しくありません。");
      return;
    }

    if((_dateController.text.isNotEmpty ? !isDateValid(_dateController.text) : false)) {
      showErrorUserDialog(context, "ID または生年月日の形式が正しくありません。");
      return;
    }

    final result = databaseHelper.db.select(
      'SELECT * FROM users WHERE user_id = ?',
      [_userId.text],
    );

    if(result.isNotEmpty && _userId.text != _userIdOld.text){
      showErrorUserDialog(context,
        'IDはすでに存在します。');
    } else{
      final user = Users(
        userId: _userIdOld.text,
        userIdNew: _userId.text,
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

      user.updateUser(databaseHelper.db);
      _userIdOld.text = _userId.text;

      final userWithId = await getUserById(_userId.text);

      if (userWithId != null) {
        _userId.text = userWithId.userId.toString();
        _dateController.text = userWithId.birthdate.toString();
        getInputDataZero(userWithId.rightSphereDegree, _rightSpherePower);
        getInputDataZero(userWithId.rightCylinderPower, _rightCylinderPower);
        getInputDataInt(userWithId.rightShaft, _rightShaft);
        getInputDataZero(userWithId.rightContactLensPower, _rightContactLensPower);
        getInputDataZero(userWithId.leftSphereDegree, _leftSpherePower);
        getInputDataZero(userWithId.leftCylinderPower, _leftCylinderPower);
        getInputDataInt(userWithId.leftShaft, _leftShaft);
        getInputDataZero(userWithId.leftContactLensPower, _leftContactLensPower);
      }

      state = state.copyWith(
        isSave: true
      );
    }
  }

  void startTest(int type, BuildContext context) {
    if (type == 1) {
      final isCheck = isSetGroup();
      final result = databaseHelper.db.select('SELECT * FROM setting');
      if(result.isEmpty) {
        showErrorGroupDialog(context, '開始する前に、ターゲットを設定してください。');
      } else {
        if (!isCheck) {
          showErrorGroupDialog(
              context, '開始する前に、グループ1とグループ2を設定してください。');
        } else {
          state = state.copyWith(
            isLogin: true,
            isSave: true,
            isStart: false,
            isAccept: false,
            isLogout: false,
            isCfLogout: false,
          );
          SharedPrefs.saveUserId(_userId.text);
          context.go('${AppRoutePath.start}/${StartMode.loginStart.value}');
        }
      }
    } else {
      handleCfLogout();
    }
  }

  void saveEyaCondition(int eyeCondition) {
    SharedPrefs.setOnceAgain(true);
    SharedPrefs.setEyeCondition(eyeCondition);
  }

  void saveUserId () {
    SharedPrefs.setOnceAgain(false);
    SharedPrefs.saveUserId(_userId.text);
    SharedPrefs.setIsNotExportCsv(true);
  }

  void handleLogout(){
    state = state.copyWith(
      isLogout: true
    );
  }

  void handleCfLogout() {
    state = state.copyWith(
      isLogin: false,
      isLogout: true,
      isCfLogout: true
    );
  }

  void checkGroupIsSet(BuildContext context) {
    final result = databaseHelper.db.select('SELECT * FROM setting');
    final setting = result.map((row) => Setting.fromMap(row)).toList();

    bool hasGroup1 = setting.any((element) => element.group == 1);
    bool hasGroup2 = setting.any((element) => element.group == 2);
    if(result.isEmpty) {
      showErrorGroupDialog(context, '開始する前に、ターゲットを設定してください。');
    }else {
      if (!hasGroup1 || !hasGroup2) {
        showErrorGroupDialog(context, '開始する前に、グループ1とグループ2を設定してください。');
      } else {
        state = state.copyWith(
            isStart: true,
            isSave: false
        );
      }
    }
  }

  void showErrorGroupDialog(BuildContext context, String text) {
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

  void clearState() {
    state = state.copyWith(
      isLogin: true,
      isSave: true,
      isStart: false,
      isAccept: false,
      isLogout: false,
      isCfLogout: false,
    );
  }

  void restartStage() {
    state = state.copyWith(
      isLogin: true,
      isSave: true,
      isStart: true,
      isAccept: false,
      isUserIdEmpty: false,
      isDateEmpty: false,
      isUserIdFormat: false,
      isDateFormat: false,
      isLogout: false,
      isCfLogout: false,
      typeEyes: 0,
    );
  }

  void handleInitInput(BuildContext context){
    saveUserId();
    context.go(AppRoutePath.result);
    clearState();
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
