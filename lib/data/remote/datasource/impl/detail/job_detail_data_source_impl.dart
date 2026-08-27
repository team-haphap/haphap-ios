import '../../../../remote/service/job_detail_service.dart';
import '../../../dto/base_response.dart';
import '../../../dto/detail/job_detail_dto.dart';
import '../../../dto/detail/job_detail_stage_dto.dart';
import '../../../dto/detail/job_detail_stage_statistic_dto.dart';
import '../../../dto/detail/job_detail_stage_status_dto.dart';
import '../../api/detail/job_detail_data_source.dart';

class JobDetailDataSourceImpl implements JobDetailDataSource {
  const JobDetailDataSourceImpl(this._jobDetailService);

  final JobDetailService _jobDetailService;

  @override
  Future<BaseResponse<JobDetailDto>> getJobPostingDetail(int postingId) {
    return _jobDetailService.getJobPostingDetail(postingId);
  }

  @override
  Future<BaseResponse<JobDetailStageListDto>> getJobPostingStages(
    int postingId,
  ) {
    return _jobDetailService.getJobPostingStages(postingId);
  }

  @override
  Future<BaseResponse<JobDetailStageStatusListDto>> getJobPostingStageStatuses(
    int postingId,
  ) {
    return _jobDetailService.getJobPostingStageStatuses(postingId);
  }

  @override
  Future<BaseResponse<JobDetailStageStatisticDto>> getJobPostingStageStatistic(
    int postingId,
    int stageId,
  ) {
    return _jobDetailService.getJobPostingStageStatistic(postingId, stageId);
  }

  @override
  Future<BaseResponse<void>> setAlarms(int postingId) {
    return _jobDetailService.setAlarms(postingId);
  }

  @override
  Future<BaseResponse<void>> deleteAlarms(int postingId) {
    return _jobDetailService.deleteAlarms(postingId);
  }
}
