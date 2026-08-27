import '../../model/mypage/mypage_model.dart';
import '../../remote/dto/mypage/mypage_response_dto.dart';

/// Android `MyPageMapper.kt`에 대응.
extension MyPageResponseDtoMapper on MyPageResponseDto {
  MyPageModel toModel() {
    return MyPageModel(
      name: name,
      anonymousName: anonymousName,
      email: email,
      profileImageUrl: profileImageUrl,
    );
  }
}
