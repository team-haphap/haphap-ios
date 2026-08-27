import '../../../core/extensions/date_time_ext.dart';
import '../../../presentation/jobdetail/type/job_step_report_type.dart';
import '../../../presentation/jobdetail/type/job_step_status.dart';
import '../../model/detail/job_detail_model.dart';
import '../../model/detail/job_participant_model.dart';
import '../../model/detail/job_result_model.dart';
import '../../model/detail/job_result_tab_model.dart';
import '../../model/detail/job_step_model.dart';
import '../../model/detail/job_step_report_model.dart';
import '../../model/detail/job_title_model.dart';
import '../../remote/dto/detail/job_detail_dto.dart';
import '../../remote/dto/detail/job_detail_stage_dto.dart';
import '../../remote/dto/detail/job_detail_stage_statistic_dto.dart';
import '../../remote/dto/detail/job_detail_stage_status_dto.dart';

/// Android `JobDetailMapper.kt`에 대응.
extension JobDetailDtoMapper on JobDetailDto {
  JobDetailModel toModel() {
    return JobDetailModel(
      titleInfo: toTitleModel(),
      bannerImageUrl: companyImageUrl,
      participant: toParticipantModel(),
      reports: toStepReportModels(),
      alarmEnabled: alarmEnabled,
    );
  }

  JobTitleModel toTitleModel() {
    return JobTitleModel(
      companyName: companyName,
      postingTitle: postingTitle,
      keywords: [category, location, position],
      currentState: currentState,
    );
  }

  JobParticipantModel toParticipantModel() {
    return JobParticipantModel(
      registeredCount: summary.registeredCount,
      profileImages: summary.profileImages.map((e) => e.profileImageUrl).toList(),
      additionalParticipantCount: summary.additionalParticipantCount,
    );
  }

  List<JobStepReportModel> toStepReportModels() {
    return registrations
        .map(
          (dto) => JobStepReportModel(
            id: dto.registrationId,
            time: dto.feedCreatedAt.toTimeFormat(),
            nickName: dto.nickName,
            result: jobStepReportTypeFromApi(dto.registrationResult),
            stage: dto.stage,
          ),
        )
        .toList();
  }
}

extension JobDetailStageListDtoMapper on JobDetailStageListDto {
  List<JobResultTabModel> toResultTabModels() {
    final sorted = [...stages]..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return sorted
        .map((dto) => JobResultTabModel(stageId: dto.stageId, stageName: dto.stageName))
        .toList();
  }
}

extension JobDetailStageStatusListDtoMapper on JobDetailStageStatusListDto {
  List<JobStepModel> toJobStepModels() {
    return stages
        .map(
          (dto) => JobStepModel(
            stageId: dto.stageId,
            number: dto.orderIndex,
            stageName: dto.stageName,
            status: jobStepStatusFromApi(dto.status),
          ),
        )
        .toList();
  }
}

extension JobDetailStageStatisticDtoMapper on JobDetailStageStatisticDto {
  JobResultModel toModel() {
    return JobResultModel(
      passCount: passCount,
      failCount: failCount,
      pendingCount: pendingCount,
    );
  }
}
