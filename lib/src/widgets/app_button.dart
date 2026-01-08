import 'package:sport_vision/src/theme/theme.dart';
import 'package:sport_vision/src/utils/responsive.dart';
import 'package:sport_vision/src/widgets/app_text.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' hide BoxDecoration, BoxShadow;

class AppButton extends StatelessWidget {
  const AppButton({
    required this.text,
    super.key,
    this.onPressed,
    this.width,
    this.height,
    this.fontSize,
    this.borderColor = AppColors.CL_Color_6,
    this.borderWidth = 1,
    this.borderRadius = 38,
    this.titleLetterSpacing = 5,
    this.backgroundColor,
    this.textAlign,
    this.textColor,
    this.enabled = true,
    this.sound = true,
  });

  final String text;
  final VoidCallback? onPressed;
  final double? width;
  final double? height;
  final double? fontSize;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;
  final double? titleLetterSpacing;
  final Color? backgroundColor;
  final Color? textColor;
  final TextAlign? textAlign;
  final bool enabled;
  final bool sound;

  static final _clickSound = AssetSource('sounds/clickkeyboard.mp3');

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      height: height ?? getSize(80),
      width: width,
      decoration: BoxDecoration(
        color: enabled
            ? (backgroundColor ?? AppColors.CL_EA6088)
            : (backgroundColor ?? AppColors.CL_EA6088).withOpacity(0.5),
        borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
        border: Border.all(
          color: borderColor ?? AppColors.CL_BFC0C0,
          width: borderWidth,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled
              ? () async {
            if (sound) {
              final player = AudioPlayer();
              await player.play(_clickSound);
            }
            if (onPressed != null) onPressed!();
          }
              : null,
          child: Padding(
            padding: width != null
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: 10),
            child: Center(
              child: AppText(
                text,
                style: AppTheme.txtTheme.titleSmall?.copyWith(
                  fontSize: fontSize ?? getSize(24),
                  color: enabled
                      ? (textColor ?? AppColors.CL_FFFFFF)
                      : (textColor ?? AppColors.CL_FFFFFF).withOpacity(0.5),
                  fontWeight: FontWeight.w500,
                  letterSpacing: titleLetterSpacing,
                ),
                textAlign: textAlign ?? TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
