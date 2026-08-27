import '../../../../core/util/result.dart';
import '../../../model/mypage/mypage_model.dart';

abstract class MyPageRepository {
  Future<Result<MyPageModel>> getMyPage();
}
