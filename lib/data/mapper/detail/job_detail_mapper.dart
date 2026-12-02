import '../../../core/extensions/date_time_ext.dart';
import '../../../presentation/jobdetail/type/job_step_report_type.dart';
import '../../../presentation/jobdetail/type/job_step_status.dart';
import '../../model/detail/job_detail_model.dart';
import '../../model/detail/job_participant_model.dart';
import '../../model/detail/job_result_model.dart';
import '../../model/detail/job_result_tab_model.dart';
import '../../model/detail/job_step_list_model.dart';
import '../../model/detail/job_step_model.dart';
import '../../model/detail/job_step_report_model.dart';
import '../../model/detail/job_title_model.dart';
import '../../remote/dto/detail/job_detail_dto.dart';
import '../../remote/dto/detail/job_detail_stage_dto.dart';
import '../../remote/dto/detail/job_detail_stage_statistic_dto.dart';
import '../../remote/dto/detail/job_detail_stage_status_dto.dart';

/// 실시간 전형 제보 최대 개수(화면설계서 7-1).
const maxStepReportCount = 15;

/// Android `JobDetailMapper.kt`에 대응.
extension JobDetailDtoMapper on JobDetailDto {
  JobDetailModel toModel() {
    return JobDetailModel(
      titleInfo: toTitleModel(),
      bannerImageUrl: companyImageUrl,
      participant: toParticipantModel(),
      reports: toStepReportModels(),
      alarmEnabled: alarmEnabled,
      isScrapped: isScrapped,
    );
  }

  JobTitleModel toTitleModel() {
    return JobTitleModel(
      companyName: companyName,
      postingTitle: postingTitle,
      // 있는 정보만 보여준다(화면설계서).
      keywords: [
        category,
        location,
        position,
      ].where((e) => e.trim().isNotEmpty).toList(),
      currentState: currentState,
    );
  }

  JobParticipantModel toParticipantModel() {
    return JobParticipantModel(
      registeredCount: summary.registeredCount,
      profileImages: summary.profileImages
          .map((e) => e.profileImageUrl)
          .toList(),
      additionalParticipantCount: summary.additionalParticipantCount,
    );
  }

  /// 실시간 전형 제보 — 화면설계서: 오늘 등록된 제보만(날짜가 바뀌면 소멸),
  /// 최대 15개. 결과 값이 낯선 항목은 건너뛴다.
  List<JobStepReportModel> toStepReportModels({DateTime? now}) {
    final today = now ?? DateTime.now();
    final result = <JobStepReportModel>[];
    for (final dto in registrations) {
      final createdAt = DateTime.tryParse(dto.feedCreatedAt);
      if (createdAt == null ||
          createdAt.year != today.year ||
          createdAt.month != today.month ||
          createdAt.day != today.day) {
        continue;
      }
      final JobStepReportType type;
      try {
        type = jobStepReportTypeFromApi(dto.registrationResult);
      } catch (_) {
        continue;
      }
      result.add(
        JobStepReportModel(
          id: dto.registrationId,
          time: dto.feedCreatedAt.toTimeFormat(),
          nickName: dto.nickName,
          result: type,
          stage: dto.stage,
        ),
      );
      if (result.length == maxStepReportCount) break;
    }
    return result;
  }
}

extension JobDetailStageListDtoMapper on JobDetailStageListDto {
  List<JobResultTabModel> toResultTabModels() {
    final sorted = [...stages]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return sorted
        .map(
          (dto) =>
              JobResultTabModel(stageId: dto.stageId, stageName: dto.stageName),
        )
        .toList();
  }
}

extension JobDetailStageStatusListDtoMapper on JobDetailStageStatusListDto {
  JobStepListModel toJobStepListModel() {
    final sorted = [...stages]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    final steps = <JobStepModel>[];
    for (final dto in sorted) {
      final JobStepStatus status;
      try {
        status = jobStepStatusFromApi(dto.status);
      } catch (_) {
        // 모르는 상태는 '대기'로 보여준다(단계 자체는 빠지지 않게).
        steps.add(
          JobStepModel(
            stageId: dto.stageId,
            number: steps.length + 1,
            stageName: dto.stageName,
            status: JobStepStatus.upcoming,
          ),
        );
        continue;
      }
      steps.add(
        JobStepModel(
          stageId: dto.stageId,
          // 순번은 1부터 차례로(서버 순서 값이 비어 있어도 1~N).
          number: steps.length + 1,
          stageName: dto.stageName,
          status: status,
        ),
      );
    }
    return JobStepListModel(
      steps: steps,
      defaultSelectedStageId: defaultSelectedStageId,
    );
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
