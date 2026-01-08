// Project: Sport Vision

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sport_vision/src/app/router.dart';
import 'package:sport_vision/src/screens/setting/setting_provider.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/utils/utils.dart';
import 'package:sport_vision/src/widgets/app_button.dart';

class SettingScreen extends ConsumerStatefulWidget {
  const SettingScreen({super.key});

  @override
  ConsumerState<SettingScreen> createState() => _SignUpState();
}

class _SignUpState extends ConsumerState<SettingScreen> {
  final _provider = SettingNotifier.provider;

  @override
  void initState() {
    super.initState();
    ref.read(_provider.notifier).init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: widget.key,
      body: SafeArea(
        child: _body(context),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final watch = ref.watch(_provider);
    final read = ref.read(_provider.notifier);
    final double bottomAreaHeight = getHeightSize(50) + 10;

    return LayoutBuilder(builder: (context, constraints) {
      final scale = MediaQuery.of(context).size.width < 1920 &&
              MediaQuery.of(context).devicePixelRatio > 1.5
          ? 1.6
          : MediaQuery.of(context).devicePixelRatio.clamp(1.0, 1.3);
      return Container(
        color: AppColors.CL_808080,
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(scale),
              Expanded(
                child: watch.mode != SettingModeEnum.patternSelection
                    ? _buildBody(scale)
                    : _buildPatternSelection(),
              ),
              _buildFooter(scale),
              SizedBox(
                height: bottomAreaHeight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 20, 10),
                  child: Row(
                    children: [
                      const Spacer(),
                      if (watch.mode == SettingModeEnum.patternSelection ||
                          watch.mode == SettingModeEnum.add ||
                          watch.mode == SettingModeEnum.delete ||
                          watch.mode == SettingModeEnum.edit ||
                          watch.mode == SettingModeEnum.group ||
                          watch.mode == SettingModeEnum.selectTime ||
                          watch.mode == SettingModeEnum.contrast ||
                          watch.mode == SettingModeEnum.shape)
                        AppButton(
                          text: '終了',
                          backgroundColor: AppColors.CL_E72418,
                          textColor: AppColors.CL_FFFFFF,
                          height: getHeightSize(50),
                          width: getWidthSize(80),
                          fontSize: 14 / scale,
                          borderRadius: 0,
                          sound: false,
                          onPressed: () {
                            switch (watch.mode) {
                              case SettingModeEnum.group:
                                if (watch.groupNumber != -1) {
                                  read.selectGroup(-1);
                                } else {
                                  read.changeMode(SettingModeEnum.group);
                                }
                                break;
                              case SettingModeEnum.selectTime:
                                read.changeMode(SettingModeEnum.selectTime);
                                break;
                              case SettingModeEnum.shape:
                                read.changeMode(SettingModeEnum.shape);
                                break;
                              default:
                                read.changeMode(watch.mode);
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildHeader(scale) {
    final watch = ref.watch(_provider);
    final read = ref.read(_provider.notifier);
    final screenWidth = MediaQuery.of(context).size.width;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          color: AppColors.CL_808080,
          height: getHeightSize(85),
          child: Row(
            children: [
              const SizedBox(width: 20),
              _buildCloseButton(context),
              const SizedBox(width: 20),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if ((watch.mode != SettingModeEnum.group &&
                            watch.mode != SettingModeEnum.selectTime &&
                            watch.mode != SettingModeEnum.patternSelection) ||
                        watch.mode == SettingModeEnum.defaultValue)
                      Row(
                        children: [
                          if (watch.mode != SettingModeEnum.shape)
                            AppButton(
                              text: 'グループ化',
                              sound: false,
                              backgroundColor: AppColors.CL_EA6088,
                              textColor: AppColors.CL_000000,
                              height: getHeightSize(50),
                              width: getWidthSize(150),
                              fontSize: 14 / scale,
                              borderRadius: 0,
                              onPressed: () {
                                read.changeMode(SettingModeEnum.group);
                              },
                            ),
                          SizedBox(width: 20 / scale),
                          if (watch.mode != SettingModeEnum.shape)
                            AppButton(
                              text: 'タイム比',
                              sound: false,
                              backgroundColor: AppColors.CL_B4C7E7,
                              textColor: AppColors.CL_000000,
                              height: getHeightSize(50),
                              width: getWidthSize(150),
                              fontSize: 14 / scale,
                              borderRadius: 0,
                              onPressed: () {
                                read.changeMode(SettingModeEnum.selectTime);
                              },
                            ),
                          SizedBox(width: 20 / scale),
                          AppButton(
                            text: '形状',
                            sound: false,
                            backgroundColor: AppColors.CL_FFFFCC,
                            textColor: AppColors.CL_000000,
                            height: getHeightSize(50),
                            width: getWidthSize(150),
                            fontSize: 14 / scale,
                            borderRadius: 0,
                            onPressed: () {
                              if (watch.mode != SettingModeEnum.shape) {
                                read.changeMode(SettingModeEnum.shape);
                              }
                            },
                          ),
                          if (watch.mode == SettingModeEnum.shape)
                            const SizedBox(width: 40),
                          if (watch.mode == SettingModeEnum.shape)
                            Row(
                              children: [
                                Transform.scale(
                                  scale: 2,
                                  child: Checkbox(
                                    checkColor: Colors.white,
                                    value: watch.settingSquare,
                                    activeColor: Colors.white,
                                    fillColor:
                                        WidgetStateProperty.resolveWith<Color>(
                                            (Set<WidgetState> states) {
                                      if (states
                                          .contains(WidgetState.selected)) {
                                        return Colors.blue;
                                      }
                                      return Colors.white;
                                    }),
                                    side: const BorderSide(color: Colors.white),
                                    onChanged: (bool? value) {
                                      setState(() {
                                        if (value!) {
                                          watch.settingSquare = value;
                                          watch.settingRound = !value;
                                        }
                                      });
                                      read.settingShape();
                                    },
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Text(
                                  'OR',
                                  style: TextStyle(
                                      fontSize: 16 / scale,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                                const SizedBox(width: 20),
                                Transform.scale(
                                  scale: 2,
                                  child: Checkbox(
                                    value: watch.settingRound,
                                    activeColor: Colors.white,
                                    fillColor:
                                        WidgetStateProperty.resolveWith<Color>(
                                            (Set<WidgetState> states) {
                                      if (states
                                          .contains(WidgetState.selected)) {
                                        return Colors.blue;
                                      }
                                      return Colors.white;
                                    }),
                                    side: const BorderSide(color: Colors.white),
                                    shape: const CircleBorder(),
                                    onChanged: (bool? value) {
                                      setState(() {
                                        if (value!) {
                                          watch.settingRound = value;
                                          watch.settingSquare = !value;
                                        }
                                      });
                                      read.settingShape();
                                    },
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    if (watch.mode == SettingModeEnum.group)
                      Row(
                        children: [
                          if (watch.groupNumber == -1 || watch.groupNumber == 1)
                            AppButton(
                              text:
                                  'グループ1:${watch.listSetting.where((item) => item.group == 1).length}個',
                              backgroundColor: AppColors.CL_CCFFFF,
                              sound: false,
                              textColor: AppColors.CL_000000,
                              height: getHeightSize(50),
                              width: getWidthSize(180),
                              fontSize: 14 / scale,
                              borderRadius: 0,
                              onPressed: () {
                                read.selectGroup(1);
                              },
                            ),
                          SizedBox(width: 20 / scale),
                          if (watch.groupNumber == -1 || watch.groupNumber == 2)
                            AppButton(
                              text:
                                  'グループ2:${watch.listSetting.where((item) => item.group == 2).length}個',
                              backgroundColor: AppColors.CL_CCFFCC,
                              textColor: AppColors.CL_000000,
                              sound: false,
                              height: getHeightSize(50),
                              width: getWidthSize(180),
                              fontSize: 14 / scale,
                              borderRadius: 0,
                              onPressed: () {
                                read.selectGroup(2);
                              },
                            ),
                          SizedBox(width: 20 / scale),
                          if (watch.groupNumber == -1 || watch.groupNumber == 3)
                            AppButton(
                              text:
                                  'グループ3:${watch.listSetting.where((item) => item.group == 3).length}個',
                              backgroundColor: AppColors.CL_FFFF33,
                              textColor: AppColors.CL_000000,
                              sound: false,
                              height: getHeightSize(50),
                              width: getWidthSize(180),
                              fontSize: 14 / scale,
                              borderRadius: 0,
                              onPressed: () {
                                read.selectGroup(3);
                              },
                            ),
                        ],
                      ),
                    if (watch.mode != SettingModeEnum.selectTime &&
                        watch.mode != SettingModeEnum.shape &&
                        watch.mode != SettingModeEnum.group &&
                        watch.mode != SettingModeEnum.patternSelection)
                      Row(
                        children: [
                          Text(
                            'ターゲットコントラスト',
                            style: TextStyle(
                              fontSize: 16 / scale,
                              fontWeight: FontWeight.bold,
                              color: AppColors.CL_FFFFFF,
                            ),
                          ),
                          const SizedBox(width: 5),
                          SizedBox(
                            width: screenWidth < 1920 ? 50 : 100,
                            height: screenWidth < 1920 ? 25 : 30,
                            child: TextField(
                              controller: read.contrastController,
                              textAlign: TextAlign.center,
                              textAlignVertical: TextAlignVertical.center,
                              enabled: watch.mode == SettingModeEnum.contrast &&
                                      watch.contrastListIndex.length == 0
                                  ? false
                                  : true,
                              decoration: const InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(),
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 5),
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
                              style: TextStyle(fontSize: 14 / scale),
                              onChanged: (value) {
                                if (value.isEmpty) {
                                  value = "0";
                                } else if (value.length > 1 &&
                                    value.startsWith("0")) {
                                  int? number = int.tryParse(value);
                                  if (number != null) {
                                    value = number.toString();
                                  }
                                }

                                read.contrastController.value =
                                    TextEditingValue(
                                  text: value,
                                  selection: TextSelection.collapsed(
                                      offset: value.length),
                                );

                                read.changeContrast(context, value);
                              },
                              onTap: () {
                                final text = read.contrastController.text;
                                read.contrastController.selection =
                                    TextSelection.collapsed(
                                        offset: text.length);
                              },
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '(0[白]~100[黒])',
                            style: TextStyle(
                              fontSize: 16 / scale,
                              fontWeight: FontWeight.bold,
                              color: AppColors.CL_FFFFFF,
                            ),
                          ),
                        ],
                      )
                    else if (watch.mode != SettingModeEnum.selectTime)
                      const Row(),
                    if (watch.mode == SettingModeEnum.selectTime)
                      Row(
                        children: [
                          Text(
                            'タイム比',
                            style: TextStyle(
                              fontSize: 18 / scale,
                              fontWeight: FontWeight.bold,
                              color: AppColors.CL_FFFFFF,
                            ),
                          ),
                          const SizedBox(width: 5),
                          SizedBox(
                            width: 100,
                            height: 30,
                            child: TextField(
                              controller: read.timeController,
                              onTap: () {
                                read.timeController.selection =
                                    TextSelection.collapsed(
                                  offset: read.timeController.text.length,
                                );
                              },
                              onChanged: (value) {
                                read.timeController.selection =
                                    TextSelection.collapsed(
                                  offset: value.length,
                                );
                              },
                              onTapOutside: (event) {
                                FocusManager.instance.primaryFocus?.unfocus();
                                read.settingTime();
                              },
                              textAlign: TextAlign.center,
                              textAlignVertical: TextAlignVertical.center,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(10),
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9.]')),
                                DecimalTextInputFormatter(decimalRange: 2),
                              ],
                              decoration: const InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(),
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 5),
                              ),
                              style: TextStyle(fontSize: 14 / scale),
                            ),
                          ),
                        ],
                      ),
                    if (watch.mode != SettingModeEnum.group)
                      Row(
                        children: [
                          /// Set contrast for one target
                          Visibility(
                            visible: watch.mode == SettingModeEnum.defaultValue,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: AppButton(
                              text: 'コントラスト設定',
                              backgroundColor: AppColors.CL_Color_1,
                              textColor: AppColors.CL_FFFFFF,
                              height: getHeightSize(50),
                              width: getWidthSize(160),
                              fontSize: 14 / scale,
                              borderRadius: 0,
                              sound: false,
                              enabled: watch.listSetting.isNotEmpty,
                              onPressed: () {
                                read.changeMode(SettingModeEnum.contrast);
                              },
                            ),
                          ),
                          SizedBox(width: 20 / scale),
                          Visibility(
                            visible: watch.mode == SettingModeEnum.defaultValue,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: AppButton(
                              text: 'パターン選択',
                              sound: false,
                              backgroundColor: AppColors.CL_D5A9CB,
                              textColor: AppColors.CL_FFFFFF,
                              height: getHeightSize(50),
                              width: getWidthSize(160),
                              fontSize: 14 / scale,
                              borderRadius: 0,
                              onPressed: () {
                                read.changeMode(
                                    SettingModeEnum.patternSelection);
                              },
                            ),
                          ),
                          SizedBox(width: 20 / scale),
                          Visibility(
                            visible: watch.mode == SettingModeEnum.defaultValue,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: AppButton(
                              text: '追加',
                              sound: false,
                              backgroundColor: AppColors.CL_32CD32,
                              textColor: AppColors.CL_FFFFFF,
                              height: getHeightSize(50),
                              width: getWidthSize(80),
                              fontSize: 14 / scale,
                              borderRadius: 0,
                              onPressed: () {
                                read.changeMode(SettingModeEnum.add);
                              },
                            ),
                          ),
                          SizedBox(width: 20 / scale),
                          Visibility(
                            visible: watch.mode == SettingModeEnum.defaultValue,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: AppButton(
                              text: '削除',
                              sound: false,
                              backgroundColor: AppColors.CL_E72418,
                              textColor: AppColors.CL_FFFFFF,
                              height: getHeightSize(50),
                              width: getWidthSize(80),
                              fontSize: 14 / scale,
                              borderRadius: 0,
                              onPressed: () {
                                read.changeMode(SettingModeEnum.delete);
                              },
                            ),
                          ),
                          SizedBox(width: 20 / scale),
                          Visibility(
                            visible: watch.mode == SettingModeEnum.defaultValue,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: AppButton(
                              text: '変更',
                              sound: false,
                              backgroundColor: AppColors.CL_1E90FF,
                              textColor: AppColors.CL_FFFFFF,
                              height: getHeightSize(50),
                              width: getWidthSize(80),
                              fontSize: 14 / scale,
                              borderRadius: 0,
                              onPressed: () {
                                read.changeMode(SettingModeEnum.edit);
                              },
                            ),
                          ),
                          SizedBox(width: 20 / scale),
                          Visibility(
                            visible:
                                watch.mode == SettingModeEnum.defaultValue ||
                                    watch.mode == SettingModeEnum.deleteAll,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: AppButton(
                              text: '全削除',
                              sound: false,
                              backgroundColor: AppColors.CL_E72418,
                              textColor: AppColors.CL_FFFFFF,
                              height: getHeightSize(50),
                              width: getWidthSize(80),
                              fontSize: 14 / scale,
                              borderRadius: 0,
                              onPressed: () {
                                read.deleteAllSetting();
                              },
                            ),
                          ),
                          SizedBox(width: 20 / scale),
                          // Visibility(
                          //   visible: watch.mode == SettingModeEnum.defaultValue || watch.mode == SettingModeEnum.deleteAll,
                          //   maintainSize: true,
                          //   maintainAnimation: true,
                          //   maintainState: true,
                          //   child: AppButton(
                          //     text: '結果削除',
                          //     sound: false,
                          //     backgroundColor: AppColors.CL_E72418,
                          //     textColor: AppColors.CL_FFFFFF,
                          //     height: getHeightSize(50),
                          //     width: getWidthSize(80),
                          //     fontSize: 14 / scale,
                          //     borderRadius: 0,
                          //     onPressed: () {
                          //       read.deleteEyeTestResult(context);
                          //     },
                          //   ),
                          // ),
                          // const SizedBox(width: 20),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(double scale) {
    final watch = ref.watch(SettingNotifier.provider);
    final read = ref.read(SettingNotifier.provider.notifier);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.black26),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'トップ画面の動画を表示',
            style: TextStyle(
              fontSize: 18 / scale,
              fontWeight: FontWeight.w500,
            ),
          ),
          Switch(
            value: watch.isTopVideoEnabled,
            onChanged: (bool isEnabled) {
              read.updateTopVideoEnabled(isEnabled);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return SizedBox(
      width: screenWidth < 1920 ? 40 : 50,
      height: screenWidth < 1920 ? 40 : 50,
      child: Stack(
        children: [
          Positioned(
            top: screenWidth < 1920 ? 5 : 10,
            left: 10,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  context.go(AppRoutePath.home);
                },
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.red,
                    size: screenWidth < 1920 ? 25 : 30,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(scale) {
    final read = ref.read(_provider.notifier);
    final watch = ref.watch(_provider);

    return Container(
      padding: const EdgeInsets.only(top: 20, left: 40, right: 40),

      /// LayoutBuilder to get the correct size of the GridView container
      child: LayoutBuilder(
        builder: (context, constraints) {
          /// Your columns and rows
          const int numCols = 49;
          const int numRows = 25;

          /// Calculate the width/height of each cell to fit the entire container
          final gridWidth = constraints.maxWidth;
          final gridHeight = constraints.maxHeight;
          final cellWidth = (gridWidth) / numCols;
          final cellHeight = (gridHeight) / (numRows + 1);
          final childAspectRatio = cellWidth / cellHeight;

          return GridView.builder(
            /// Do not scroll inside, will display the format tightly
            physics: const NeverScrollableScrollPhysics(),

            /// Let the grid fill the entire area of ​​the LayoutBuilder
            shrinkWrap: false,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: numCols,
              crossAxisSpacing: 0,
              mainAxisSpacing: 0,
              childAspectRatio: childAspectRatio,
            ),
            itemCount: numCols * numRows,
            itemBuilder: (context, index) {
              final row = index ~/ numCols;
              final column = index % numCols;
              final backgroundColor = (row == 12 || column == 24)
                  ? AppColors.CL_FFFFCC
                  : Colors.white;
              final borderWidth = 1.0 / MediaQuery.of(context).devicePixelRatio;
              final itemIndex = watch.listSetting
                  .indexWhere((item) => item.position == index);

              return GestureDetector(
                onTap: () {
                  if (watch.mode == SettingModeEnum.add) {
                    if (watch.listSetting.length >= 50) {
                      read.showDuplicateDialog(context, 'ターゲットの最大数に到達');
                    } else {
                      read.createSetting(context, index);
                    }
                  }
                  if (watch.mode == SettingModeEnum.delete) {
                    read.delete(index);
                  }
                  if (watch.mode == SettingModeEnum.edit) {
                    if (watch.isSelectIndex != -1) {
                      read.updateTarget(index);
                    }
                  }
                  if (watch.mode == SettingModeEnum.contrast) {
                    read.selectTargetContrast(index);
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    border: Border.all(
                      width: borderWidth,
                      color: AppColors.CL_808080,
                    ),
                  ),
                  child: itemIndex != -1
                      ? _buildTheTruth(read, watch, itemIndex, index,
                          watch.listSetting[itemIndex], scale)
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTheTruth(SettingNotifier read, SettingState watch, int index,
      int position, dynamic item, scale) {
    var color = AppColors.CL_333333;
    var textColor = Colors.white;
    if (watch.mode == SettingModeEnum.group) {
      switch (watch.listSetting[index].group) {
        case 1:
          color = AppColors.CL_CCFFFF;
          textColor = Colors.black;
          break;
        case 2:
          color = AppColors.CL_CCFFCC;
          textColor = Colors.black;
          break;
        case 3:
          color = AppColors.CL_FFFF33;
          textColor = Colors.black;
          break;
        default:
          color = AppColors.CL_333333;
      }
    } else {
      if (watch.mode == SettingModeEnum.contrast) {
        color = (watch.contrastListIndex.contains(index))
            ? AppColors.CL_E72418
            : AppColors.CL_333333;
      } else {
        color = (watch.isSelectIndex == index)
            ? AppColors.CL_E72418
            : AppColors.CL_333333;
      }
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(0),
        child: GestureDetector(
          onTap: () {
            if (watch.mode == SettingModeEnum.edit &&
                (watch.isSelectIndex ?? -1) == -1) {
              read.isSelectIndex(index);
            }
            if (watch.mode == SettingModeEnum.edit &&
                (watch.isSelectIndex ?? -1) != -1) {
              read.updateTarget(position);
            }
            if (watch.mode == SettingModeEnum.delete) {
              read.delete(position);
            }
            if (watch.mode == SettingModeEnum.group &&
                watch.groupNumber != -1) {
              read.updateGroupTarget(index, position);
            }
            if (watch.mode == SettingModeEnum.add) {
              read.createSetting(context, position);
            }
            if (watch.mode == SettingModeEnum.contrast) {
              read.selectTargetContrast(index);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: color.withOpacity(item.contrast / 100),
              shape: watch.settingRound! ? BoxShape.circle : BoxShape.rectangle,
            ),
            alignment: Alignment.center,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                color: textColor,
                fontSize: 14 / scale,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatternSelection() {
    final watch = ref.watch(_provider);
    final read = ref.read(_provider.notifier);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.only(top: 20, left: 100, right: 100),
        child: Row(
          children: [
            _buildPatternItem(
              'assets/icons/result_type1.png',
              watch.patternSelection == 1 ? true : false,
              () {
                read.setPatternSelection(1);
              },
            ),
            _buildPatternItem(
              'assets/icons/result_type2.png',
              watch.patternSelection == 2 ? true : false,
              () {
                read.setPatternSelection(2);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatternItem(
      String imagePath, bool isSelect, VoidCallback onTap) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                padding: isSelect ? const EdgeInsets.all(2) : EdgeInsets.zero,
                decoration: BoxDecoration(
                  border: isSelect
                      ? Border.all(color: Colors.blue, width: 5)
                      : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Image.asset(
                  imagePath,
                  width: getWidthSize(800),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                width: getWidthSize(50),
                height: getHeightSize(50),
                decoration: BoxDecoration(
                  color: isSelect ? Colors.black : Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 5,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
