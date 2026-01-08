// Project: Sport Vision

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_vision/src/base/base_provider.dart';
import 'package:sport_vision/src/base/di/locator.dart';
import 'package:sport_vision/src/models/setting.dart';
import 'package:sport_vision/src/services/database.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/dialog.dart';

class SettingNotifier extends BaseProvider<SettingState> {
  SettingNotifier(Ref ref)
      : super(
          SettingState(
            mode: SettingModeEnum.defaultValue,
            listSetting: [],
            isSelectIndex: -1,
            groupNumber: -1,
            settingSquare: false,
            settingRound: false,
            patternSelection: 1,
            contrast: '100',
            contrastListIndex: [],
            clearSelectContrast: false,
            isTopVideoEnabled:
                SettingNotifier.loadTopVideoSettingFromDatabase(),
          ),
          ref,
        );

  static final provider = StateNotifierProvider<SettingNotifier, SettingState>(
    (ref) => SettingNotifier(ref),
  );

  final databaseHelper = locator<DatabaseHelper>();

  late TextEditingController _timeController;

  TextEditingController get timeController => _timeController;

  late TextEditingController _contrastController;

  TextEditingController get contrastController => _contrastController;

  // ✅ static: gọi được trong initializer, không phụ thuộc instance
  static bool loadTopVideoSettingFromDatabase() {
    final DatabaseHelper databaseHelper = locator<DatabaseHelper>();

    databaseHelper.db.execute('''
      CREATE TABLE IF NOT EXISTS video_setting (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        top_video_enabled INTEGER NOT NULL DEFAULT 1
      );
    ''');

    databaseHelper.db.execute('''
      INSERT OR IGNORE INTO video_setting (id, top_video_enabled)
      VALUES (1, 1);
    ''');

    final result = databaseHelper.db
        .select('SELECT top_video_enabled FROM video_setting WHERE id = 1');

    final int value =
        result.isEmpty ? 1 : (result.first['top_video_enabled'] as num).toInt();

    return value == 1;
  }

  // ✅ UI gọi hàm này khi bấm switch
  void updateTopVideoEnabled(bool isEnabled) {
    databaseHelper.db.execute(
      '''
      UPDATE video_setting
      SET top_video_enabled = ?
      WHERE id = 1
      ''',
      [isEnabled ? 1 : 0],
    );

    state = state.copyWith(isTopVideoEnabled: isEnabled);
  }

