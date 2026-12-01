import 'package:flutter/foundation.dart';

/// Android `JobListResponseDto.kt`에 대응. `GET /api/v1/postings/all` 응답.
class JobListResponseDto {
  const JobListResponseDto({required this.postings});

  factory JobListResponseDto.fromJson(Map<String, dynamic> json) {
    return JobListResponseDto(postings: _parsePostings(json['postings']));
  }

  final List<JobListItemDto> postings;
}

class JobListItemDto {
  const JobListItemDto({
    required this.id,
    required this.title,
    required this.companyName,
    required this.category,
    required this.nextStage,
    required this.daysUntilNextStage,
    required this.imageUrl,
  });

  factory JobListItemDto.fromJson(Map<String, dynamic> json) {
    return JobListItemDto(
      id: json['id'] as int,
      // 서버 명세에 null 허용 여부가 없다 — 한 건의 빈 값 때문에 목록 전체가
      // 실패하지 않도록 문자열은 빈 값으로 받는다(id만 필수).
      title: json['title'] as String? ?? '',
      companyName: json['companyName'] as String? ?? '',
      category: json['category'] as String? ?? '',
      nextStage: json['nextStage'] as String?,
      daysUntilNextStage: json['daysUntilNextStage'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
    );
  }

  final int id;
  final String title;
  final String companyName;
  final String category;
  final String? nextStage;
  final String daysUntilNextStage;
  final String imageUrl;
}

/// 공고 한 건이 깨져 있어도(id 없음, 형식 다름) 그 건만 빼고 나머지는 보여준다.
List<JobListItemDto> _parsePostings(Object? raw) {
  final list = raw is List ? raw : const [];
  final result = <JobListItemDto>[];
  for (final e in list) {
    try {
      result.add(JobListItemDto.fromJson(e as Map<String, dynamic>));
    } catch (error) {
      debugPrint('공고 한 건 파싱 실패(건너뜀): $error');
    }
  }
  return result;
}
