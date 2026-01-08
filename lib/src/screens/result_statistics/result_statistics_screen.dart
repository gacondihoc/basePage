// Project: Sport Vision

import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/screens/result_statistics/result_statistics_provider.dart';
import 'package:sport_vision/src/services/local/shared_prefs.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/utils/supporting_files/i18n.dart';
import 'package:sport_vision/src/utils/supporting_files/lang.dart';
import 'package:sport_vision/src/widgets/app_button.dart';
import 'package:sport_vision/src/widgets/app_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:sport_vision/src/widgets/app_text.dart';

class ResultStatisticsScreen extends ConsumerStatefulWidget {
  const ResultStatisticsScreen({super.key});

  @override
  ConsumerState<ResultStatisticsScreen> createState() => _ResultStatisticsState();
}

class _ResultStatisticsState extends ConsumerState<ResultStatisticsScreen> {
  final _provider = ResultStatisticsNotifier.provider;
  final AudioPlayer _audioPlayer = AudioPlayer();
  late final ScrollController _scrollController;
  bool _hasAutoScrolled = false;

  List<FlSpot> mainSpots = [];

  @override
  void initState() {
    super.initState();
    _audioPlayer.play(AssetSource('sounds/result.wav'));
    ref.read(_provider.notifier).init();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final read = ref.read(_provider.notifier);
    final watch = ref.watch(_provider);
    print(MediaQuery.of(context).size.width);
    return AppLayout(
      isLoggedIn: !watch.isCfLogout,
      onLogout: () {
        read.handleLogout();
      },
      isLogo: watch.patternSelection == 2 ? false : true,
      child: !watch.isLogout ?
      LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.of(context).size.width < 1920 && MediaQuery.of(context).devicePixelRatio >= 1.5
              ? 1.8
              : MediaQuery.of(context).devicePixelRatio.clamp(1.0, 1.2);
          final watch = ref.watch(_provider);
          return Stack(
            children: [
              if (watch.patternSelection == 2)
                Positioned(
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
                ),
              SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        if (watch.patternSelection == 2) ...[
                          SizedBox(height: 40 / scale),
                          _buildBoxStatisticsBasic(scale),
                          SizedBox(height: 40 / scale),
                        ],
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: buildChartContainer(
                                      false,
                                      'クリアタイム推移',
                                      scale,
                                    ),
                                  ),
                                  SizedBox(width: getSize(40)),
                                  Expanded(
                                    flex: 4,
                                    child: buildChartContainer(
                                      true,
                                      '年代別平均クリアタイム',
                                      scale,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              if (watch.patternSelection == 1)
                                _buildBoxStatistics(scale),
                            ],
                          ),
                        ),
                        // Bottom buttons
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: AppButton(
                                text: "マイページへ戻る",
                                backgroundColor: AppColors.CL_Color_6,
                                textColor: Colors.black,
                                height: getHeightSize(60),
                                width: getWidthSize(300),
                                borderRadius: 20,
                                onPressed: () {
                                  read.handleBackMyPage(context);
                                },
                              ),
                            ),
                            if (watch.spots)
                              Align(
                                alignment: Alignment.center,
                                child: AppButton(
                                  text: "もういちど",
                                  backgroundColor: AppColors.CL_Color_2,
                                  textColor: Colors.white,
                                  height: getHeightSize(60),
                                  width: getWidthSize(250),
                                  borderRadius: 20,
                                  onPressed: () async {
                                    final userId = await SharedPrefs.getUserId();
                                    context.go(
                                      AppRoutePath.signIn,
                                      extra: {
                                        'userId': userId,
                                        'status': 1,
                                      },
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ) :
      watch.isCfLogout ? Column(children: [
        const Spacer(),
        Expanded(
            flex: 4,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    Expanded(
                      flex: 2,
                      child: Container(
                          alignment: Alignment.center,
                          child: AppText(
                            i18n("ログアウトされました。"),
                            style: AppTheme.txtTheme.titleLarge,
                            textAlign: TextAlign.center,
                          )),
                    ),
                    const Spacer()
                  ],
                ),
              ],
            )),
        _buildAppComfirmLogout(context),
        const Spacer(
          flex: 2,
        ),
      ])
          : Column(
        children: [
          const Spacer(),
          Expanded(
              flex: 4, child: _buildAppWearContactLenses(context)),
          Expanded(child: _buildAppComfirm(context)),
          const Spacer(),
          Expanded(child: _buildAppBackMyPage(context))
        ],
      ),
    );
  }

  Widget _buildBoxStatisticsBasic(double scale) {
    final watch = ref.watch(_provider);

    return Padding(
      padding: const EdgeInsets.only(right: 60),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildDataBox(
            "クリアタイム",
            watch.resultTestBest.isNotEmpty
                ? '${watch.resultTestBest.first['score']?.toStringAsFixed(1)}秒'
                : '0.0秒',
            AppColors.CL_Color_4,
            AppColors.CL_Color_7,
            200,
            scale,
            fontSize: 35,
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
        _buildDataBox("クリアタイム", watch.resultTestBest.isNotEmpty
            ? '${watch.resultTestBest.first['score']?.toStringAsFixed(1)}秒'
            : '0.0秒'
            , AppColors.CL_Color_4, AppColors.CL_Color_7, 200, scale),
        const SizedBox(width: 30),
        _buildDataBox(
            "グループ1平均タイム",
            watch.resultTestBest.isNotEmpty
                ? '${watch.resultTestBest.first['group1Avg']?.toStringAsFixed(2)}秒'
                : '0.00秒',
            AppColors.CL_Color_2,
            AppColors.CL_Color_8,
            240, scale
        ),
        _buildDataBox(
            "グループ2平均タイム",
            watch.resultTestBest.isNotEmpty
                ? '${watch.resultTestBest.first['group2Avg']?.toStringAsFixed(2)}秒'
                : '0.00秒',
            AppColors.CL_Color_2,
            AppColors.CL_Color_8,
            240, scale
        ),
        const SizedBox(width: 30),
        _buildDataBox(
            "タイム差",
            watch.resultTestBest.isNotEmpty
                ? (((watch.resultTestBest.first['group1Avg'] ?? 0) - (watch.resultTestBest.first['group2Avg'] ?? 0))).toStringAsFixed(2)
                : "0.00",
            AppColors.CL_Color_3,
            AppColors.CL_Color_9,
            200, scale
        ),
        _buildDataBox(
            "タイム比",
            watch.resultTestBest.isNotEmpty
                ? (((watch.resultTestBest.first['group1Avg'] ?? 0) == 0 ||
                (watch.resultTestBest.first['group2Avg'] ?? 0) == 0)
                ? "0.00"
                : ((watch.resultTestBest.first['group1Avg'] ?? 0) /
                (watch.resultTestBest.first['group2Avg'] ?? 0))
                .toStringAsFixed(2))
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
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: (scale > 1 ? 18 : 14) / scale),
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
                  fontWeight: FontWeight.bold, fontSize: fontSize / scale
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildChartContainer(bool isCharRight, String title, scale) {
    return Stack(
      children: [
        Container(
          margin: EdgeInsets.only(top: 20 / scale),
          padding: EdgeInsets.all(20 / scale),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey, width: 2),
            borderRadius: BorderRadius.circular(30 / scale),
          ),
          child: isCharRight ? buildChartRight(scale) : buildChartLeft(scale),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 2),
              color: Colors.white,
              child: Text(
                title,
                style: TextStyle(fontSize: (scale > 1 ? 32 : 20) / scale, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildChartLeft(double scale) {
    final watch = ref.watch(_provider);

    final spots = <FlSpot>[];
    for (var i = 0; i < watch.resultTestAll.length; i++) {
      spots.add(FlSpot(
        i.toDouble(),
        (watch.resultTestAll[i]['score'] as num).toDouble(),
      ));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => mainSpots = spots);
    });

    const int segments = 8;
    final scores = spots.map((s) => s.y).toList();
    final rawMax = scores.isNotEmpty ? scores.reduce(max) : 0.0;
    final safeMax = rawMax <= 0 ? 1 : rawMax;
    double interval = (safeMax / segments).ceilToDouble();
    if (interval < 1) interval = 1;
    final maxY = interval * (segments + 1);

    final chartTotalH = MediaQuery.of(context).size.height * 0.4 + 20;
    const reservedBottom = 75.0;
    final gridH = chartTotalH - reservedBottom;
    final yAxisH = gridH + 16;

    final fixedSpacing = 120.0 / scale;
    final totalW = spots.length * fixedSpacing;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasAutoScrolled && _scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        Future.delayed(const Duration(seconds: 2), () {
          _hasAutoScrolled = true;
        });
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 10, bottom: 15),
          child: Text(
            "(秒)",
            style: TextStyle(
              fontSize: (scale > 1 ? 18 : 12) / scale,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        SizedBox(
          height: chartTotalH,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Transform.translate(
                offset: const Offset(0, -10),
                child: SizedBox(
                  width: 40,
                  height: yAxisH,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(segments + 1, (i) {
                      final val = (maxY - i * interval).toInt();
                      return Text(
                        val.toString(),
                        style: TextStyle(
                          fontSize: (scale > 1 ? 16 : 14) / scale,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }),
                  ),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final fullWidth = constraints.maxWidth;
                    final chartWidth = max(totalW, fullWidth);

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      controller: _scrollController,
                      child: SizedBox(
                        width: chartWidth,
                        height: chartTotalH,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: LineChart(
                            LineChartData(
                              minX: 0,
                              maxX: spots.length - 1.0,
                              minY: 0,
                              maxY: maxY,
                              gridData: FlGridData(
                                show: true,
                                horizontalInterval: interval,
                                drawVerticalLine: false,
                                getDrawingHorizontalLine: (v) => FlLine(
                                  color: v == 0
                                      ? Colors.black
                                      : AppColors.CL_Color_12.withOpacity(1),
                                  strokeWidth: v == 0 ? 1.5 : 1,
                                ),
                              ),
                              titlesData: FlTitlesData(
                                leftTitles:
                                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles:
                                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles:
                                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: reservedBottom,
                                    interval: 1,
                                    getTitlesWidget: (value, meta) {
                                      final idx = value.toInt();
                                      if (idx >= 0 && idx < spots.length) {
                                        final date = (watch.resultTestAll[idx]['created_at']
                                        as String)
                                            .substring(0, 10)
                                            .replaceAll('-', '/');
                                        return Padding(
                                          padding: EdgeInsets.only(
                                            left: idx == 0 ? 70.0 : 0.0,
                                            top: 20 / scale,
                                            right: 20 / scale,
                                          ),
                                          child: Transform.rotate(
                                            angle: -pi / 4,
                                            child: Text(
                                              date,
                                              style: TextStyle(
                                                fontSize: (scale > 1 ? 15 : 12) / scale,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    },
                                  ),
                                ),
                              ),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: spots,
                                  isCurved: false,
                                  barWidth: 2,
                                  color: AppColors.CL_Color_1,
                                  dotData: FlDotData(
                                    show: true,
                                    getDotPainter: (spot, _, __, ___) {
                                      final entry = watch.resultTestAll[spot.x.toInt()];
                                      final createdAt = entry['created_at'] as String;
                                      final today = DateTime.now();
                                      final todayStr =
                                          "${today.year.toString().padLeft(4, '0')}/"
                                          "${today.month.toString().padLeft(2, '0')}/"
                                          "${today.day.toString().padLeft(2, '0')}";
                                      final pointDate =
                                      createdAt.substring(0, 10).replaceAll('-', '/');
                                      final lastCreatedAt =
                                      watch.resultTestAll.last['created_at'] as String;
                                      Color dotColor;
                                      if ((pointDate == todayStr && createdAt == lastCreatedAt) ||
                                          (createdAt == lastCreatedAt && !watch.checkTime)) {
                                        dotColor = AppColors.CL_Color_2;
                                      } else {
                                        final eyeCondition =
                                        entry['eyeCondition'] as int;
                                        dotColor = eyeCondition == 0
                                            ? AppColors.CL_Color_6
                                            : AppColors.CL_Color_1;
                                      }
                                      return CustomDotPainterWithLabel(
                                          spot.y, dotColor, scale);
                                    },
                                  ),
                                ),
                              ],
                              borderData: FlBorderData(
                                show: true,
                                border: const Border(
                                  top: BorderSide(color: AppColors.CL_Color_12, width: 1),
                                  bottom: BorderSide(color: AppColors.CL_Color_12, width: 1),
                                  left: BorderSide.none,
                                  right: BorderSide.none,
                                ),
                              ),
                              lineTouchData: const LineTouchData(
                                enabled: false,
                                handleBuiltInTouches: false,
                                touchCallback: null,
                              ),
                            ),
                            duration: Duration.zero,
                            curve: Curves.linear,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 10 / scale),
        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendItem(AppColors.CL_Color_6, "裸眼の結果", scale),
            const SizedBox(width: 30),
            _buildLegendItem(AppColors.CL_Color_1, "コンタクトレンズでの結果", scale),
            const SizedBox(width: 30),
            _buildLegendItem(AppColors.CL_Color_2, "本日の結果", scale),
          ],
        ),
      ],
    );
  }

  Widget buildChartRight(scale) {
    final watch = ref.watch(_provider);
    final read = ref.read(_provider.notifier);

    int ageGroupIndex = 0;
    if (watch.resultTestAll != null && watch.resultTestAll.isNotEmpty) {
      ageGroupIndex = read.getAgeGroupIndex(watch.resultTestAll.last['birthdate']);
    }

    final double userScore = (watch.resultTestAll != null && watch.resultTestAll.isNotEmpty)
        ? (watch.resultTestAll.last['score'] as num).toDouble()
        : 0.0;

    final List<FlSpot> mainSpots = !watch.checkTime && userScore != 0.0 ? [
      FlSpot(ageGroupIndex.toDouble(), userScore),
    ] : [];

    final double height = MediaQuery.of(context).size.height / 10 * 4 + 10;

    double computedMaxY;
    if (watch.avgValueByAge != null && watch.avgValueByAge.isNotEmpty) {
      double maxAvgScore = watch.avgValueByAge
          .map<double>((data) => (data['avg_score'] as num).toDouble())
          .reduce((double a, double b) => a > b ? a : b);
      double maxValue = maxAvgScore > userScore ? maxAvgScore : userScore;
      computedMaxY = ((maxValue + 1) / 10).ceil() * 10;
    } else {
      computedMaxY = ((userScore + 1) / 10).ceil() * 10;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 10, bottom: 0),
          child: Text(
            "(秒)",
            style: TextStyle(fontSize: (scale > 1 ? 18 : 12) / scale, fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: height,
            child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (watch.avgValueByAge != null && watch.avgValueByAge.isNotEmpty)
                      ? (watch.avgValueByAge.length - 1).toDouble()
                      : 6.0,
                  minY: 0,
                  maxY: computedMaxY,
                  lineTouchData: const LineTouchData(enabled: false),
                  lineBarsData: [
                    /// The average value is shown as a gray dash with a number (pre-plotted)
                    LineChartBarData(
                      spots: List.generate(
                        watch.avgValueByAge.length,
                            (index) => FlSpot(
                          index.toDouble(),
                          (watch.avgValueByAge[index]['avg_score'] as num).toDouble(),
                        ),
                      ),
                      isCurved: false,
                      barWidth: 0,
                      belowBarData: BarAreaData(show: false),
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) =>
                            HorizontalDashDotPainterWithLabel((watch.avgValueByAge[index]['avg_score'] as num).toDouble(), scale),
                      ),
                    ),
                    /// The main chart with points (pink dots), drawn later should be on top
                    LineChartBarData(
                      spots: mainSpots,
                      isCurved: false,
                      barWidth: 0,
                      belowBarData: BarAreaData(show: false),
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return PinkDotPainterWithLabel(spot.y , scale);
                        },
                      ),
                    ),
                  ],
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: computedMaxY / 10,
                        getTitlesWidget: (value, meta) => Text(
                          value.toInt().toString(),
                          style: TextStyle(fontSize: (scale > 1 ? 16 : 12) / scale, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < watch.avgValueByAge.length) {
                            String label = watch.avgValueByAge[value.toInt()]['age_group'] ?? "";
                            return Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: Transform.rotate(
                                angle: -0.785398,
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: (scale > 1 ? 15 : 12) / scale,
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          }
                          return Container();
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: computedMaxY / 10,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: AppColors.CL_Color_12.withOpacity(1),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: const Border(
                      top: BorderSide(color: AppColors.CL_Color_12, width: 1),
                      bottom: BorderSide(color: AppColors.CL_Color_12, width: 1),
                      left: BorderSide.none,
                      right: BorderSide.none,
                    ),
                  ),
                )
            ),
          ),
        ),
        /// Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendItem(AppColors.CL_Color_12, "平均", scale, isRound: false),
            const SizedBox(width: 30),
            _buildLegendItem(AppColors.CL_Color_2, "本日の結果", scale),
          ],
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String text, scale, {bool isRound = true}) {
    return Row(
      children: [
        isRound
            ? Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        )
            : Container(
          width: 12,
          height: 2,
          color: color,
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(fontSize: (scale > 1 ? 16 : 13) / scale, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildAppWearContactLenses(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Expanded(
              flex: 2,
              child: Container(
                  alignment: Alignment.center,
                  child: AppText(
                    i18n("ログアウトしますか？"),
                    style: AppTheme.txtTheme.titleLarge,
                    textAlign: TextAlign.center,
                  )),
            ),
            const Spacer()
          ],
        ),
      ],
    );
  }

  Widget _buildAppComfirm(BuildContext context) {
    final provider = ref.read(_provider.notifier);
    final watch = ref.watch(_provider);
    return Column(
      children: [
        Row(
          children: [
            const Spacer(
              flex: 3,
            ),
            Expanded(
              flex: 2,
              child: AppButton(
                text: i18n(Lang.SIGN_UP_OK),
                backgroundColor: AppColors.CL_Color_3,
                borderRadius: 30,
                textColor: AppColors.CL_000000,
                onPressed: () {
                  provider.handleCfLogout();
                },
              ),
            ),
            const Spacer(),
            Expanded(
              flex: 2,
              child: AppButton(
                  text: i18n("キャンセル"),
                  backgroundColor: AppColors.CL_FFFFFF,
                  borderRadius: 30,
                  borderColor: AppColors.CL_000000,
                  textColor: AppColors.CL_000000,
                  onPressed: () => {
                    setState(() {
                      watch.isLogout = false;
                    })
                  }),
            ),
            const Spacer(
              flex: 3,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAppBackMyPage(BuildContext context) {
    final provider = ref.read(_provider.notifier);
    return Align(
        alignment: Alignment.bottomCenter,
        child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
          AppButton(
            text: i18n(Lang.SIGN_UP_BACK_MY_PAGE),
            width: getWidthSize(300),
            backgroundColor: AppColors.CL_Color_6,
            height: getHeightSize(60),
            borderRadius: 20,
            textColor: AppColors.CL_000000,
            onPressed: () {
              provider.handleBackMyPage(context);
              provider.clear();
            },
          )
        ]));
  }

  Widget _buildAppComfirmLogout(BuildContext context) {
    final provider = ref.read(_provider.notifier);
    return Column(
      children: [
        Row(
          children: [
            const Spacer(
              flex: 2,
            ),
            Expanded(
              child: AppButton(
                text: i18n("トップページへ戻る"),
                width: getWidthSize(300),
                backgroundColor: AppColors.CL_Color_5,
                height: getHeightSize(80),
                borderRadius: 30,
                onPressed: () {
                  context.go(AppRoutePath.home);
                  provider.clear();
                },
              ),
            ),
            const Spacer(
              flex: 2,
            ),
          ],
        ),
      ],
    );
  }
}

/// Custom class to draw dashes and display numbers
class HorizontalDashDotPainterWithLabel extends FlDotPainter {
  final double value;
  final double scale;

  HorizontalDashDotPainterWithLabel(this.value, this.scale);

  @override
  List<Object?> get props => [value];

  @override
  void draw(Canvas canvas, FlSpot spot, Offset offset) {
    final Paint paint = Paint()
      ..color = AppColors.CL_Color_12
      ..strokeWidth = 3;

    const double halfLength = 6;
    canvas.drawLine(
      Offset(offset.dx - halfLength, offset.dy),
      Offset(offset.dx + halfLength, offset.dy),
      paint,
    );

    final TextSpan span = TextSpan(
      style: TextStyle(color: Colors.grey, fontSize: (scale > 1 ? 16 : 12) / scale),
      text: value.toStringAsFixed(1),
    );
    final TextPainter textPainter = TextPainter(
      text: span,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(offset.dx - textPainter.width / 2, offset.dy - 26 / scale));
  }

  Size getSize(FlSpot spot) => const Size(12, 2);

  Offset getOffset(FlSpot spot) => Offset.zero;
}

/// Custom layer of pink dot with value above
class PinkDotPainterWithLabel extends FlDotPainter {
  final double value;
  final double scale;

  PinkDotPainterWithLabel(this.value, this.scale);

  @override
  List<Object?> get props => [value];

  @override
  void draw(Canvas canvas, FlSpot spot, Offset offset) {
    final Paint paint = Paint()
      ..color = AppColors.CL_Color_2
      ..strokeWidth = 2;

    canvas.drawCircle(offset, 6 / scale, paint);

    final TextSpan span = TextSpan(
      style: TextStyle(color: Colors.black, fontSize: (scale > 1 ? 16 : 12) / scale, fontWeight: FontWeight.bold),
      text: value.toStringAsFixed(1),
    );
    final TextPainter textPainter = TextPainter(
      text: span,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(offset.dx - textPainter.width / 2, offset.dy - (-10) / scale));
  }

  Size getSize(FlSpot spot) => Size((scale > 1 ? 18 : 12), (scale > 1 ? 18 : 12));

  Offset getOffset(FlSpot spot) => Offset.zero;
}

class CustomDotPainterWithLabel extends FlDotPainter {
  final double value;
  final Color dotColor;
  final double scale;

  CustomDotPainterWithLabel(this.value, this.dotColor, this.scale);

  @override
  List<Object?> get props => [value, dotColor];

  @override
  void draw(Canvas canvas, FlSpot spot, Offset offset) {
    final Paint paint = Paint()
      ..color = dotColor
      ..strokeWidth = 2;

    canvas.drawCircle(offset, 8 / scale, paint);

    final TextSpan span = TextSpan(
      style: TextStyle(color: Colors.black, fontSize: (scale > 1 ? 16 : 12) / scale, fontWeight: FontWeight.bold),
      text: value.toStringAsFixed(1),
    );
    final TextPainter textPainter = TextPainter(
      text: span,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(offset.dx - textPainter.width / 2, offset.dy -30 / scale));
  }

  @override
  Size getSize(FlSpot spot) => Size((scale > 1 ? 16 : 12), (scale > 1 ? 16 : 12));

  Offset getOffset(FlSpot spot) => Offset.zero;
}

