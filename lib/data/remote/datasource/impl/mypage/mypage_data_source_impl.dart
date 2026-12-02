import '../../../../remote/service/mypage_service.dart';
import '../../../dto/base_response.dart';
import '../../../dto/mypage/leave_request_dto.dart';
import '../../../dto/mypage/logout_request_dto.dart';
import '../../../dto/mypage/mypage_response_dto.dart';
import '../../../dto/mypage/mypage_summary_response_dto.dart';
import '../../api/mypage/mypage_data_source.dart';

class MyPageDataSourceImpl implements MyPageDataSource {
  const MyPageDataSourceImpl(this._myPageService);

  final MyPageService _myPageService;

  @override
  Future<BaseResponse<MyPageResponseDto>> getMyPage() {
    return _myPageService.getMyPage();
  }

  @override
  Future<void> deleteMember(LeaveRequestDto requestDto) {
    return _myPageService.deleteMember(requestDto);
  }

  @override
  Future<void> postLogout(LogoutRequestDto requestDto) {
    return _myPageService.logout(requestDto);
  }

  @override
  Future<BaseResponse<MyPageSummaryResponseDto>> getMyPageSummary() =>
      _myPageService.getMyPageSummary();

  @override
  Future<BaseResponse<List<MyRegistrationPreviewDto>>>
  getMyRegistrationsPreview() => _myPageService.getMyRegistrationsPreview();

  @override
  Future<BaseResponse<MyApplicationResponseDto>> getMyApplicationList(
    String filter,
  ) => _myPageService.getMyApplicationList(filter);

  @override
  Future<void> getNicknameValidation(String nickname) =>
      _myPageService.getNicknameValidation(nickname);

  @override
  Future<BaseResponse<MemberProfileResponseDto>> patchProfile({
    String? nickname,
    String? imagePath,
    String? imageFileName,
  }) => _myPageService.patchProfile(
    nickname: nickname,
    imagePath: imagePath,
    imageFileName: imageFileName,
  );
}
