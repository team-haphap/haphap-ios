import '../../../dto/base_response.dart';
import '../../../dto/joblist/job_list_response_dto.dart';

abstract class JobListDataSource {
  Future<BaseResponse<JobListResponseDto>> getJobList(List<String>? category);
}
