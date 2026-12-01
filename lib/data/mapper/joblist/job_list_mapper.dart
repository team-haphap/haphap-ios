import '../../model/joblist/job_list_item_model.dart';
import '../home/home_mapper.dart' show homeCardStage;
import '../../remote/dto/joblist/job_list_response_dto.dart';

/// Android `JobListMapper.kt`에 대응.
extension JobListItemDtoMapper on JobListItemDto {
  /// 홈 카드와 같은 칩 규칙(디자인: '발표' 없이 "{전형} D-n", 다음 전형이
  /// 없으면 [마감]).
  JobListItemModel toModel() {
    final chip = homeCardStage(nextStage, daysUntilNextStage);
    return JobListItemModel(
      id: id,
      imageUrl: imageUrl,
      company: companyName,
      title: title,
      category: category,
      stage: chip.stage,
      dDay: chip.dDay,
    );
  }
}

extension JobListResponseDtoMapper on JobListResponseDto {
  /// 화면설계서 '마감된 공고' — 마감 공고는 리스트 맨 아래로(그 안의 순서는
  /// 서버 정렬 그대로).
  List<JobListItemModel> toModel() {
    final items = postings.map((e) => e.toModel()).toList();
    return [
      ...items.where((e) => e.dDay != '마감'),
      ...items.where((e) => e.dDay == '마감'),
    ];
  }
}
