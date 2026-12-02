/// Android `LogoutRequestDto.kt`에 대응. `POST /api/v1/auth/logout` 요청 본문.
class LogoutRequestDto {
  const LogoutRequestDto({this.deviceId});

  final String? deviceId;

  Map<String, dynamic> toJson() => {
    if (deviceId != null && deviceId!.isNotEmpty) 'deviceId': deviceId,
  };
}
