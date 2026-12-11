import 'package:flutter/material.dart';

import '../../core/constant/app_color.dart';

class TextWidget extends StatelessWidget {
  final String title;

  final Color textColor;
  final double fontSize;
  final FontWeight fontWeight;

  final TextDecoration? textDecoration;
  final Color? underLineColor;

  final TextAlign textAlign;
  final TextOverflow overflow;
  final int? maxLines;

  final double? height;
  final double? letterSpacing;
  final String? fontFamily;

  const TextWidget({
    super.key,
    required this.title,

    this.textColor = AppColors.textPrimary,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w500,

    this.textDecoration,
    this.underLineColor,

    this.textAlign = TextAlign.center,
    this.overflow = TextOverflow.clip,
    this.maxLines,

    this.height,
    this.letterSpacing,
    this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: textAlign,
      overflow: overflow,
      maxLines: maxLines,
      softWrap: true,

      style: TextStyle(
        color: textColor,
        fontSize: fontSize,
        fontWeight: fontWeight,

        fontFamily: fontFamily,
        height: height,
        letterSpacing: letterSpacing,

        decoration: textDecoration,
        decorationColor: underLineColor,
      ),
    );
  }
}
