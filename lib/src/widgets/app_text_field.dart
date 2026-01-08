// Project: Sport Vision

import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/widgets/app_error.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.mgsErr,
    this.width,
    this.height,
    this.keyboardType,
    this.onTap,
    this.inputFormatters,
    this.textInputAction,
    this.validator,
    this.focusNode,
    this.enableInteractiveSelection,
    this.onChanged,
    this.maxLength = 255,
    this.placeholder,
    this.prefixIcon,
    this.suffixIcon,
    this.onFocus,
    this.onBlur,
    this.maxLines = 1,
    this.showMgsError = true,
    this.errorMaxLines = 1,
    this.enabled = true,
    this.radius = 25,
    this.styleTextFormField,
    this.verticalContendPadding,
    this.autoFocus,
    this.readOnly,
    this.required = false,
    this.isTrimSpace = true,
    this.contentPadding,
    this.disabledFillColor,
    this.enabledBorderSide,
    this.placeholderStyle,
    this.focusedBorderColor,
    this.bgColor,
    this.textAlign = TextAlign.start,
  });

  final TextEditingController? controller;
  final String? mgsErr;
  final double? width;
  final double? height;
  final TextInputType? keyboardType;
  final TextAlign textAlign;
  final GestureTapCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final FocusNode? focusNode;
  final bool? enableInteractiveSelection;
  final ValueChanged<String>? onChanged;
  final int maxLength;
  final String? placeholder;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final VoidCallback? onFocus;
  final VoidCallback? onBlur;
  final int maxLines;
  final bool showMgsError;
  final int errorMaxLines;
  final bool enabled;
  final double radius;
  final TextStyle? styleTextFormField;
  final double? verticalContendPadding;
  final bool? autoFocus;
  final bool? readOnly;
  final bool? required;
  final bool isTrimSpace;
  final EdgeInsets? contentPadding;
  final Color? disabledFillColor;
  final Color? enabledBorderSide;
  final TextStyle? placeholderStyle;
  final Color? focusedBorderColor;
  final Color? bgColor;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late FocusNode _focus;

  @override
  void initState() {
    _focus = FocusNode();
    _focus.addListener(_onFocusChange);
    super.initState();
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focus.hasFocus && widget.isTrimSpace && widget.controller != null) {
      final trimmedValue = widget.controller!.text.trim();
      widget.controller!.value = TextEditingValue(
        text: trimmedValue,
        selection: TextSelection.collapsed(offset: trimmedValue.length),
      );

      if (trimmedValue.endsWith('.')) {
        final formattedValue = trimmedValue.substring(0, trimmedValue.length - 1);
        widget.controller?.value = TextEditingValue(
          text: formattedValue,
          selection: TextSelection.collapsed(offset: formattedValue.length),
        );
      } else if (trimmedValue == '-' || trimmedValue == '-0') {
        widget.controller?.text = '0';
      }
    }

    setState(() {
      if (_focus.hasFocus && _focus.canRequestFocus) {
        if (widget.onFocus != null) {
          widget.onFocus?.call();
        }
      } else {
        if (widget.onBlur != null) {
          widget.onBlur?.call();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: widget.height,
          child: TextFormField(
            readOnly: widget.readOnly ?? false,
            autofocus: widget.autoFocus ?? false,
            enabled: widget.enabled,
            textAlignVertical: TextAlignVertical.center,
            textAlign: widget.textAlign,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            textInputAction: widget.textInputAction,
            controller: widget.controller,
            style: widget.styleTextFormField ??
                AppTheme.txtTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w400),
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            onTap: widget.onTap,
            onChanged: widget.onChanged,
            validator: widget.validator,
            focusNode: _focus,
            enableInteractiveSelection: widget.enableInteractiveSelection,
            cursorColor: AppColors.CL_000000,
            decoration: InputDecoration(
              hintText: widget.placeholder,
              hintStyle: widget.placeholderStyle ?? AppTheme.placeholderStyle,
              counterText: '',
              isDense: true,
              contentPadding: widget.contentPadding ?? EdgeInsets.symmetric(
                horizontal: getSize(16),
                vertical: getSize(18),
              ),
              filled: true,
              fillColor: widget.bgColor ??
                  (widget.enabled
                      ? AppColors.CL_FFFFFF
                      : widget.disabledFillColor ?? AppColors.CL_BFC0C0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.radius),
                borderSide: const BorderSide(
                  color: AppColors.CL_BFC0C0,
                  width: 2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.radius),
                borderSide: BorderSide(
                  color: widget.enabledBorderSide ?? AppColors.CL_BFC0C0,
                  width: 2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.radius),
                borderSide: BorderSide(
                  color: widget.focusedBorderColor ?? AppColors.CL_EA6088,
                  width: 3,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.radius),
                borderSide: const BorderSide(
                  color: AppColors.CL_E72418,
                  width: 1,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(widget.radius),
                borderSide: const BorderSide(
                  color: AppColors.CL_E72418,
                  width: 1,
                ),
              ),
              prefixIcon: widget.prefixIcon,
              errorText: widget.mgsErr == '' ? null : widget.mgsErr,
              errorStyle: const TextStyle(fontSize: 0, height: 0.01),
              //hide text error
            ),
          ),
        ),
        Visibility(
          visible: widget.showMgsError && (widget.mgsErr?.isNotEmpty ?? false),
          child: AppError(
            errorText: widget.mgsErr == '' ? null : widget.mgsErr,
            errorMaxLines: widget.errorMaxLines,
          ),
        ),
      ],
    );
  }
}
