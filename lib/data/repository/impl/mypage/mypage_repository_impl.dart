import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../mapper/mypage/mypage_mapper.dart';
import '../../../model/mypage/mypage_model.dart';
import '../../../remote/datasource/api/mypage/mypage_data_source.dart';
import '../../api/mypage/mypage_repository.dart';

class MyPageRepositoryImpl implements MyPageRepository {
  const MyPageRepositoryImpl(this._dataSource);

  final MyPageDataSource _dataSource;

  @override
  Future<Result<MyPageModel>> getMyPage() {
    return runCatchingAsync(() async {
      final response = await _dataSource.getMyPage();
      final dto = response.checkData();
      return dto.toModel();
    });
  }
}
