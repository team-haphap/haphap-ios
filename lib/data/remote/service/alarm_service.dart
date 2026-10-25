import 'package:dio/dio.dart';

import '../dto/alarm/alarm_device_request_dto.dart';
import '../dto/base_response.dart';

/// Android `AlarmService.kt`(Retrofit)에 대응하는 얇은 Dio 래퍼.
class AlarmService {
  const AlarmService(this._dio);

  final Dio _dio;

  /// 경로의 `alrams` 오타는 서버/Android와 동일하게 맞춘 것이다.
  Future<BaseResponse<void>> postAlarmDevice(
    AlarmDeviceRequestDto request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/alrams/device',
      data: request.toJson(),
    );
    return BaseResponse.fromJson(response.data!, null);
  }
}
