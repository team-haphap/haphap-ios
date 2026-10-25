import '../../../../core/util/result.dart';

abstract class AlarmRepository {
  Future<Result<void>> registerDeviceId();

  Future<Result<void>> updateFcmToken(String newFcmToken);
}
