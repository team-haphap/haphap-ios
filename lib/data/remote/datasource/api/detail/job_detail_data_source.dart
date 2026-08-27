import '../../../dto/base_response.dart';
import '../../../dto/detail/job_detail_dto.dart';
import '../../../dto/detail/job_detail_stage_dto.dart';
import '../../../dto/detail/job_detail_stage_statistic_dto.dart';
import '../../../dto/detail/job_detail_stage_status_dto.dart';

abstract class JobDetailDataSource {
  Future<BaseResponse<JobDetailDto>> getJobPostingDetail(int postingId);

  Future<BaseResponse<JobDetailStageListDto>> getJobPostingStages(
    int postingId,
  );

  Future<BaseResponse<JobDetailStageStatusListDto>> getJobPostingStageStatuses(
    int postingId,
  );

  Future<BaseResponse<JobDetailStageStatisticDto>> getJobPostingStageStatistic(
    int postingId,
    int stageId,
  );

  Future<BaseResponse<void>> setAlarms(int postingId);

  Future<BaseResponse<void>> deleteAlarms(int postingId);
}
