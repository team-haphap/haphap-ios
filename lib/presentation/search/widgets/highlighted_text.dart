import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/model/search/range_model.dart';

/// 검색어와 일치하는 구간만 primary500으로 강조한다.
class HighlightedText extends StatelessWidget {
  const HighlightedText({
    super.key,
    required this.text,
    required this.highlightLength,
    required this.style,
    required this.baseColor,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final RangeModel highlightLength;
  final TextStyle style;
  final Color baseColor;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final start = highlightLength.start.clamp(0, text.length);
    final end = highlightLength.end.clamp(start, text.length);

    return Text.rich(
      TextSpan(
        style: style.copyWith(color: baseColor),
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: text.substring(start, end),
            style: style.copyWith(color: AppColors.primary500),
          ),
          TextSpan(text: text.substring(end)),
        ],
      ),
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }
}
