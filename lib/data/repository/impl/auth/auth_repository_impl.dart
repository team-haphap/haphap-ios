import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../local/datasource/api/local_token_data_source.dart';
import '../../../mapper/auth/auth_mapper.dart';
import '../../../model/auth/kakao_login_model.dart';
import '../../../remote/datasource/api/auth/auth_data_source.dart';
import '../../../remote/dto/auth/apple_login_request_dto.dart';
import '../../../remote/dto/auth/kakao_login_request_dto.dart';
import '../../api/auth/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._authDataSource, this._localTokenDataSource);

  final AuthDataSource _authDataSource;
  final LocalTokenDataSource _localTokenDataSource;

  @override
  Future<Result<KakaoLoginModel>> postKakaoLogin(String accessToken) {
    return runCatchingAsync(() async {
      final response = await _authDataSource.postKakaoLogin(
        KakaoLoginRequestDto(accessToken),
      );
      final dto = response.checkData();

      await _localTokenDataSource.setAccessToken(dto.accessToken);
      await _localTokenDataSource.setRefreshToken(dto.refreshToken);

      return dto.toModel();
    });
  }

  @override
  Future<Result<KakaoLoginModel>> postAppleLogin({
    required String identityToken,
    required String authorizationCode,
    String? name,
  }) {
    return runCatchingAsync(() async {
      final response = await _authDataSource.postAppleLogin(
        AppleLoginRequestDto(
          identityToken: identityToken,
          authorizationCode: authorizationCode,
          name: name,
        ),
      );
      final dto = response.checkData();

      await _localTokenDataSource.setAccessToken(dto.accessToken);
      await _localTokenDataSource.setRefreshToken(dto.refreshToken);

      return dto.toModel();
    });
  }
}
