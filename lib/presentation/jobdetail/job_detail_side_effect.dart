/// Android `JobDetailContract.SideEffect`에 대응. (`OnShowToast`는
/// Flutter에선 전역 함수 [showHapHapToast]를 바로 호출하므로 여기 포함하지
/// 않는다 — Register/Calendar와 동일한 패턴.)
sealed class JobDetailSideEffect {
  const JobDetailSideEffect();
}

class NavigateToRegister extends JobDetailSideEffect {
  const NavigateToRegister(this.postingId);

  final int postingId;
}
