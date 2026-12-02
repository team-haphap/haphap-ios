import '../../data/model/register/register_pass_card_model.dart';

/// Android `RegisterContract.SideEffect`에 대응. (`OnShowToast`는 Flutter에선
/// 전역 함수 [showHapHapToast]를 바로 호출하므로 여기 포함하지 않는다.)
sealed class RegisterSideEffect {
  const RegisterSideEffect();
}

class NavigateToHome extends RegisterSideEffect {
  const NavigateToHome();
}

class NavigateToJobDetail extends RegisterSideEffect {
  const NavigateToJobDetail(this.jobId);

  final int jobId;
}

class NavigateToPassCard extends RegisterSideEffect {
  const NavigateToPassCard(this.passCard);

  final RegisterPassCardModel passCard;
}

/// 합격 인증 이미지를 고를 OS 시트(카메라/사진 보관함)를 띄운다.
class OpenImagePicker extends RegisterSideEffect {
  const OpenImagePicker(this.maxCount);

  /// 이번에 더 고를 수 있는 장수(1~3).
  final int maxCount;
}
