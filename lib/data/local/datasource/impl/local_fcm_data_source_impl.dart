import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api/local_fcm_data_source.dart';

/// Android `LocalFcmDataSourceImpl.kt`(DataStore)에 대응. 토큰 저장과
/// 똑같이 [FlutterSecureStorage]를 쓴다(`LocalTokenDataSourceImpl` 참고).
class LocalFcmDataSourceImpl implements LocalFcmDataSource {
  const LocalFcmDataSourceImpl(this._storage);

  final FlutterSecureStorage _storage;

  static const _fcmTokenKey = 'fcm_token';

  @override
  Future<String?> getFcmToken() => _storage.read(key: _fcmTokenKey);

  @override
  Future<void> setFcmToken(String fcmToken) {
    return _storage.write(key: _fcmTokenKey, value: fcmToken);
  }

  @override
  Future<void> clearFcmToken() => _storage.delete(key: _fcmTokenKey);
}
