import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../remote/service/view_count_service.dart';
import '../../api/viewcount/view_count_repository.dart';

class ViewCountRepositoryImpl implements ViewCountRepository {
  const ViewCountRepositoryImpl(this._viewCountService);

  final ViewCountService _viewCountService;

  @override
  Future<Result<void>> patchViewCount(int postingId) {
    return runCatchingAsync(() async {
      await _viewCountService.patchViewCount(postingId);
    });
  }

  @override
  Future<Result<void>> patchRecordView(int postingId) {
    return runCatchingAsync(() async {
      await _viewCountService.patchRecordView(postingId);
    });
  }
}
