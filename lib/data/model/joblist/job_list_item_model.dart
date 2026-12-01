/// 화면설계서 '마감된 공고' — 공고 리스트·검색 완료 화면에서 마감 공고는
/// 맨 아래로(그 안의 순서는 서버 정렬 그대로).
List<JobListItemModel> closedPostingsLast(List<JobListItemModel> items) => [
  ...items.where((e) => !e.isClosed),
  ...items.where((e) => e.isClosed),
];

/// 공고 리스트·검색 결과 카드 한 장(Android `JobItemModel.kt`에 대응).
class JobListItemModel {
  const JobListItemModel({
    required this.id,
    required this.imageUrl,
    required this.company,
    required this.title,
    required this.category,
    required this.stage,
    required this.dDay,
  });

  final int id;
  final String imageUrl;
  final String company;
  final String title;

  /// 서버가 내려준 카테고리 라벨 그대로 (Android도 String으로 그대로 표시).
  final String category;
  final String stage;
  final String dDay;

  bool get isClosed => dDay == '마감';
}
