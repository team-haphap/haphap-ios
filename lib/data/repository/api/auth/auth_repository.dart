import '../../../../core/util/result.dart';
import '../../../model/auth/kakao_login_model.dart';

abstract class AuthRepository {
  Future<Result<KakaoLoginModel>> postKakaoLogin(String accessToken);
}
