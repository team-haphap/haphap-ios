import '../../../../remote/service/job_list_service.dart';
import '../../../dto/base_response.dart';
import '../../../dto/joblist/job_list_response_dto.dart';
import '../../api/joblist/job_list_data_source.dart';

class JobListDataSourceImpl implements JobListDataSource {
  const JobListDataSourceImpl(this._jobListService);

  final JobListService _jobListService;

  @override
  Future<BaseResponse<JobListResponseDto>> getJobList(
    List<String>? category,
  ) {
    return _jobListService.getJobList(category);
  }
}
