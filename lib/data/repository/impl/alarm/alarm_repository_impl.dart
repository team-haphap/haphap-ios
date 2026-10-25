import 'package:flutter/foundation.dart';

import '../../../../core/fcm/firebase_messaging_manager.dart';
import '../../../../core/util/result.dart';
import '../../../../core/util/run_catching.dart';
import '../../../local/datasource/api/local_fcm_data_source.dart';
import '../../../remote/datasource/api/alarm/alarm_data_source.dart';
import '../../../remote/dto/alarm/alarm_device_request_dto.dart';
import '../../api/alarm/alarm_repository.dart';

const _deviceType = 'IOS';

class AlarmRepositoryImpl implements AlarmRepository {
  AlarmRepositoryImpl(
    this._alarmDataSource,
    this._firebaseMessagingManager,
    this._localFcmDataSource,
  );

  final AlarmDataSource _alarmDataSource;
  final FirebaseMessagingManager _firebaseMessagingManager;
  final LocalFcmDataSource _localFcmDataSource;

  /// Android `registerMutex`에 대응 — 등록 요청이 동시에 두 번 나가지 않도록
  /// 이전 요청이 끝난 뒤에 다음 요청을 이어 붙인다.
  Future<void> _lastRegistration = Future.value();

  @override
  Future<Result<void>> registerDeviceId() async {
    final result = await runCatchingAsync(() async {
      final fcmToken = await _firebaseMessagingManager.getFcmToken();
      if (fcmToken == null) throw StateError('FCM token is null');

      await _withLock(() => _postAlarmDevice(fcmToken));
    });
    _log(result, success: '디바이스 등록 성공', failure: '디바이스 등록 실패');
    return result;
  }

  @override
  Future<Result<void>> updateFcmToken(String newFcmToken) async {
    final result = await runCatchingAsync(
      () => _withLock(() => _postAlarmDevice(newFcmToken)),
    );
    _log(result, success: 'FCM 토큰 재발급 성공', failure: 'FCM 토큰 재발급 실패');
    return result;
  }

  Future<void> _withLock(Future<void> Function() action) {
    final next = _lastRegistration.then((_) => action());
    _lastRegistration = next.catchError((_) {});
    return next;
  }

  Future<void> _postAlarmDevice(String fcmToken) async {
    final savedToken = await _localFcmDataSource.getFcmToken();

    if (savedToken == fcmToken) {
      debugPrint('[FCM] 이미 저장된 토큰입니다');
      return;
    }

    final deviceId = await _firebaseMessagingManager.getInstallationId();
    if (deviceId == null) throw StateError('Device id is null');

    (await _alarmDataSource.postAlarmDevice(
      AlarmDeviceRequestDto(
        deviceId: deviceId,
        fcmToken: fcmToken,
        deviceType: _deviceType,
      ),
    )).checkNullData();

    await _localFcmDataSource.setFcmToken(fcmToken);
  }

  void _log(
    Result<void> result, {
    required String success,
    required String failure,
  }) {
    switch (result) {
      case Ok():
        debugPrint('[FCM] $success');
      case Err(:final error):
        debugPrint('[FCM] $failure: $error');
    }
  }
}
