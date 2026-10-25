/// Android `LeaveRequestDto.kt`에 대응. `DELETE /api/v1/members/me` 요청 본문.
class LeaveRequestDto {
  const LeaveRequestDto({required this.reason, this.etcReason});

  final String reason;
  final String? etcReason;

  Map<String, dynamic> toJson() => {
    'reason': reason,
    // Android kotlinx.serialization(explicitNulls 기본값)처럼 null도 그대로 보낸다.
    'etcReason': etcReason,
  };
}
