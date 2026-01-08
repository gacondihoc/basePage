// Project: Sport Vision

import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/base/base_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/services/database.dart';
import 'package:sport_vision/src/services/local/shared_prefs.dart';
import 'package:sport_vision/src/utils/utils.dart';
import 'package:path/path.dart' as p;

class ResultStatisticsNotifier extends BaseProvider<ResultStatisticsState> {
  ResultStatisticsNotifier(Ref ref)
      : super(
          ResultStatisticsState(
            totalScoreGuest: 0,
            totalAvgScore: 0,
            topRank: [],
            totalTodayTest: 0,
            settingTime: 0,
            avgGroup1: 0,
            avgGroup2: 0,
            score: 0,
            resultTestBest: [],
            resultTestAll: [],
            avgValueByAge: [],
            isLogout: false,
            isCfLogout: false,
            patternSelection: 1,
            spots: false,
            checkTime: false
          ),
          ref,
        );

  static final provider = StateNotifierProvider<ResultStatisticsNotifier, ResultStatisticsState>(
    (ref) => ResultStatisticsNotifier(ref),
  );

  final databaseHelper = locator<DatabaseHelper>();

  void init() {
    clear();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      getDataTest();
    });
  }

  void clear() {
    state
      ..totalScoreGuest = 0
      ..totalAvgScore = 0
      ..topRank = []
      ..totalTodayTest = 0
      ..settingTime = 0
      ..avgGroup1 = 0
      ..avgGroup2 = 0
      ..score = 0
      ..resultTestBest = []
      ..resultTestAll = []
      ..avgValueByAge = []
      ..isLogout = false
      ..isCfLogout = false;
  }

  void getDataTest() async {
    final userId = await SharedPrefs.getUserId();
    final again = await SharedPrefs.getOnceAgain();
    final testResultAll = databaseHelper.db.select(
      'SELECT * FROM eye_test_result'
    );
    final testResult = databaseHelper.db.select(
      '''
      SELECT * FROM eye_test_result 
      WHERE user_id = ? AND DATE(created_at) <= CURRENT_DATE
      ORDER BY created_at DESC 
      LIMIT 1
      ''',
      [userId]
    );
    if(testResult.isNotEmpty) {
      DateTime now = DateTime.now();

      DateTime createdDateTime = DateFormat('yyyy-MM-dd HH:mm:ss').parse(testResult[0]['created_at']);

      String nowDateFormatted = DateFormat('yyyy/MM/dd').format(now);
      String createdDateFormatted = DateFormat('yyyy/MM/dd').format(createdDateTime);

      state = state.copyWith(
        score: testResult[0]['score'],
        spots: again,
        checkTime: nowDateFormatted.compareTo(createdDateFormatted) > 0
      );
    } else {
      state = state.copyWith(
        spots: again,
        checkTime: false
      );
    }

    getAvgGroup(testResultAll, 1);
    getAvgGroup(testResultAll, 2);
    getLowestScorePerDay();
    avgValueByAge();
    getSetting();
    final isExportCsv = await SharedPrefs.getIsNotExportCsv();
    if (isExportCsv != true) {
      exportCsv();
    }
  }

  void getAvgGroup(List<dynamic> testResult, int group) {
    final setting = databaseHelper.db.select('SELECT * FROM setting');

    List<int> groupIndices = [];
    for (int i = 0; i < setting.length; i++) {
      if (setting[i]['group_index'] == group) {
        groupIndices.add(i);
      }
    }

    double totalTime = 0.0;
    int count = 0;

    for (var test in testResult) {
      dynamic rawResultTest = test['result_test'];
      List<dynamic> resultTest;
      if (rawResultTest is String) {
        resultTest = jsonDecode(rawResultTest);
      } else if (rawResultTest is List) {
        resultTest = rawResultTest;
      } else {
        continue;
      }
      for (var index in groupIndices) {
        if (index < resultTest.length && resultTest[index].containsKey('time')) {
          var timeValue = resultTest[index]['time'];
          if (timeValue is num) {
            totalTime += timeValue;
            count++;
          }
        }
      }
    }

    double avgGroupMs = count > 0 ? totalTime / count : 0.0;
    double avgGroupSeconds = double.parse((avgGroupMs / 1000).toStringAsFixed(2));

    if (group == 1) {
      state = state.copyWith(avgGroup1: avgGroupSeconds);
    } else if (group == 2) {
      state = state.copyWith(avgGroup2: avgGroupSeconds);
    }
  }

  /// Get the best test results within the day
  void getLowestScorePerDay() async {
    final userId = await SharedPrefs.getUserId();
    final again = await SharedPrefs.getOnceAgain();
    var result = [];
    var resultAgain = [];
    if(again!){
      resultAgain = databaseHelper.db.select('''
      SELECT main.*, u.birthdate
        FROM eye_test_result AS main
        JOIN users u ON main.user_id = u.user_id
        AND main.id = (
             SELECT MAX(id)
             FROM eye_test_result 
          )
        WHERE main.user_id = ? AND DATE(main.created_at) = CURRENT_DATE
       ORDER BY main.created_at ASC
      ''', [userId]);

      result = databaseHelper.db.select('''
      SELECT main.*, u.birthdate
        FROM eye_test_result AS main
        JOIN users u ON main.user_id = u.user_id
        JOIN (
           SELECT 
             user_id, 
             DATE(created_at) AS date, 
             MIN(score) AS min_score
           FROM eye_test_result
           WHERE user_id = ?
           GROUP BY user_id, DATE(created_at)
        ) AS sub
          ON main.user_id = sub.user_id 
          AND DATE(main.created_at) = sub.date 
          AND main.score = sub.min_score
          AND main.id = (
             SELECT MIN(id)
             FROM eye_test_result 
             WHERE user_id = main.user_id 
               AND DATE(created_at) = sub.date 
               AND score = sub.min_score
          )
        WHERE main.user_id = ? AND DATE(main.created_at) <= CURRENT_DATE
        ORDER BY main.created_at ASC,sub.min_score ASC;
      ''', [userId, userId]);
    } else {
      result = databaseHelper.db.select('''
      SELECT main.*, u.birthdate
        FROM eye_test_result AS main
        JOIN users u ON main.user_id = u.user_id
        JOIN (
           SELECT 
             user_id, 
             DATE(created_at) AS date, 
             MIN(score) AS min_score
           FROM eye_test_result
           WHERE user_id = ?
           GROUP BY user_id, DATE(created_at)
        ) AS sub
          ON main.user_id = sub.user_id 
          AND DATE(main.created_at) = sub.date 
          AND main.score = sub.min_score
          AND main.id = (
             SELECT MIN(id)
             FROM eye_test_result 
             WHERE user_id = main.user_id 
               AND DATE(created_at) = sub.date 
               AND score = sub.min_score
          )
        WHERE main.user_id = ? AND DATE(main.created_at) <= CURRENT_DATE
        ORDER BY main.created_at ASC,sub.min_score ASC;
      ''', [userId, userId]);

       resultAgain = databaseHelper.db.select('''
          SELECT main.*, u.birthdate
        FROM eye_test_result AS main
        JOIN users u ON main.user_id = u.user_id
        JOIN (
           SELECT 
             user_id,
             MIN(score) AS min_score
           FROM eye_test_result
           WHERE user_id = ? AND DATE(created_at) <= CURRENT_DATE
           GROUP BY user_id
        ) AS sub
          ON main.user_id = sub.user_id
          AND main.score = sub.min_score
          WHERE main.user_id = ? AND DATE(main.created_at) <= CURRENT_DATE
      ''', [userId, userId]);
    }


    final settingData = databaseHelper.db.select('SELECT * FROM setting');
    if (result.isNotEmpty) {
      final modifiableRow = Map<String, dynamic>.from(resultAgain.last);
      try {
        Map<String, dynamic> averages = calculateGroupAverages(modifiableRow['result_test'], settingData);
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
        resultTestBest: [modifiableRow],
        resultTestAll: result
      );
    }
  }

  int getAgeGroupIndex(String birthdate) {
    DateTime birth = DateTime.parse(birthdate.replaceAll("/", "-"));
    DateTime now = DateTime.now();
    int age = now.year - birth.year;
    // if (now.month < birth.month || (now.month == birth.month && now.day < birth.day)) {
    //   age--;
    // }
    switch (age ~/ 10) {
      case 0:
        return 0;
      case 1:
        return 1;
      case 2:
        return 2;
      case 3:
        return 3;
      case 4:
        return 4;
      default:
        return 5;
    }
  }

  void avgValueByAge() {
    final result = databaseHelper.db.select('''
      WITH age_groups AS (
        SELECT '10歳未満' AS age_group, 1 AS order_val
        UNION ALL
        SELECT '10代', 2
        UNION ALL
        SELECT '20代', 3
        UNION ALL
        SELECT '30代', 4
        UNION ALL
        SELECT '40代', 5
        UNION ALL
        SELECT '50歳以上', 6
      )
      SELECT 
        ag.age_group,
        COALESCE(result.avg_score, 0) AS avg_score
      FROM age_groups ag
      LEFT JOIN (
        SELECT 
          CASE
            WHEN (CAST(strftime('%Y', 'now') AS INTEGER) - CAST(substr(u.birthdate, 1, 4) AS INTEGER)) < 10 
              THEN '10歳未満'
            WHEN (CAST(strftime('%Y', 'now') AS INTEGER) - CAST(substr(u.birthdate, 1, 4) AS INTEGER)) BETWEEN 10 AND 19 
              THEN '10代'
            WHEN (CAST(strftime('%Y', 'now') AS INTEGER) - CAST(substr(u.birthdate, 1, 4) AS INTEGER)) BETWEEN 20 AND 29 
              THEN '20代'
            WHEN (CAST(strftime('%Y', 'now') AS INTEGER) - CAST(substr(u.birthdate, 1, 4) AS INTEGER)) BETWEEN 30 AND 39 
              THEN '30代'
            WHEN (CAST(strftime('%Y', 'now') AS INTEGER) - CAST(substr(u.birthdate, 1, 4) AS INTEGER)) BETWEEN 40 AND 49 
              THEN '40代'
            ELSE '50歳以上'
          END AS age_group,
          AVG(etr.score) AS avg_score
        FROM eye_test_result etr
        JOIN users u ON etr.user_id = u.user_id
        GROUP BY age_group
      ) result ON ag.age_group = result.age_group
      ORDER BY ag.order_val;
    ''');
    state = state.copyWith(avgValueByAge: result);
  }

  void getSetting() {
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

  void handleLogout(){
    state = state.copyWith(
      isLogout: true
    );
  }

  void handleCfLogout() {
    state = state.copyWith(
      isLogout: true,
      isCfLogout: true
    );
  }

  void handleBackMyPage(context) async {
    final userId = await SharedPrefs.getUserId();
    GoRouter.of(context).go(AppRoutePath.signIn, extra: userId);
  }

  Future<void> exportCsv() async {
    final settingData = databaseHelper.db.select('SELECT * FROM setting');

    final staticHeader = [
      '測定日',
      'ID',
      '生年月日(西暦)',
      '右眼球面度数',
      '左眼球面度数',
      '右眼円柱度数',
      '左眼円柱度数',
      '右眼軸',
      '左眼軸',
      '右眼コンタクトレンズ度数',
      '左眼コンタクトレンズ度数',
      '矯正状態(裸眼 or コンタクトレンズ)',
      'ターゲット数',
      'クリアタイム',
      'グループ1平均タイム',
      'グループ2平均タイム',
      'グループ3平均タイム',
      'タイム差(グループ1-グループ2)',
      'タイム比(グループ1/グループ2 )',
    ];

    const query = '''
    SELECT
      et.created_at AS 測定日,
      et.user_id    AS ID,
      u.birthdate   AS 生年月日,
      u.right_sphere_degree      AS 右眼球面度数,
      u.left_sphere_degree       AS 左眼球面度数,
      u.right_cylinder_power     AS 右眼円柱度数,
      u.left_cylinder_power      AS 左眼円柱度数,
      u.right_shaft              AS 右眼軸,
      u.left_shaft               AS 左眼軸,
      u.right_contact_lens_power AS 右眼コンタクトレンズ度数,
      u.left_contact_lens_power  AS 左眼コンタクトレンズ度数,
      et.eyeCondition            AS 矯正状態,
      et.score                   AS クリアタイム,
      et.result_test             AS result_test
    FROM eye_test_result et
    JOIN users u ON et.user_id = u.user_id
  ''';
    final raw = databaseHelper.db.select(query);

    final List<List<dynamic>> allTests = raw.map((row) {
      return jsonDecode(row['result_test'] as String) as List<dynamic>;
    }).toList();

    final int maxTargets = allTests
        .map((tests) => tests.length)
        .fold<int>(0, (prev, len) => len > prev ? len : prev);

    final timeHeaders  = List.generate(maxTargets, (i) => '反応タイム${i + 1} (秒)');
    final clickHeaders = List.generate(maxTargets, (i) => 'タッチ数${i + 1}');

    final csvData = <List<dynamic>>[
      [...staticHeader, ...timeHeaders, ...clickHeaders]
    ];

    for (int idx = 0; idx < raw.length; idx++) {
      final row   = raw[idx];
      final tests = allTests[idx];

      final timesInSeconds = tests.map<double>((e) {
        final num tMs = (e as Map<String, dynamic>)['time'] as num;
        return double.parse((tMs / 1000).toStringAsFixed(2));
      }).toList();

      final clicks = tests.map<int>((e) {
        return ((e as Map<String, dynamic>)['totalClick'] as num).toInt();
      }).toList();

      final int targetCount = timesInSeconds.length;

      final averages = calculateGroupAverages(
        row['result_test'] as String,
        settingData.map((r) => Map<String, dynamic>.from(r)).toList(),
      );

      final rowData = <dynamic>[
        row['測定日'],                                         // 測定日
        row['ID'],                                            // ID
        row['生年月日'],                                        // 生年月日
        row['右眼球面度数'],                                     // 右眼球面度数
        row['左眼球面度数'],                                     // 左眼球面度数
        row['右眼円柱度数'],                                     // 右眼円柱度数
        row['左眼円柱度数'],                                     // 左眼円柱度数
        row['右眼軸'],                                          // 右眼軸
        row['左眼軸'],                                          // 左眼軸
        row['右眼コンタクトレンズ度数'],                          // 右眼コンタクトレンズ度数
        row['左眼コンタクトレンズ度数'],                          // 左眼コンタクトレンズ度数
        row['矯正状態'] == 0 ? '裸眼' : 'コンタクトレンズ',      // 矯正状態
        targetCount,                                          // ターゲット数
        row['クリアタイム'],                                    // クリアタイム
        averages['group1Avg'],                               // グループ1平均タイム
        averages['group2Avg'],                               // グループ2平均タイム
        averages['group3Avg'],                               // グループ3平均タイム
        averages['difference'],                              // タイム差(グループ1-グループ2)
        averages['ratio'],                                   // タイム比(グループ1/グループ2 )
        /// 反応タイム1…N
        for (var i = 0; i < maxTargets; i++)
          i < timesInSeconds.length ? timesInSeconds[i] : '',
        /// タッチ数1…N
        for (var i = 0; i < maxTargets; i++)
          i < clicks.length ? clicks[i] : '',
      ];

      csvData.add(rowData);
    }

    final csv = const ListToCsvConverter().convert(csvData);
    const bom = '\ufeff';
    final exeDir = File(Platform.resolvedExecutable).parent;
    final now   = DateTime.now();
    final fileName =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}.csv';
    final path = p.join(exeDir.path, fileName);

    await File(path).writeAsString(bom + csv, encoding: utf8);
  }
}

