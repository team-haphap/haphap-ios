import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/model/search/range_model.dart';

/// 검색어와 일치하는 구간만 primary500으로 강조한다.
/// 여러 구간을 모두 강조하고, 글자 범위를 벗어난 구간은 무시한다.
class HighlightedText extends StatelessWidget {
  const HighlightedText({
    super.key,
    required this.text,
    required this.highlights,
    required this.style,
    required this.baseColor,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final List<RangeModel> highlights;
  final TextStyle style;
  final Color baseColor;
  final int? maxLines;
  final TextOverflow? overflow;

  /// 올바른 구간만 골라 정렬하고 겹치는 구간은 합친다.
  static List<RangeModel> normalize(List<RangeModel> ranges, int length) {
    final valid = [
      for (final r in ranges)
        if (r.start >= 0 && r.start < r.end && r.end <= length) r,
    ]..sort((a, b) => a.start.compareTo(b.start));
    final merged = <RangeModel>[];
    for (final r in valid) {
      if (merged.isNotEmpty && r.start <= merged.last.end) {
        final last = merged.removeLast();
        merged.add(
          RangeModel(
            start: last.start,
            end: r.end > last.end ? r.end : last.end,
          ),
        );
      } else {
        merged.add(r);
      }
    }
    return merged;
  }

  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final r in normalize(highlights, text.length)) {
      if (r.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, r.start)));
      }
      spans.add(
        TextSpan(
          text: text.substring(r.start, r.end),
          style: style.copyWith(color: AppColors.primary500),
        ),
      );
      cursor = r.end;
    }
    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));

    return Text.rich(
      TextSpan(
        style: style.copyWith(color: baseColor),
        children: spans,
      ),
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }
}
