import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../mapper/scrap/scrap_mapper.dart';
import '../../../model/scrap/scrap_model.dart';
import '../../../remote/datasource/api/scrap/scrap_data_source.dart';
import '../../api/scrap/scrap_repository.dart';

class ScrapRepositoryImpl implements ScrapRepository {
  const ScrapRepositoryImpl(this._dataSource);

  final ScrapDataSource _dataSource;

  @override
  Future<Result<List<ScrapModel>>> getScraps() => runCatchingAsync(() async {
    final response = await _dataSource.getScraps();
    return response.checkData().map((dto) => dto.toModel()).toList();
  });

  @override
  Future<Result<bool>> postScrap(int postingId) => runCatchingAsync(() async {
    final response = await _dataSource.postScrap(postingId);
    return response.checkData().isScrapped;
  });

  @override
  Future<Result<bool>> deleteScrap(int postingId) => runCatchingAsync(() async {
    final response = await _dataSource.deleteScrap(postingId);
    return response.checkData().isScrapped;
  });
}
