import 'package:flutter/foundation.dart';

/// Android `SearchResultListResponseDto.kt`에 대응. `GET /api/v1/search/postings` 응답.
class SearchResultListResponseDto {
  const SearchResultListResponseDto({
    required this.postings,
    required this.page,
    required this.size,
    required this.hasNext,
  });

  factory SearchResultListResponseDto.fromJson(Map<String, dynamic> json) {
    return SearchResultListResponseDto(
      postings: _parsePostings(json['postings']),
      page: json['page'] as int,
      size: json['size'] as int,
      hasNext: json['hasNext'] as bool,
    );
  }

  final List<SearchResultItemDto> postings;
  final int page;
  final int size;
  final bool hasNext;
}

class SearchResultItemDto {
  const SearchResultItemDto({
    required this.postingId,
    required this.companyName,
    required this.title,
    required this.categoryName,
    required this.nextStage,
    required this.imageUrl,
    required this.dDay,
  });

  factory SearchResultItemDto.fromJson(Map<String, dynamic> json) {
    return SearchResultItemDto(
      postingId: json['postingId'] as int,
      // 한 건의 빈 값 때문에 결과 전체가 실패하지 않게(공고 리스트와 같음).
      companyName: json['companyName'] as String? ?? '',
      title: json['title'] as String? ?? '',
      categoryName: json['categoryName'] as String? ?? '',
      nextStage: json['nextStage'] as String?,
      imageUrl: json['imageUrl'] as String? ?? '',
      dDay: json['dDay'] as String? ?? '',
    );
  }

  final int postingId;
  final String companyName;
  final String title;
  final String categoryName;
  final String? nextStage;
  final String imageUrl;
  final String dDay;
}

/// 공고 한 건이 깨져 있어도(id 없음, 형식 다름) 그 건만 빼고 나머지는 보여준다.
List<SearchResultItemDto> _parsePostings(Object? raw) {
  // 목록 자체가 없거나 형식이 다르면 '0건'이 아니라 실패로 본다
  // (0건으로 보이면 빈 화면이 뜨고 집계까지 된다).
  if (raw is! List) throw const FormatException('postings가 목록이 아님');
  final list = raw;
  final result = <SearchResultItemDto>[];
  for (final e in list) {
    try {
      result.add(SearchResultItemDto.fromJson(e as Map<String, dynamic>));
    } catch (error) {
      debugPrint('공고 한 건 파싱 실패(건너뜀): $error');
    }
  }
  // 받은 항목이 전부 깨졌으면 '0건'이 아니라 실패로 본다(빈 화면·집계 방지).
  if (list.isNotEmpty && result.isEmpty) {
    throw const FormatException('postings 항목이 모두 깨짐');
  }
  return result;
}
