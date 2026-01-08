// Project: Sport Vision

import 'dart:collection';

import 'package:sport_vision/src/base/base_provider.dart';
import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UtilsNotifier extends BaseProvider<UtilsState> {
  UtilsNotifier(Ref ref)
      : super(
          UtilsState(
            modal: HashMap(),
            loading: null,
          ),
          ref,
        );

  static final provider = StateNotifierProvider<UtilsNotifier, UtilsState>(
    (ref) => UtilsNotifier(ref),
  );

  // Modal, Loading, Dialog
  @override
  void showLoading() {
    state.loading = Positioned(
      child: PopScope(
        canPop: false,
        child: FractionallySizedBox(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            color: AppColors.CL_404040.withOpacity(0.5),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                    maxWidth: getSize(50), maxHeight: getSize(50)),
                child: const CircularProgressIndicator(
                  color: AppColors.CL_EA6088,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    state = state.copyWith(loading: state.loading);
  }

  @override
  void closeLoading() {
    if (state.loading != null) {
      state = state.copyWith(loading: null);
    }
  }

  void close(dynamic id) {
    if (state.modal.containsKey(id)) {
      state.modal.remove(id);
      state = state.copyWith(modal: state.modal);
    }
  }
}

class UtilsState {
  UtilsState({required this.modal, required this.loading});

  HashMap<dynamic, Widget> modal;
  Widget? loading;

  UtilsState copyWith({HashMap<dynamic, Widget>? modal, Widget? loading}) {
    return UtilsState(
      modal: modal ?? this.modal,
      loading: loading,
    );
  }
}
