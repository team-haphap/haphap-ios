/// Android `AlarmDeviceRequestDto.kt`에 대응.
class AlarmDeviceRequestDto {
  const AlarmDeviceRequestDto({
    required this.deviceId,
    required this.fcmToken,
    required this.deviceType,
  });

  final String deviceId;
  final String fcmToken;
  final String deviceType;

  Map<String, dynamic> toJson() => {
    'deviceId': deviceId,
    'fcmToken': fcmToken,
    'deviceType': deviceType,
  };
}
