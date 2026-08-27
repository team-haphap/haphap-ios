import '../../../domain/entity/home/job_category.dart';
import '../../model/joblist/job_list_item_model.dart';
import '../../remote/dto/joblist/job_list_response_dto.dart';

/// Android `JobListMapper.kt`에 대응.
extension JobListItemDtoMapper on JobListItemDto {
  JobListItemModel toModel() => JobListItemModel(
    id: id,
    imageUrl: imageUrl,
    company: companyName,
    title: title,
    category: JobCategory.fromLabel(category),
    stage: nextStage ?? '',
    dDay: daysUntilNextStage,
  );
}

extension JobListResponseDtoMapper on JobListResponseDto {
  List<JobListItemModel> toModel() =>
      postings.map((e) => e.toModel()).toList();
}
