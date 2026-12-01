import 'package:flutter/foundation.dart';

/// Android `PopularKeywordListResponseDto.kt`에 대응.
/// `GET /api/v1/search/popular-keywords` 응답(인기 실시간 검색어, 최대 10개).
class PopularKeywordListResponseDto {
  const PopularKeywordListResponseDto({required this.keywords});

  factory PopularKeywordListResponseDto.fromJson(Map<String, dynamic> json) {
    final raw = json['keywords'];
    // 목록 자체가 깨졌으면 실패로 본다 → 이전 목록 유지(4-2).
    if (raw is! List) throw const FormatException('keywords가 목록이 아님');
    final keywords = <PopularKeywordDto>[];
    {
      for (final e in raw) {
        // 한 항목이 깨져도 나머지는 보여준다.
        try {
          final dto = PopularKeywordDto.fromJson(e as Map<String, dynamic>);
          if (dto.keyword.trim().isNotEmpty) keywords.add(dto);
        } catch (error) {
          debugPrint('인기 검색어 항목 파싱 실패: $error');
        }
      }
    }
    return PopularKeywordListResponseDto(keywords: keywords);
  }

  final List<PopularKeywordDto> keywords;
}

class PopularKeywordDto {
  const PopularKeywordDto({required this.rank, required this.keyword});

  factory PopularKeywordDto.fromJson(Map<String, dynamic> json) {
    return PopularKeywordDto(
      rank: (json['rank'] as num).toInt(),
      keyword: json['keyword'] as String,
    );
  }

  final int rank;
  final String keyword;
}