  void init() {
    _timeController = TextEditingController();
    _contrastController = TextEditingController();
    clear();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      getSetting();
      getSettingOther();
    });
  }

  @override
  void dispose() {
    _timeController.dispose();
    _contrastController.dispose();
    super.dispose();
  }

  void clear() {
    state
      ..mode = SettingModeEnum.defaultValue
      ..listSetting = []
      ..isSelectIndex = -1
      ..groupNumber = -1
      ..settingSquare = false
      ..settingRound = false
      ..patternSelection = 1
      ..clearSelectContrast = false
      ..contrastListIndex = []
      ..contrast = '100';
  }

  void getSetting() {
    final result = databaseHelper.db.select('SELECT * FROM setting');
    final setting = result.map((row) => Setting.fromMap(row)).toList();
    state = state.copyWith(listSetting: setting);
  }

  void getSettingOther() {
    final result = databaseHelper.db.select('SELECT * FROM setting_other');
    if (result.isEmpty) {
      databaseHelper.db.execute(
        '''
        INSERT INTO setting_other (time, shape, contrast, patternSelection)
        VALUES (?, ?, ?, ?)
        ''',
        [1, 0, 100, 1],
      );
      _timeController = TextEditingController(text: '1');
      _contrastController = TextEditingController(text: '100');
      state = state.copyWith(
        settingRound: true,
        settingSquare: false,
        patternSelection: 1,
      );
    } else {
      _timeController =
          TextEditingController(text: result[0]['time'].toString());
      _contrastController =
          TextEditingController(text: result[0]['contrast'].toString());
      state = state.copyWith(
          settingRound: result[0]['shape'] == 1 ? true : false,
          settingSquare: result[0]['shape'] == 0 ? true : false,
          patternSelection: result[0]['patternSelection'],
          contrast: result[0]['contrast'].toString());
    }
  }

  void changeMode(SettingModeEnum mode) {
    if (state.mode == mode) {
      _contrastController = TextEditingController(text: state.contrast);
    }
    if (mode == SettingModeEnum.contrast) {
      state = state.copyWith(contrastListIndex: []);
    }
    final newMode = state.mode == mode ? SettingModeEnum.defaultValue : mode;
    state = state.copyWith(
      mode: state.mode = newMode,
      isSelectIndex: -1,
    );
  }

  void selectGroup(int group) {
    state = state.copyWith(
      groupNumber: group,
    );
  }

  void createSetting(BuildContext context, int index) {
    if (state.listSetting.any((item) => item.position == index)) {
      showDuplicateDialog(context, '同じ箇所にターゲットは追加できません');
      return;
    }
    final setting = Setting(
      settingId: 0,
      group: 1,
      scoreIndex: 0,
      contrast: int.tryParse(state.contrast) ?? 100,
      position: index,
      createdAt: DateTime.now(),
    );
    setting.insertSetting(databaseHelper.db);
    final result = databaseHelper.db.select('SELECT * FROM setting');
    final settingList = result.map((row) => Setting.fromMap(row)).toList();
    state = state.copyWith(listSetting: settingList);
  }

  void delete(int index) {
    databaseHelper.db.execute(
      'DELETE FROM setting WHERE position = ?',
      [index],
    );
    final result = databaseHelper.db.select('SELECT * FROM setting');
    final settingList = result.map((row) => Setting.fromMap(row)).toList();
    state = state.copyWith(listSetting: settingList);
  }

  void updateTarget(int index) {
    final currentTarget = state.listSetting.firstWhere(
      (item) =>
          item.position == state.listSetting[state.isSelectIndex!].position,
    );
    if (state.listSetting.any((item) => item.position == index)) {
      final newTarget = state.listSetting.firstWhere(
        (item) => item.position == index,
      );
      databaseHelper.db.execute(
        'UPDATE setting SET position = ? WHERE setting_id = ?',
        [index, currentTarget.settingId],
      );
      databaseHelper.db.execute(
        'UPDATE setting SET position = ? WHERE setting_id = ?',
        [state.listSetting[state.isSelectIndex!].position, newTarget.settingId],
      );
      state = state.copyWith(isSelectIndex: -1);
      getSetting();
    } else {
      databaseHelper.db.execute(
        'UPDATE setting SET position = ? WHERE setting_id = ?',
        [index, currentTarget.settingId],
      );
      state = state.copyWith(isSelectIndex: -1);
      getSetting();
    }
  }

  void deleteAllSetting() {
    databaseHelper.db.execute('DELETE FROM setting');
    state = state.copyWith(listSetting: []);
  }

  // void deleteEyeTestResult(BuildContext context) {
  //   try {
  //     databaseHelper.db.execute('DELETE FROM eye_test_result');
  //   } catch (e) {
  //     showErrorGroupDialog(context, e.toString());
  //   }
  // }

  void isSelectIndex(int index) {
    if (state.isSelectIndex == index) {
      state = state.copyWith(isSelectIndex: -1);
    } else {
      state = state.copyWith(isSelectIndex: index);
    }
  }

  void isSelectContrast(int index) {
    final List currentList = List.from(state.contrastListIndex);
    if (currentList.contains(index)) {
      currentList.remove(index);
    } else {
      currentList.add(index);
    }
    state = state.copyWith(contrastListIndex: currentList);
  }

  void selectTargetContrast(int index) {
    if (state.clearSelectContrast == true) {
      state = state.copyWith(
          isSelectIndex: -1, contrastListIndex: [], clearSelectContrast: false);
    }
    if (index < 0 || index >= state.listSetting.length) {
      _contrastController = TextEditingController(text: state.contrast);
      state = state.copyWith(isSelectIndex: -1, contrastListIndex: []);
      return;
    }
    isSelectIndex(index);
    isSelectContrast(index);
    final contrast = state.listSetting[index].contrast;
    if (state.isSelectIndex == -1 || state.contrastListIndex.length == 0) {
      _contrastController = TextEditingController(text: state.contrast);
    } else {
      _contrastController = TextEditingController(text: contrast.toString());
    }
  }

  void updateGroupTarget(int index, int position) {
    final currentTarget = state.listSetting[index];
    databaseHelper.db.execute(
      'UPDATE setting SET group_index = ? WHERE position = ?',
      [
        currentTarget.group == state.groupNumber ? 0 : state.groupNumber,
        position
      ],
    );
    getSetting();
  }

  void settingTime() {
    databaseHelper.db.execute(
      'UPDATE setting_other SET time = ?',
      [_timeController.text],
    );
  }

  void settingShape() {
    databaseHelper.db.execute(
      'UPDATE setting_other SET shape = ?',
      [((state.settingSquare ?? true) ? 0 : 1)],
    );
  }

  void changeContrast(BuildContext context, String value) {
    try {
      if (state.mode == SettingModeEnum.contrast) {
        int? contrastValue = int.tryParse(_contrastController.text);
        if (contrastValue != null) {
          if (contrastValue > 100 || contrastValue <= 0) {
            _contrastController.text = '100';
          }
          if (contrastValue == 0) {
            _contrastController.text = '0';
          }
        }

        for (var idx in state.contrastListIndex) {
          if (idx >= 0 && idx < state.listSetting.length) {
            final settingId = state.listSetting[idx].settingId;
            databaseHelper.db.execute(
              'UPDATE setting SET contrast = ? WHERE setting_id = ?',
              [contrastValue == 0 ? 100 : _contrastController.text, settingId],
            );
          }
        }
        getSetting();
        state = state.copyWith(clearSelectContrast: true);
      } else {
        int? contrastValue = int.tryParse(_contrastController.text);
        state = state.copyWith(contrast: value);
        if (contrastValue != null) {
          if (contrastValue > 100 || contrastValue < 0) {
            _contrastController.text = '100';
          }
          if (contrastValue == 0) {
            _contrastController.text = '0';
          }
        }
        databaseHelper.db.execute(
          'UPDATE setting SET contrast = ?',
          [_contrastController.text],
        );
        databaseHelper.db.execute(
          'UPDATE setting_other SET contrast = ?',
          [_contrastController.text],
        );
        getSetting();
      }
    } catch (e) {
      showErrorGroupDialog(context, e.toString());
    }
  }

  void showDuplicateDialog(BuildContext context, String text) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0),
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          backgroundColor: Colors.grey,
          child: IntrinsicWidth(
            child: IntrinsicHeight(
              child: Container(
                padding: const EdgeInsets.fromLTRB(30, 10, 30, 10),
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: AppColors.CL_404040.withOpacity(0.5),
                    width: 5,
                  ),
                ),
                child: Center(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void setPatternSelection(int type) {
    databaseHelper.db.execute(
      'UPDATE setting_other SET patternSelection = ?',
      [type],
    );
    state = state.copyWith(patternSelection: type);
  }
}

class SettingState {
  SettingState({
    required this.mode,
    required this.listSetting,
    required this.isSelectIndex,
    required this.groupNumber,
    required this.settingSquare,
    required this.settingRound,
    required this.patternSelection,
    required this.contrast,
    required this.contrastListIndex,
    required this.clearSelectContrast,
    required this.isTopVideoEnabled,
  });

  SettingModeEnum mode;
  List<Setting> listSetting;
  int? isSelectIndex;
  int? groupNumber;
  bool? settingSquare;
  bool? settingRound;
  int? patternSelection;
  String contrast;
  dynamic contrastListIndex;
  bool? clearSelectContrast;
  bool isTopVideoEnabled;

  SettingState copyWith(
      {SettingModeEnum? mode,
      List<Setting>? listSetting,
      int? isSelectIndex,
      int? groupNumber,
      bool? settingSquare,
      bool? settingRound,
      int? patternSelection,
      String? contrast,
      dynamic contrastListIndex,
      bool? clearSelectContrast,
      bool? isTopVideoEnabled}) {
    return SettingState(
      mode: mode ?? this.mode,
      listSetting: listSetting ?? this.listSetting,
      isSelectIndex: isSelectIndex ?? this.isSelectIndex,
      groupNumber: groupNumber ?? this.groupNumber,
      settingSquare: settingSquare ?? this.settingSquare,
      settingRound: settingRound ?? this.settingRound,
      patternSelection: patternSelection ?? this.patternSelection,
      contrast: contrast ?? this.contrast,
      contrastListIndex: contrastListIndex ?? this.contrastListIndex,
      clearSelectContrast: clearSelectContrast ?? this.clearSelectContrast,
      isTopVideoEnabled: isTopVideoEnabled ?? this.isTopVideoEnabled,
    );
  }
}

// Define mode
enum SettingModeEnum {
  defaultValue(value: 'default'),
  add(value: 'add'),
  delete(value: 'delete'),
  edit(value: 'edit'),
  deleteAll(value: 'deleteAll'),
  group(value: 'group'),
  selectTime(value: 'selectTime'),
  shape(value: 'shape'),
  patternSelection(value: 'patternSelection'),
  contrast(value: 'contrast');

  const SettingModeEnum({required this.value});

  final String value;
}
