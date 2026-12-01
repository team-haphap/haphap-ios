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
      postings: ((json['postings'] as List?) ?? const [])
          .map((e) => SearchResultItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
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
