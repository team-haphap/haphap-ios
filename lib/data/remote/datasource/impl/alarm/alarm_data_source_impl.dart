import '../../../../remote/service/alarm_service.dart';
import '../../../dto/alarm/alarm_device_request_dto.dart';
import '../../../dto/base_response.dart';
import '../../api/alarm/alarm_data_source.dart';

class AlarmDataSourceImpl implements AlarmDataSource {
  const AlarmDataSourceImpl(this._alarmService);

  final AlarmService _alarmService;

  @override
  Future<BaseResponse<void>> postAlarmDevice(AlarmDeviceRequestDto request) {
    return _alarmService.postAlarmDevice(request);
  }
}
