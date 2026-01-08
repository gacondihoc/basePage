// Project: Sport Vision


import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/widgets/app_text.dart';
import 'package:flutter/material.dart';

class AppError extends StatefulWidget {
  const AppError({
    super.key,
    this.errorText,
    this.errorMaxLines,
  });

  final String? errorText;
  final int? errorMaxLines;

  @override
  State<AppError> createState() => _AppErrorState();
}

class _AppErrorState extends State<AppError>
    with SingleTickerProviderStateMixin {
  static const Widget empty = SizedBox();
  late AnimationController _controller;
  final Duration _kTransitionDuration = const Duration(milliseconds: 200);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: _kTransitionDuration,
      vsync: this,
    );
    if (widget.errorText != null) {
      _controller.value = 1.0;
    }
    _controller.addListener(() {
      setState(() {
        // NOP
      });
    });
  }

  @override
  void didUpdateWidget(AppError old) {
    super.didUpdateWidget(old);

    final String? newErrorText = widget.errorText;
    final String? oldErrorText = old.errorText;

    final bool errorTextStateChanged =
        (newErrorText != null) != (oldErrorText != null);

    if (errorTextStateChanged) {
      if (newErrorText != null) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildError() {
    assert(widget.errorText != null);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Opacity(
        opacity: _controller.value,
        child: FractionalTranslation(
          translation: Tween<Offset>(
            begin: const Offset(0.0, -0.25),
            end: Offset.zero,
          ).evaluate(_controller.view),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AppText(
              widget.errorText!,
              style: AppTheme.errorStyle,
              textAlign: TextAlign.left,
              overflow: TextOverflow.ellipsis,
              maxLines: widget.errorMaxLines,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.errorText != null) {
      return Padding(
        padding: EdgeInsets.zero,
        child: _buildError(),
      );
    } else {
      return empty;
    }
  }
}
