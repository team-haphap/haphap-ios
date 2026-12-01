import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api/local_token_data_source.dart';

/// Android판은 (암호화되지 않은) DataStore Preferences를 쓰지만, 여기선
/// 더 안전한 [FlutterSecureStorage](암호화 저장소)를 쓴다 — 동작은 동일,
/// 저장 방식만 더 안전하게 바꾼 의도적인 차이.
///
/// 쓰기는 모두 하나의 순서로 처리한다(앱 재시작으로 인스턴스가 새로 만들어져도
/// 저장소는 하나이므로 잠금은 static). 그래서 "확인 후 저장"이 다른 쓰기와
/// 섞이지 않는다.
class LocalTokenDataSourceImpl implements LocalTokenDataSource {
  const LocalTokenDataSourceImpl(this._storage);

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';

  static Future<void> _tail = Future<void>.value();

  static Future<T> _serialized<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then((_) {}, onError: (_) {});
    return result;
  }

  @override
  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);

  @override
  Future<String?> getRefreshToken() => _storage.read(key: _refreshTokenKey);

  @override
  Future<void> setAccessToken(String accessToken) => _serialized(
    () => _storage.write(key: _accessTokenKey, value: accessToken),
  );

  @override
  Future<void> setRefreshToken(String refreshToken) => _serialized(
    () => _storage.write(key: _refreshTokenKey, value: refreshToken),
  );

  @override
  Future<void> clearTokens() => _serialized(_deleteBoth);

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) => _serialized(() => _writeBoth(accessToken, refreshToken));

  @override
  Future<bool> replaceTokensIf(
    String expectedRefreshToken, {
    required String accessToken,
    required String refreshToken,
  }) => _serialized(() async {
    if (await getRefreshToken() != expectedRefreshToken) return false;
    await _writeBoth(accessToken, refreshToken);
    return true;
  });

  @override
  Future<bool> clearTokensIf(String expectedRefreshToken) =>
      _serialized(() async {
        if (await getRefreshToken() != expectedRefreshToken) return false;
        await _deleteBoth();
        return true;
      });

  Future<void> _writeBoth(String accessToken, String refreshToken) async {
    try {
      await _storage.write(key: _accessTokenKey, value: accessToken);
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    } catch (_) {
      await _deleteBoth();
      rethrow;
    }
  }

  /// RT를 먼저 지운다 — AT 삭제가 실패해도 RT가 없으면 스플래시가 로그인으로
  /// 보낸다. 하나가 실패해도 나머지는 시도하고, 실패는 마지막에 알린다.
  Future<void> _deleteBoth() async {
    Object? error;
    for (final key in [_refreshTokenKey, _accessTokenKey]) {
      try {
        await _storage.delete(key: key);
      } catch (e) {
        error ??= e;
      }
    }
    if (error != null) throw error;
  }
}
