// Project: Sport Vision

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/base/base_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/models/setting.dart';
import 'package:sport_vision/src/services/database.dart';
import 'package:sport_vision/src/services/local/shared_prefs.dart';
import 'package:sport_vision/src/utils/constants.dart';
import 'package:sport_vision/src/utils/dialog.dart';
import 'package:sport_vision/src/widgets/app_key_board.dart';

class StartNotifier extends BaseProvider<StartState> {
  StartNotifier(Ref ref)
      : super(
          StartState(
            listTarget: [],
            currentIndex: 0,
            resultData: [],
            settingSquare: true,
            settingContrast: 100,
            toggle: false,
            score: 0,
            rankAll: 0,
            rankToday: 0,
            eyeCondition: 0,
            userId: '',
            mode: StartMode.test,
            userName: ''
          ),
          ref,
        );

  static final provider = StateNotifierProvider<StartNotifier, StartState>(
    (ref) => StartNotifier(ref),
  );

  final databaseHelper = locator<DatabaseHelper>();
  int _elapsedTime = 0;
  Timer? timer;
  int _touchCount = 0;

  void init(StartMode mode) {
    clear();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      getDataStart(mode);
    });
  }

  void clear() {
    state
      ..currentIndex = 0
      ..resultData = []
      ..listTarget = []
      ..settingSquare = true
      ..settingContrast = 100
      ..toggle = false
      ..score = 0
      ..rankAll = 0
      ..rankToday = 0;
  }

  void getDataStart(StartMode mode) async {
    final result = databaseHelper.db.select('SELECT * FROM setting');
    final setting = result.map((row) => Setting.fromMap(row)).toList();
    final userId = await SharedPrefs.getUserId();
    final eyeCondition = await SharedPrefs.getEyeCondition();
    final settingOther = databaseHelper.db.select('SELECT * FROM setting_other');

    if (mode == StartMode.notLogin || mode == StartMode.login || mode == StartMode.loginStart) {
      state = state.copyWith(listTarget: setting);
    }

    if (mode == StartMode.test) {
      final random = Random();
      final newRandomSettings = List.generate(10, (index) {
        return Setting(
          settingId: index,
          group: 0,
          scoreIndex: 5,
          position: random.nextInt(1225),
          contrast: setting[0].contrast,
          createdAt: DateTime.now(),
        );
      });
      state = state.copyWith(listTarget: newRandomSettings);
    }

    if (mode == StartMode.notLogin || mode == StartMode.login || mode == StartMode.loginStart) {
      final random = Random();
      final updatedSettings = setting.map((item) {
        if (item.group == 0) {
          return item.copyWith(position: random.nextInt(1225));
        }
        return item;
      }).toList();
      state = state.copyWith(listTarget: updatedSettings);
    }

    state = state.copyWith(
      settingSquare: settingOther.isEmpty || settingOther[0]['shape'] == 0,
      settingContrast: settingOther[0]['contrast'],
      userId: userId,
      eyeCondition: eyeCondition,
      mode: mode,
    );
  }

  void startTimer() {
    timer?.cancel();
    _elapsedTime = 0;
    timer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
      _elapsedTime += 10;
    });
  }

  void touchCount() {
    _touchCount = _touchCount + 1;
  }

  void handleClose(BuildContext context) async {
    final userId = await SharedPrefs.getUserId();
    if(userId != '') {
      GoRouter.of(context).go(AppRoutePath.signIn, extra: userId);
    } else {
      context.go(AppRoutePath.home);
    }
  }

  void handleClickTarget(BuildContext context) {
    timer?.cancel();
    _touchCount = _touchCount + 1;
    List<Map<String, dynamic>> updatedResultData = List.from(state.resultData ?? []);
    if (state.listTarget.length - 1 == state.currentIndex) {
      _elapsedTime = _elapsedTime - 300;
    }
    updatedResultData.add({
      'time': _elapsedTime,
      'totalClick': _touchCount,
    });
    int? currentIndex = state.currentIndex;
    int nextIndex = (currentIndex ?? 0) + 1;
    state = state.copyWith(
      currentIndex: nextIndex <= state.listTarget.length ? nextIndex : currentIndex,
      resultData: updatedResultData,
    );
    _touchCount = 0;
    if (state.currentIndex! < state.listTarget.length) {
      startTimer();
    }
    if (state.listTarget.length == state.currentIndex) {
      handleDataPopup();
    }
    if (state.listTarget.length <= state.currentIndex) {
      switch (state.mode) {
        case StartMode.login:
          handleRedirectResult(context, 1);
          break;
        case StartMode.notLogin:
          if (state.rankToday! > 5) {
            context.go(AppRoutePath.resultNotLogin);
            saveResultGuest(context, 'No name', false);
          } else {
            _showResultPopup(context);
          }
          break;
        case StartMode.test:
          context.go(AppRoutePath.confirmReTest);
          break;
        case StartMode.loginStart:
          handleRedirectResult(context, 2);
          break;
        default:
          break;
      }
    }
  }

  void saveResultGuest(BuildContext context, String nameCtr, bool notRegister) {
    state = state.copyWith(userName: nameCtr);
    try {
      String name;
      name = state.userName!.isEmpty || notRegister ? 'No name' : state.userName!;
      databaseHelper.db.execute(
        '''
      INSERT INTO eye_test_result_for_guest (name, score, resultTest)
      VALUES (?, ?, ?)
      ''',
        [name, state.score, jsonEncode(state.resultData)],
      );

      if (context.mounted && Navigator.canPop(context)) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
      if (context.mounted) {
        if (notRegister == true && state.rankToday! > 5) {
          context.go(AppRoutePath.home);
        } else {
          context.go(AppRoutePath.resultNotLogin);
        }
      }
    } catch (e) {
      showErrorGroupDialog(context, e.toString());
    }
  }

  double getTotalScore(List<dynamic> testResult) {
    if (testResult.isEmpty) {
      return 0;
    }
    int totalTime = testResult.fold(0, (sum, item) => sum + (item['time'] as int));
    return totalTime.toDouble();
  }

  void updateToggle(bool value) {
    state = state.copyWith(
      toggle: value,
    );
  }

  void handleDataPopup() async {
    final scoreMs = getTotalScore(state.resultData);
    double scoreInSeconds = double.parse((scoreMs / 1000).toStringAsFixed(2));

    const query = '''
      SELECT
        (SELECT COUNT(*) FROM eye_test_result_for_guest WHERE CAST(score AS DOUBLE) < ?)
        + (SELECT COUNT(*) FROM eye_test_result_for_guest WHERE CAST(score AS DOUBLE) = ?)
        + 1 AS rankAll,
        (SELECT COUNT(*) FROM eye_test_result_for_guest WHERE DATE(created_at) = CURRENT_DATE AND CAST(score AS DOUBLE) < ?)
        + (SELECT COUNT(*) FROM eye_test_result_for_guest WHERE DATE(created_at) = CURRENT_DATE AND CAST(score AS DOUBLE) = ?)
        + 1 AS rankToday
    ''';

    final result = databaseHelper.db.select(query, [
      scoreInSeconds, scoreInSeconds, scoreInSeconds, scoreInSeconds
    ]);

    int rankAll = result.first['rankAll'];
    int rankToday = result.first['rankToday'];

    state = state.copyWith(
      score: scoreInSeconds,
      rankToday: rankToday,
      rankAll: rankAll,
    );
  }

  void handleRedirectResult(BuildContext context, int type) {
    try {
      databaseHelper.db.execute(
        '''
      INSERT INTO eye_test_result (
        user_id, 
        score,
        result_test,
        eyeCondition
      ) 
      VALUES (?, ?, ?, ?)
      ''',
        [state.userId, state.score, jsonEncode(state.resultData), state.eyeCondition],
      );
      if(type == 2) {
        context.go(AppRoutePath.result);
      }

    } catch (e) {
      showErrorGroupDialog(context, e.toString());
    }
  }

  void _showResultPopup(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.white.withOpacity(1),
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.all(40),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 1,
            height: MediaQuery.of(context).size.height * 0.5,
            child: CustomVirtualKeyboard(
              saveResultGuest: (context, nameCtr, notRegister) => saveResultGuest(context, nameCtr, notRegister),
              score: state.score?.toString() ?? "0",
              rankToday: state.rankToday ?? 0,
              rankAll: state.rankAll?.toString() ?? "0",
            ),
          ),
        );
      },
    );
  }
}

