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
  List<JobListItemModel> toModel() =>
      closedPostingsLast(postings.map((e) => e.toModel()).toList());
}