class ResultStatisticsState {
  ResultStatisticsState({
    required this.totalScoreGuest,
    required this.totalAvgScore,
    required this.topRank,
    required this.totalTodayTest,
    required this.settingTime,
    required this.avgGroup1,
    required this.avgGroup2,
    required this.score,
    required this.resultTestBest,
    required this.resultTestAll,
    required this.avgValueByAge,
    required this.isLogout,
    required this.isCfLogout,
    required this.patternSelection,
    required this.spots,
    required this.checkTime
  });

  double totalScoreGuest;
  double totalAvgScore;
  dynamic topRank;
  int totalTodayTest;
  double? settingTime;
  double? avgGroup1;
  double? avgGroup2;
  double? score;
  dynamic resultTestBest;
  dynamic resultTestAll;
  dynamic avgValueByAge;
  bool isLogout;
  bool isCfLogout;
  int? patternSelection;
  bool spots;
  bool checkTime;

  ResultStatisticsState copyWith({
    double? totalScoreGuest,
    double? totalAvgScore,
    dynamic topRank,
    int? totalTodayTest,
    double? settingTime,
    double? avgGroup1,
    double? avgGroup2,
    double? score,
    dynamic resultTestBest,
    dynamic resultTestAll,
    dynamic avgValueByAge,
    bool? isLogout,
    bool? isCfLogout,
    int? patternSelection,
    bool? spots,
    bool? checkTime
  }) {
    return ResultStatisticsState(
      totalScoreGuest: totalScoreGuest ?? this.totalScoreGuest,
      totalAvgScore: totalAvgScore ?? this.totalAvgScore,
      topRank: topRank ?? this.topRank,
      totalTodayTest: totalTodayTest ?? this.totalTodayTest,
      settingTime: settingTime ?? this.settingTime,
      avgGroup1: avgGroup1 ?? this.avgGroup1,
      avgGroup2: avgGroup2 ?? this.avgGroup2,
      score: score ?? this.score,
      resultTestBest: resultTestBest ?? this.resultTestBest,
      resultTestAll: resultTestAll ?? this.resultTestAll,
      avgValueByAge: avgValueByAge ?? this.avgValueByAge,
      isLogout: isLogout ?? this.isLogout,
      isCfLogout: isCfLogout ?? this.isCfLogout,
      patternSelection: patternSelection ?? this.patternSelection,
      spots: spots ?? this.spots,
      checkTime: checkTime ?? this.checkTime
    );
  }
}
