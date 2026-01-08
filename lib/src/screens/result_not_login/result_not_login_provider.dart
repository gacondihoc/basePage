// Project: Sport Vision

import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/base/base_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/services/database.dart';
import 'package:sport_vision/src/services/local/shared_prefs.dart';
import 'package:sport_vision/src/utils/constants.dart';
import 'package:sport_vision/src/utils/utils.dart';

class ResultNotLoginNotifier extends BaseProvider<ResultNotLoginState> {
  ResultNotLoginNotifier(Ref ref)
      : super(
          ResultNotLoginState(
            totalScoreGuest: 0,
            totalAvgScore: 0,
            topRank: [],
            totalTodayTest: 0,
            settingTime: 0,
            resultTest: [],
            patternSelection: 1,
          ),
          ref,
        );

  static final provider = StateNotifierProvider<ResultNotLoginNotifier, ResultNotLoginState>(
    (ref) => ResultNotLoginNotifier(ref),
  );

  final databaseHelper = locator<DatabaseHelper>();

  void init() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      getData();
    });
  }

  void getData() {
    final testResult = databaseHelper.db.select('SELECT * FROM eye_test_result_for_guest');
    getTotalScoreForGuest(testResult);
    getTotalAvg();
    topRank();
    countTotalPersonTestToday(testResult);
    getSetting(testResult);
    getAvgGroup(testResult);
  }

  /// Get score
  void getTotalScoreForGuest(List<dynamic> testResult) {
    if (testResult.isEmpty) {
      return;
    }
    double score = double.tryParse(testResult.last['score']) ?? 0.0;
    state = state.copyWith(
      totalScoreGuest: score
    );
  }

  /// Get the average value of the score over the entire test
  void getTotalAvg() {
    final result = databaseHelper.db.select('''
      SELECT AVG(score) as totalAvgScore FROM eye_test_result_for_guest;
    ''');
    final totalAvgScore = result.isNotEmpty ? (result.first['totalAvgScore'] ?? 0) : 0;
    state = state.copyWith(
        totalAvgScore: totalAvgScore
    );
  }

  /// Get top rank
  void topRank() async {
    const query = '''
      SELECT id, name, score, created_at, rank FROM (
        SELECT 
          id, 
          name, 
          score, 
          created_at,
          RANK() OVER (ORDER BY CAST(score AS DOUBLE)  ASC) AS rank
        FROM eye_test_result_for_guest
        WHERE DATE(created_at) = CURRENT_DATE 
      )
      WHERE rank <= 5
      ORDER BY rank ASC;
    ''';

    final result = databaseHelper.db.select(query);
    state = state.copyWith(topRank: result);
  }

  /// Count the number of tests per day
  void countTotalPersonTestToday(List<dynamic> testResult) {
    final todayResult = databaseHelper.db.select('''
      SELECT COUNT(*) as totalTodayTest 
      FROM eye_test_result_for_guest 
      WHERE DATE(created_at) = CURRENT_DATE
    ''');
    final totalTodayTest = todayResult.isNotEmpty ? (todayResult.first['totalTodayTest'] ?? 0) : 0;

    state = state.copyWith(
      totalTodayTest: totalTodayTest,
    );
  }

  /// Get setting
  void getSetting(List<dynamic> testResult) {
    final settingOther = databaseHelper.db.select('SELECT * FROM setting_other');
    double settingTime = 0.0;
    if (settingOther.isNotEmpty && settingOther.first.containsKey("time")) {
      settingTime = double.parse((settingOther.first["time"]).toStringAsFixed(2));
    }
    state = state.copyWith(
      settingTime: settingTime,
      patternSelection: settingOther.first['patternSelection']
    );
  }


  /// Get avg group 1, group 2, difference, ratio
  void getAvgGroup(List<dynamic> result) {
    if (result.isEmpty) {
      return;
    }
    final settingData = databaseHelper.db.select('SELECT * FROM setting');
    if (result.isNotEmpty) {
      final modifiableRow = Map<String, dynamic>.from(result.last);
      try {
        Map<String, dynamic> averages = calculateGroupAverages(modifiableRow['resultTest'], settingData);
        modifiableRow['group1Avg'] = averages['group1Avg'];
        modifiableRow['group2Avg'] = averages['group2Avg'];
        modifiableRow['difference'] = averages['difference'];
        modifiableRow['ratio'] = averages['ratio'];
      } catch (e) {
        modifiableRow['group1Avg'] = 0;
        modifiableRow['group2Avg'] = 0;
        modifiableRow['difference'] = 0;
        modifiableRow['ratio'] = 0;
      }

      state = state.copyWith(
        resultTest: [modifiableRow],
      );
    }

  }

  /// Click button try again
  void onceAgain(BuildContext context) {
    context.go('${AppRoutePath.start}/${StartMode.notLogin.value}');
  }
}

class ResultNotLoginState {
  ResultNotLoginState({
    required this.totalScoreGuest,
    required this.totalAvgScore,
    required this.topRank,
    required this.totalTodayTest,
    required this.settingTime,
    required this.resultTest,
    required this.patternSelection,
  });

  double totalScoreGuest;
  double totalAvgScore;
  dynamic topRank;
  int totalTodayTest;
  double? settingTime;
  dynamic resultTest;
  int? patternSelection;

  ResultNotLoginState copyWith({
    double? totalScoreGuest,
    double? totalAvgScore,
    dynamic topRank,
    int? totalTodayTest,
    double? settingTime,
    dynamic resultTest,
    int? patternSelection,
  }) {
    return ResultNotLoginState(
      totalScoreGuest: totalScoreGuest ?? this.totalScoreGuest,
      totalAvgScore: totalAvgScore ?? this.totalAvgScore,
      topRank: topRank ?? this.topRank,
      totalTodayTest: totalTodayTest ?? this.totalTodayTest,
      settingTime: settingTime ?? this.settingTime,
      resultTest: resultTest ?? this.resultTest,
      patternSelection: patternSelection ?? this.patternSelection,
    );
  }
}
