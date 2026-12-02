import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/result.dart';
import '../../data/model/passcertification/pass_certification_model.dart';
import '../mypage/mypage_riverpod.dart';

/// Android `PassCertificationContract.State`에 대응. 반려 목록.
class PassCertificationState {
  const PassCertificationState({
    this.certifications = const [],
    this.isLoaded = false,
    this.isError = false,
  });

  final List<PassCertificationModel> certifications;
  final bool isLoaded;
  final bool isError;
}

/// Android `PassCertificationViewModel.kt`에 대응. 화면에 돌아올 때마다 다시 불러온다.
class PassCertificationNotifier
    extends AutoDisposeNotifier<PassCertificationState> {
  var _request = 0;

  var _disposed = false;

  @override
  PassCertificationState build() {
    ref.onDispose(() => _disposed = true);
    Future.microtask(getRejectedCertifications);
    return const PassCertificationState();
  }

  Future<void> getRejectedCertifications() async {
    final request = ++_request;
    final result = await ref
        .read(passCertificationRepositoryProvider)
        .getRejectedCertifications();
    if (_disposed || request != _request) return;

    switch (result) {
      case Ok(:final value):
        state = PassCertificationState(certifications: value, isLoaded: true);
      case Err():
        state = PassCertificationState(
          certifications: state.certifications,
          isLoaded: true,
          isError: !state.isLoaded || state.isError,
        );
    }
  }

  /// 재제출에 성공한 건은 다시 불러오기 전에 바로 뺀다.
  void removeCertification(int registrationId) {
    state = PassCertificationState(
      certifications: state.certifications
          .where((e) => e.id != registrationId)
          .toList(),
      isLoaded: state.isLoaded,
      isError: state.isError,
    );
  }
}

final passCertificationProvider =
    NotifierProvider.autoDispose<
      PassCertificationNotifier,
      PassCertificationState
    >(PassCertificationNotifier.new);
