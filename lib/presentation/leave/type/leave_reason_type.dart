/// Android `LeaveReasonType.kt`에 대응.
enum LeaveReasonType {
  jobSearchFinished('취업 준비 활동이 끝났어요.', 'JOB_PREPARATION_FINISHED'),
  lackOfInformation('원하는 정보가 부족해요.', 'NOT_ENOUGH_INFO'),
  rarelyUsed('서비스를 잘 사용하지 않아요.', 'LOW_USAGE'),
  privacyConcern('개인정보(보안) 유출이 걱정돼요.', 'PRIVACY_CONCERN'),
  etc('기타 (직접 입력)', 'ETC');

  const LeaveReasonType(this.text, this.serverValue);

  final String text;
  final String serverValue;
}
