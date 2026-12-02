import '../../../../core/util/result.dart';
import '../../../model/detail/job_detail_model.dart';
import '../../../model/detail/job_result_model.dart';
import '../../../model/detail/job_result_tab_model.dart';
import '../../../model/detail/job_step_list_model.dart';

abstract class JobDetailRepository {
  Future<Result<JobDetailModel>> getJobPostingDetail(int postingId);

  Future<Result<List<JobResultTabModel>>> getJobPostingStages(int postingId);

  Future<Result<JobStepListModel>> getJobPostingStageStatuses(int postingId);

  Future<Result<JobResultModel>> getJobPostingStageStatistic(
    int postingId,
    int stageId,
  );

  Future<Result<void>> setJobPostingAlarm(int postingId);

  Future<Result<void>> deleteJobPostingAlarm(int postingId);
}
