/// Android `SearchingListResponseDto.kt`에 대응. `GET /api/v1/search/autocomplete` 응답.
class SearchingListResponseDto {
  const SearchingListResponseDto({
    required this.relatedPostings,
    required this.relatedKeywords,
  });

  factory SearchingListResponseDto.fromJson(Map<String, dynamic> json) {
    return SearchingListResponseDto(
      relatedPostings: (json['relatedPostings'] as List)
          .map((e) => AutoCompleteShortcutDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      relatedKeywords: (json['relatedKeywords'] as List)
          .map((e) => RelatedKeywordDto.fromJson(e as Map<String, dynamic>))
          .toList(),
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
      imageUrl: json['imageUrl'] as String,
      highlightRanges: (json['highlightRanges'] as List)
          .map((e) => HighlightRangeDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final int postingId;
  final String name;
  final String imageUrl;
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
      highlightRanges: (json['highlightRanges'] as List)
          .map((e) => HighlightRangeDto.fromJson(e as Map<String, dynamic>))
          .toList(),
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
