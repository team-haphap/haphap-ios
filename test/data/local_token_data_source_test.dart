import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haphap_ios/data/local/datasource/impl/local_token_data_source_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('로그아웃이 먼저 요청되면 뒤의 재발급 저장은 반영되지 않는다', () async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'a',
      'refresh_token': 'r',
    });
    final ds = LocalTokenDataSourceImpl(const FlutterSecureStorage());
    final logout = ds.clearTokens();
    final replace = ds.replaceTokensIf(
      'r',
      accessToken: 'a2',
      refreshToken: 'r2',
    );
    await logout;
    expect(await replace, isFalse);
    expect(await ds.getAccessToken(), isNull);
    expect(await ds.getRefreshToken(), isNull);
  });

  test('재로그인으로 RT가 바뀌었으면 이전 세션 기준 삭제는 무시된다', () async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'a',
      'refresh_token': 'r',
    });
    final ds = LocalTokenDataSourceImpl(const FlutterSecureStorage());
    await ds.setAccessToken('loginA');
    await ds.setRefreshToken('loginR');
    expect(await ds.clearTokensIf('r'), isFalse);
    expect(await ds.getRefreshToken(), 'loginR');
  });

  test('RT가 그대로면 두 토큰을 함께 바꾼다', () async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'a',
      'refresh_token': 'r',
    });
    final ds = LocalTokenDataSourceImpl(const FlutterSecureStorage());
    expect(
      await ds.replaceTokensIf('r', accessToken: 'a2', refreshToken: 'r2'),
      isTrue,
    );
    expect(await ds.getAccessToken(), 'a2');
    expect(await ds.getRefreshToken(), 'r2');
  });

  test('로그인 토큰은 두 개를 함께 저장한다', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final ds = LocalTokenDataSourceImpl(const FlutterSecureStorage());
    await ds.saveTokens(accessToken: 'la', refreshToken: 'lr');
    expect(await ds.getAccessToken(), 'la');
    expect(await ds.getRefreshToken(), 'lr');
  });
}
