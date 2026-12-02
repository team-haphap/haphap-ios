import 'pass_result_status_button.dart';

/// Android `RegisterStep.kt`에 대응. 내 상태 등록 화면 순서.
///
/// 합격 인증(passProof)은 '합격'일 때만, 날짜·채널(contact)은 '아직 몰라요'가
/// 아닐 때만 거친다.
enum RegisterStep {
  selectProcess('다음', progress: 1),
  result('다음', progress: 2),
  contact('다음', progress: 3),
  passProof('다음'),
  confirm('등록하기'),
  complete('완료', isTopBarVisible: false);

  const RegisterStep(
    this.buttonText, {
    this.progress,
    this.isTopBarVisible = true,
  });

  final String buttonText;

  /// 상단 진행 막대에 칠할 칸 수. null이면 진행 막대를 숨긴다.
  final int? progress;
  final bool isTopBarVisible;

  static const progressStepCount = 3;

  bool isSkipped(PassResultStatusButton? result) => switch (this) {
    contact => result == PassResultStatusButton.dontKnow,
    passProof => result != PassResultStatusButton.pass,
    _ => false,
  };

  RegisterStep? next(PassResultStatusButton? result) {
    for (final step in values.skip(index + 1)) {
      if (!step.isSkipped(result)) return step;
    }
    return null;
  }

  RegisterStep? previous(PassResultStatusButton? result) {
    for (final step in values.take(index).toList().reversed) {
      if (!step.isSkipped(result)) return step;
    }
    return null;
  }
}
