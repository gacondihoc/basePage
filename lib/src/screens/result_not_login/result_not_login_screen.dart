// Project: Sport Vision

import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/screens/result_not_login/result_not_login_provider.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/widgets/app_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ResultNotLoginScreen extends ConsumerStatefulWidget {
  const ResultNotLoginScreen({super.key});

  @override
  ConsumerState<ResultNotLoginScreen> createState() => _ResultNotLoginState();
}

class _ResultNotLoginState extends ConsumerState<ResultNotLoginScreen> {
  final _provider = ResultNotLoginNotifier.provider;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _audioPlayer.play(AssetSource('sounds/result.wav'));
    ref.read(_provider.notifier).init();
  }

  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(_provider);
    final scale = MediaQuery.of(context).size.width < 1920 && MediaQuery.of(context).devicePixelRatio >= 1.5
        ? 1.8
        : MediaQuery.of(context).devicePixelRatio.clamp(1.0, 1.2);

    return AppLayout(
      isLoggedIn: false,
      isLogo: watch.patternSelection == 2 ? false : true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        if (watch.patternSelection == 2) ...[
                          const SizedBox(height: 40),
                          _buildBoxStatisticsBasic(scale),
                          const SizedBox(height: 40),
                        ],
                        Expanded(
                          child: Row(
                            children: [
                              const SizedBox(width: 40),
                              Expanded(flex: 5, child: _buildRankContainer(scale)),
                              const SizedBox(width: 60),
                              Expanded(flex: 5, child: _buildChart(scale)),
                              const SizedBox(width: 40),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        if (watch.patternSelection == 1) ...[
                          _buildBoxStatistics(scale),
                          const SizedBox(height: 40),
                        ],
                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              ),
              watch.patternSelection == 2 ? Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/icons/logo.png',
                      height: getHeightSize(60),
                      fit: BoxFit.cover,
                    ),
                  ],
                ),
              ) : const SizedBox(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBoxStatisticsBasic(scale) {
    final watch = ref.watch(_provider);
    return Padding(
      padding: const EdgeInsets.only(right: 60),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildDataBox(
              "本日の測定人数",
              '${watch.totalTodayTest.toString()}人',
              AppColors.CL_Color_4,
              AppColors.CL_Color_7,
              200, scale, fontSize: 35
          ),
        ],
      ),
    );
  }

  Widget _buildBoxStatistics(scale) {
    final watch = ref.watch(_provider);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildDataBox(
          "本日の測定人数",
          '${watch.totalTodayTest.toString()}人',
          AppColors.CL_Color_4,
          AppColors.CL_Color_7,
          200, scale
        ),
        const SizedBox(width: 30),
        _buildDataBox(
          "グループ1平均タイム",
          watch.resultTest.isNotEmpty
              ? '${watch.resultTest.first['group1Avg'].toStringAsFixed(2)}秒'
              : '0.00秒',
          AppColors.CL_Color_2,
          AppColors.CL_Color_8,
          250, scale
        ),
        _buildDataBox(
          "グループ2平均タイム",
          watch.resultTest.isNotEmpty
              ? '${watch.resultTest.first['group2Avg'].toStringAsFixed(2)}秒'
              : '0.00秒',
          AppColors.CL_Color_2,
          AppColors.CL_Color_8,
          250, scale
        ),
        const SizedBox(width: 30),
        _buildDataBox(
          "タイム差",
          watch.resultTest.isNotEmpty
              ? (((watch.resultTest.first['group1Avg'] ?? 0) - (watch.resultTest.first['group2Avg'] ?? 0)))
              .toStringAsFixed(2)
              : "0.00",
          AppColors.CL_Color_3,
          AppColors.CL_Color_9,
          200, scale
        ),
        _buildDataBox(
          "タイム比",
          watch.resultTest.isNotEmpty
              ? ((watch.resultTest.first['group1Avg'] ?? 0) == 0 || (watch.resultTest.first['group2Avg'] ?? 0) == 0)
              ? "0.00"
              : ((watch.resultTest.first['group1Avg'] ?? 0) / (watch.resultTest.first['group2Avg'] ?? 0))
              .toStringAsFixed(2)
              : "0.00",
          AppColors.CL_Color_3,
          AppColors.CL_Color_9,
          200, scale
        ),
      ],
    );
  }

  Widget _buildDataBox(String title, String value, Color titleColor, Color valueColor, int width, double scale, {
      int fontSize = 14,
  }) {
    final watch = ref.watch(_provider);
    fontSize = (scale > 1 && fontSize == 14 ? 18 : fontSize);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1),
      child: Column(
        children: [
          Container(
            width: getWidthSize(width),
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            decoration: BoxDecoration(
              color: titleColor,
            ),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: (scale > 1 ? 18 : 14) / scale ),
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: getWidthSize(width),
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            decoration: BoxDecoration(
              color: valueColor,
            ),
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: title == 'タイム比' && (double.tryParse(value) ?? 0) > (watch.settingTime ?? 0)
                    ? AppColors.CL_Color_2
                    : Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: fontSize / scale
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(double scale) {
    final watch = ref.watch(_provider);
    final avgTotal = watch.totalAvgScore;
    final guestScore = watch.totalScoreGuest;

    double safeMax = avgTotal > guestScore ? avgTotal : guestScore;
    if (safeMax <= 0) safeMax = 1;

    double bumpedMax = safeMax;
    if (avgTotal + 3 > bumpedMax) bumpedMax = avgTotal + 3;
    if (guestScore + 3 > bumpedMax) bumpedMax = guestScore + 3;

    const int segments = 5;
    double interval = (bumpedMax / segments).ceilToDouble();
    if (interval < 1) interval = 1;
    final double maxY = interval * segments;

    final height = MediaQuery.of(context).size.height / 2;

    return Center(
      child: Container(
        width: double.infinity,
        height: height,
        padding: const EdgeInsets.fromLTRB(50, 30, 50, 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.CL_Color_10, width: 2),
          boxShadow: const [
            BoxShadow(
              color: AppColors.CL_Color_10,
              blurRadius: 1,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Text(
                "(秒)",
                style: TextStyle(
                  fontSize: (scale > 1 ? 18 : 12) / scale,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(
              height: height - (scale > 1 ? 95 : 90),
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: maxY,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      fitInsideVertically: true,
                      fitInsideHorizontally: true,
                      tooltipBgColor: Colors.white.withOpacity(0.1),
                      tooltipPadding: EdgeInsets.only(bottom: (scale > 1 ? -30 : -25)),
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          rod.toY.toStringAsFixed(2),
                          TextStyle(
                            color: Colors.black,
                            fontSize: (scale > 1 ? 18 : 14) / scale,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          final label = value.toInt() == 0
                              ? "あなたのクリアタイム"
                              : "みんなのクリアタイム";
                          return Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: (scale > 1 ? 18 : 14) / scale,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: interval,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toStringAsFixed(0),
                            style: TextStyle(
                              fontSize: (scale > 1 ? 18 : 14) / scale,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                      ),
                    ),
                    rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    horizontalInterval: interval,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) =>
                    const FlLine(color: Colors.grey, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: const Border(
                      top: BorderSide(color: Colors.grey, width: 1.0),
                      bottom: BorderSide(color: Colors.grey, width: 1.0),
                      left: BorderSide.none,
                      right: BorderSide.none,
                    ),
                  ),
                  barGroups: [
                    BarChartGroupData(
                      x: 0,
                      barRods: [
                        BarChartRodData(
                          toY: guestScore,
                          color: AppColors.CL_Color_2,
                          width: 40,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ],
                      showingTooltipIndicators: [0],
                    ),
                    BarChartGroupData(
                      x: 1,
                      barRods: [
                        BarChartRodData(
                          toY: avgTotal,
                          color: AppColors.CL_Color_3,
                          width: 40,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ],
                      showingTooltipIndicators: [0],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRankContainer(scale) {
    final watch = ref.watch(_provider);
    final height = MediaQuery.of(context).size.height / 2;
    return SizedBox(
      height: height,
      child: Column(
        children: [
            Transform.translate(
              offset: const Offset(0, -10),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _buildBoxStatistical(
                        'あなたのクリアタイム',
                        watch.totalScoreGuest,
                        scale,
                        color: AppColors.CL_Color_2,
                        fontSize: 45,
                        fontSizeUnit: 30,
                      ),
                    ),
                    const SizedBox(width: 40),
                    Expanded(
                      child: _buildBoxStatistical(
                        'みんなのクリアタイム',
                        watch.totalAvgScore,
                        scale,
                        fontSize: 35,
                        fontSizeUnit: 30,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _buildRank(scale),
            ),
          ],
      ),
    );
  }

  Widget _buildRank(scale) {
    final watch = ref.watch(_provider);
    final List<dynamic> rankData = watch.topRank;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        double height = constraints.maxHeight - 62;
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.fromLTRB(70, 20, 70, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.CL_Color_10, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.CL_Color_10,
                    blurRadius: 5,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Table(
                    columnWidths: const {
                      0: FixedColumnWidth(60),
                      1: FlexColumnWidth(),
                      2: FlexColumnWidth(),
                    },
                    children: [
                      for (int i = 0; i < 5; i++)
                        TableRow(
                          children: [
                            Container(
                              height: height / 5,
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: AppColors.CL_Color_12, width: 2),
                                ),
                              ),
                              child: Center(
                                child: i < 3
                                    ? Image.asset(
                                  'assets/icons/rank_${i + 1}.png',
                                  width: getWidthSize(100),
                                  height: getHeightSize(100),
                                  fit: BoxFit.contain,
                                )
                                    : Text(
                                  '${i + 1}th',
                                  style: TextStyle(
                                      fontSize: (scale > 1 ? 22: 18) / scale, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            Container(
                              height: height / 5,
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: AppColors.CL_Color_12, width: 2),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  (i < rankData.length && rankData[i]['score'] != null)
                                      ? '${(double.tryParse(rankData[i]['score'].toString()) ?? 0).toStringAsFixed(2)} 秒'
                                      : '-',
                                  style: TextStyle(fontSize: (scale > 1 ? 18: 14) / scale, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            Container(
                              height: height / 5,
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: AppColors.CL_Color_12, width: 2),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  (i < rankData.length && rankData[i]["name"] != null) ? rankData[i]["name"] : '-',
                                  style: TextStyle(fontSize: (scale > 1 ? 18: 14) / scale, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  "本日のベスト5",
                  style: TextStyle(
                    fontSize: (scale > 1 ? 22 : 16) / scale,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBoxStatistical(
      String title,
      double num,
      double scale, {
        Color color = Colors.black,
        int fontSize = 20,
        int fontSizeUnit = 14,
      }) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          constraints: const BoxConstraints.expand(),
          margin: const EdgeInsets.only(top: 12, bottom: 20),
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.CL_Color_10, width: 2),
            boxShadow: const [
              BoxShadow(
                color: AppColors.CL_Color_10,
                blurRadius: 5,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  num.toStringAsFixed(2),
                  style: TextStyle(
                    fontSize: fontSize / scale,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '秒',
                  style: TextStyle(
                    fontSize: fontSizeUnit / scale,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontSize: (scale > 1 ? 18 : 16) / scale,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    final read = ref.read(_provider.notifier);
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            text: "トップページへ戻る",
            backgroundColor: AppColors.CL_Color_5,
            textColor: Colors.white,
            height: getHeightSize(60),
            width: getWidthSize(320),
            borderRadius: 20,
            onPressed: () {
              context.go(AppRoutePath.home);
            },
          ),
        ),
        Align(
          alignment: Alignment.center,
          child: AppButton(
            text: "もういちど",
            backgroundColor: AppColors.CL_Color_2,
            textColor: Colors.white,
            height: getHeightSize(60),
            width: getWidthSize(250),
            borderRadius: 20,
            sound: false,
            onPressed: () {
              read.onceAgain(context);
            },
          ),
        ),
      ],
    );
  }

}
