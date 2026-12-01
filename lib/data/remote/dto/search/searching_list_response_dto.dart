import 'package:flutter/foundation.dart';

/// Android `SearchingListResponseDto.kt`에 대응. `GET /api/v1/search/autocomplete` 응답.
class SearchingListResponseDto {
  const SearchingListResponseDto({
    required this.relatedPostings,
    required this.relatedKeywords,
  });

  factory SearchingListResponseDto.fromJson(Map<String, dynamic> json) {
    return SearchingListResponseDto(
      relatedPostings: _parseEach(
        json['relatedPostings'],
        AutoCompleteShortcutDto.fromJson,
      ),
      relatedKeywords: _parseEach(
        json['relatedKeywords'],
        RelatedKeywordDto.fromJson,
      ),
    );
  }

  final List<AutoCompleteShortcutDto> relatedPostings;
  final List<RelatedKeywordDto> relatedKeywords;
}

class AutoCompleteShortcutDto {
  const AutoCompleteShortcutDto({
    required this.postingId,
    required this.name,
    required this.imageUrl,
    required this.highlightRanges,
  });

  factory AutoCompleteShortcutDto.fromJson(Map<String, dynamic> json) {
    return AutoCompleteShortcutDto(
      postingId: json['postingId'] as int,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String?,
      highlightRanges: _parseEach(
        json['highlightRanges'],
        HighlightRangeDto.fromJson,
      ),
    );
  }

  final int postingId;
  final String name;

  /// 기업 로고가 등록되지 않았으면 null.
  final String? imageUrl;
  final List<HighlightRangeDto> highlightRanges;
}

class RelatedKeywordDto {
  const RelatedKeywordDto({
    required this.keywordId,
    required this.name,
    required this.highlightRanges,
  });

  factory RelatedKeywordDto.fromJson(Map<String, dynamic> json) {
    return RelatedKeywordDto(
      keywordId: json['keywordId'] as int,
      name: json['name'] as String,
      highlightRanges: _parseEach(
        json['highlightRanges'],
        HighlightRangeDto.fromJson,
      ),
    );
  }

  final int keywordId;
  final String name;
  final List<HighlightRangeDto> highlightRanges;
}

class HighlightRangeDto {
  const HighlightRangeDto({required this.start, required this.end});

  factory HighlightRangeDto.fromJson(Map<String, dynamic> json) {
    return HighlightRangeDto(
      start: json['start'] as int,
      end: json['end'] as int,
    );
  }

  final int start;
  final int end;
}

/// 목록의 각 항목을 따로 파싱한다 — 한 항목이 깨져도 나머지는 보여준다.
List<T> _parseEach<T>(Object? raw, T Function(Map<String, dynamic>) parse) {
  if (raw is! List) throw const FormatException('자동완성 목록 형식이 다름');
  final out = <T>[];
  for (final e in raw) {
    try {
      out.add(parse(e as Map<String, dynamic>));
    } catch (error) {
      debugPrint('자동완성 항목 파싱 실패: $error');
    }
  }
  return out;
}
