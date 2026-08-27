import '../../../../core/util/result.dart';
import '../../../model/joblist/job_list_item_model.dart';

abstract class JobListRepository {
  /// [category]가 null이면 전체 카테고리를 의미한다.
  Future<Result<List<JobListItemModel>>> getJobList(List<String>? category);
}
