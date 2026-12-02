/// Android `RegisterContract.RegisterUiState`에 대응.
sealed class RegisterUiState {
  const RegisterUiState();
}

class RegisterUiStateIdle extends RegisterUiState {
  const RegisterUiStateIdle();
}

class RegisterUiStateLoading extends RegisterUiState {
  const RegisterUiStateLoading();
}

class RegisterUiStateEmpty extends RegisterUiState {
  const RegisterUiStateEmpty();
}

class RegisterUiStateSuccess extends RegisterUiState {
  const RegisterUiStateSuccess();
}

class RegisterUiStateFailure extends RegisterUiState {
  const RegisterUiStateFailure(this.msg);

  final String msg;
}

/// 최종 등록 요청의 일반 오류. 확인 단계 입력을 보존한 채 오류 화면을 표시한다.
class RegisterUiStateSubmissionFailure extends RegisterUiStateFailure {
  const RegisterUiStateSubmissionFailure(super.msg);
}
