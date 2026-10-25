import '../../../dto/alarm/alarm_device_request_dto.dart';
import '../../../dto/base_response.dart';

abstract class AlarmDataSource {
  Future<BaseResponse<void>> postAlarmDevice(AlarmDeviceRequestDto request);
}
