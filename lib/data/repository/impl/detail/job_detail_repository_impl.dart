import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../mapper/detail/job_detail_mapper.dart';
import '../../../model/detail/job_detail_model.dart';
import '../../../model/detail/job_result_model.dart';
import '../../../model/detail/job_result_tab_model.dart';
import '../../../model/detail/job_step_model.dart';
import '../../../remote/datasource/api/detail/job_detail_data_source.dart';
import '../../api/detail/job_detail_repository.dart';

class JobDetailRepositoryImpl implements JobDetailRepository {
  const JobDetailRepositoryImpl(this._dataSource);

  final JobDetailDataSource _dataSource;

  @override
  Future<Result<JobDetailModel>> getJobPostingDetail(int postingId) {
    return runCatchingAsync(() async {
      final response = await _dataSource.getJobPostingDetail(postingId);
      return response.checkData().toModel();
    });
  }

  @override
  Future<Result<List<JobResultTabModel>>> getJobPostingStages(int postingId) {
    return runCatchingAsync(() async {
      final response = await _dataSource.getJobPostingStages(postingId);
      return response.checkData().toResultTabModels();
    });
  }

  @override
  Future<Result<List<JobStepModel>>> getJobPostingStageStatuses(
    int postingId,
  ) {
    return runCatchingAsync(() async {
      final response = await _dataSource.getJobPostingStageStatuses(postingId);
      return response.checkData().toJobStepModels();
    });
  }

  @override
  Future<Result<JobResultModel>> getJobPostingStageStatistic(
    int postingId,
    int stageId,
  ) {
    return runCatchingAsync(() async {
      final response = await _dataSource.getJobPostingStageStatistic(
        postingId,
        stageId,
      );
      return response.checkData().toModel();
    });
  }

  @override
  Future<Result<void>> setJobPostingAlarm(int postingId) {
    return runCatchingAsync(() async {
      await _dataSource.setAlarms(postingId);
    });
  }

  @override
  Future<Result<void>> deleteJobPostingAlarm(int postingId) {
    return runCatchingAsync(() async {
      await _dataSource.deleteAlarms(postingId);
    });
  }
}
