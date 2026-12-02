import 'package:flutter/foundation.dart';

/// 목록 응답에서 깨진 항목만 빼고 나머지를 읽는다. 목록이 아예 없으면 빈 목록.
List<T> parseEachOrSkip<T>(
  Object? raw,
  T Function(Map<String, dynamic>) parse,
) {
  if (raw is! List) return [];
  final result = <T>[];
  for (final e in raw) {
    try {
      result.add(parse(e as Map<String, dynamic>));
    } catch (error) {
      debugPrint('목록 항목 파싱 실패(건너뜀): $error');
    }
  }
  return result;
}
