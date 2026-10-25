import 'package:flutter/widgets.dart';

/// Android `StringExt.kt`에 대응.
extension GraphemeLength on String {
  /// 사람이 보는 글자(grapheme cluster) 단위로 길이를 센다.
  ///
  /// [String.length]는 UTF-16 코드 유닛 개수를 세기 때문에 이모지 하나가 2개
  /// 이상으로 세어지는 반면, 이 getter는 "😀", "👍🏻", "👨‍👩‍👧" 같은 이모지도
  /// 1글자로 센다.
  int get graphemeLength => characters.length;
}