class StartState {
  StartState({
    required this.listTarget,
    required this.currentIndex,
    required this.resultData,
    required this.settingSquare,
    required this.settingContrast,
    required this.toggle,
    required this.score,
    required this.rankToday,
    required this.rankAll,
    required this.userId,
    required this.eyeCondition,
    required this.mode,
    required this.userName
  });

  dynamic listTarget;
  int? currentIndex;
  dynamic resultData;
  bool settingSquare;
  int settingContrast;
  bool toggle = false;
  double? score;
  int? rankToday;
  int? rankAll;
  String? userId;
  int? eyeCondition;
  StartMode mode;
  String? userName;

  StartState copyWith({
    dynamic listTarget,
    int? currentIndex,
    dynamic resultData,
    bool? settingSquare,
    int? settingContrast,
    bool? toggle,
    double? score,
    int? rankToday,
    int? rankAll,
    String? userId,
    int? eyeCondition,
    StartMode? mode,
    String? userName
  }) {
    return StartState(
      listTarget: listTarget ?? this.listTarget,
      currentIndex: currentIndex ?? this.currentIndex,
      resultData: resultData ?? this.resultData,
      settingSquare: settingSquare ?? this.settingSquare,
      settingContrast: settingContrast ?? this.settingContrast,
      toggle: toggle ?? this.toggle,
      score: score ?? this.score,
      rankToday: rankToday ?? this.rankToday,
      rankAll: rankAll ?? this.rankAll,
      userId: userId ?? this.userId,
      eyeCondition: eyeCondition ?? this.eyeCondition,
      mode: mode ?? this.mode,
      userName: userName ?? this.userName
    );
  }
}
