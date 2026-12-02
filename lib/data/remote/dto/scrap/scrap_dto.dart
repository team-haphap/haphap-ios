import '../json_read.dart';

/// `GET /api/v1/my-page/scraps` 응답 항목. Android `ScrapListResponseDto.kt`에 대응.
class ScrapItemResponseDto {
  const ScrapItemResponseDto({
    required this.postingId,
    required this.companyName,
    required this.category,
    required this.title,
    required this.logoImageUrl,
  });

  factory ScrapItemResponseDto.fromJson(Map<String, dynamic> json) {
    return ScrapItemResponseDto(
      postingId: readInt(json['postingId']),
      companyName: readString(json['companyName']),
      category: readString(json['category']),
      title: readString(json['title']),
      logoImageUrl: readString(json['logoImageUrl']),
    );
  }

  static List<ScrapItemResponseDto> listFromJson(Map<String, dynamic> json) =>
      readObjectList(
        json['scraps'],
      ).map(ScrapItemResponseDto.fromJson).toList();

  final int postingId;
  final String companyName;
  final String category;
  final String title;
  final String logoImageUrl;
}

/// `POST|DELETE /api/v1/scraps/{postingId}` 응답.
class ScrapResponseDto {
  const ScrapResponseDto({required this.postingId, required this.isScrapped});

  factory ScrapResponseDto.fromJson(Map<String, dynamic> json) {
    return ScrapResponseDto(
      postingId: readInt(json['postingId']),
      isScrapped: readBool(json['isScrapped']),
    );
  }

  final int postingId;
  final bool isScrapped;
}
