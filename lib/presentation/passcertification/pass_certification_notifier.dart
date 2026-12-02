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

  @override
  PassCertificationState build() {
    Future.microtask(getRejectedCertifications);
    return const PassCertificationState();
  }

  Future<void> getRejectedCertifications() async {
    final request = ++_request;
    final result = await ref
        .read(passCertificationRepositoryProvider)
        .getRejectedCertifications();
    if (request != _request) return;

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
}

final passCertificationProvider =
    NotifierProvider.autoDispose<
      PassCertificationNotifier,
      PassCertificationState
    >(PassCertificationNotifier.new);
