// Project: Sport Vision

import 'package:flutter/material.dart';

class AppText extends StatelessWidget {
  const AppText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.overflow,
    this.maxLines,
    this.letterSpacing = 5,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextOverflow? overflow;
  final double? letterSpacing;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final styleText = style ??
        Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w500,
            );
    return Stack(
      children: [
        Text(
          text,
          style: styleText?.copyWith(letterSpacing: letterSpacing),
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        ),
      ],
    );
  }
}
