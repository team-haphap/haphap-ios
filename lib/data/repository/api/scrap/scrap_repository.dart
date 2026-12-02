import '../../../../core/util/result.dart';
import '../../../model/scrap/scrap_model.dart';

abstract class ScrapRepository {
  Future<Result<List<ScrapModel>>> getScraps();

  /// 결과는 서버가 알려준 찜 상태(true).
  Future<Result<bool>> postScrap(int postingId);

  /// 결과는 서버가 알려준 찜 상태(false).
  Future<Result<bool>> deleteScrap(int postingId);
}
