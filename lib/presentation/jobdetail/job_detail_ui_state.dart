/// Android `JobDetailUiState`에 대응.
sealed class JobDetailUiState {
  const JobDetailUiState();
}

class JobDetailUiStateIdle extends JobDetailUiState {
  const JobDetailUiStateIdle();
}

class JobDetailUiStateLoading extends JobDetailUiState {
  const JobDetailUiStateLoading();
}

class JobDetailUiStateSuccess extends JobDetailUiState {
  const JobDetailUiStateSuccess();
}

class JobDetailUiStateFailure extends JobDetailUiState {
  const JobDetailUiStateFailure(this.msg);

  final String msg;
}
