import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../mapper/joblist/job_list_mapper.dart';
import '../../../model/joblist/job_list_item_model.dart';
import '../../../remote/datasource/api/joblist/job_list_data_source.dart';
import '../../api/joblist/job_list_repository.dart';

class JobListRepositoryImpl implements JobListRepository {
  const JobListRepositoryImpl(this._dataSource);

  final JobListDataSource _dataSource;

  @override
  Future<Result<List<JobListItemModel>>> getJobList(List<String>? category) {
    return runCatchingAsync(() async {
      final response = await _dataSource.getJobList(category);
      return response.checkData().toModel();
    });
  }
}
